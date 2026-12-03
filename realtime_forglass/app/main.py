import asyncio
import hashlib
import hmac
import json
import time
import secrets
from contextlib import asynccontextmanager, suppress
from datetime import date, timedelta
from types import SimpleNamespace
from uuid import UUID

import httpx
from fastapi import Depends, FastAPI, Header, HTTPException, Query, WebSocket
from fastapi.responses import FileResponse, RedirectResponse
from pydantic import BaseModel, Field
from sqlalchemy import select

from .config import DEVICES, PREFIX, Settings
from .frames import FrameSource
from .history import History, activations, parts, recordings, sessions, turns, versions
from .providers import ProviderError
from .recording import Recorder
from .session import Turn


def allowed(expected, authorization):
    return bool(expected and authorization and hmac.compare_digest(
        ("Bearer " + expected).encode(), authorization.encode(),
    ))


class StartSession(BaseModel):
    device_id: str
    session_id: UUID


class Parameters(BaseModel):
    model: str
    prompt: str = Field(min_length=1, max_length=12000)
    voice: str | None = Field(default=None, max_length=100)
    frame_interval_ms: int = Field(default=1000, ge=1000, le=5000)
    max_frame_age_ms: int = Field(default=2000, ge=500, le=10000)


class Activate(BaseModel):
    version_id: str


def create_app(settings=None):
    settings = settings or Settings()

    @asynccontextmanager
    async def lifespan(app):
        history = History(settings.database_url, settings.default_parameters)
        await asyncio.to_thread(history.recover)
        async with httpx.AsyncClient(timeout=1.2, trust_env=False) as client:
            frames = FrameSource(client, settings.frames_url)
            service = SimpleNamespace(
                settings=settings, history=history, frames=frames,
                recorder=Recorder(settings, history, frames), sockets={}, last_frame={}, locks={},
            )
            app.state.service = service
            watcher = asyncio.create_task(expire(service))
            try:
                yield
            finally:
                watcher.cancel()
                await asyncio.gather(watcher, return_exceptions=True)
                await service.recorder.close()
                history.engine.dispose()

    app = FastAPI(title="Rokid Realtime", lifespan=lifespan)

    def state():
        return app.state.service

    def device_auth(device, authorization):
        if not allowed(settings.tokens.get(device), authorization):
            raise HTTPException(401, "设备鉴权失败")

    def admin(authorization: str | None = Header(default=None)):
        if not allowed(settings.admin_token, authorization):
            raise HTTPException(401, "需要管理端授权")

    def required_session(session_id):
        session = state().history.session(str(session_id))
        if not session:
            raise HTTPException(404, "场次不存在")
        return session

    @app.get("/health")
    def health():
        return {"status": "ok"}

    @app.get(PREFIX + "/history", include_in_schema=False)
    def history_page():
        return FileResponse(settings.history_page, media_type="text/html")

    @app.get(PREFIX + "/models", dependencies=[Depends(admin)])
    def models():
        return settings.model_list()

    @app.post(PREFIX + "/sessions")
    async def start_session(payload: StartSession, authorization: str | None = Header(default=None)):
        device_auth(payload.device_id, authorization)
        service, session_id = state(), str(payload.session_id)
        async with service.locks.setdefault(payload.device_id, asyncio.Lock()):
            row = await asyncio.to_thread(service.history.create_session, payload.device_id, session_id, settings.archive)
            if not row:
                raise HTTPException(409, "该设备已有活动场次")
            if row["status"] == "active":
                service.last_frame.setdefault(session_id, time.monotonic())
                service.recorder.start(payload.device_id, session_id)
            return public_session(row)

    @app.post(PREFIX + "/sessions/{session_id}/end")
    async def end_session(session_id: UUID, authorization: str | None = Header(default=None)):
        row = await asyncio.to_thread(required_session, session_id)
        device_auth(row["device_id"], authorization)
        await finish_session(state(), row["device_id"], str(session_id))
        return {"session_id": str(session_id), "status": "ended"}

    @app.websocket(PREFIX + "/realtime/{device_id}")
    async def realtime(ws: WebSocket, device_id: str, session_id: UUID):
        if not allowed(settings.tokens.get(device_id), ws.headers.get("authorization")):
            await ws.close(code=1008)
            return
        service, sid = state(), str(session_id)
        async with service.locks.setdefault(device_id, asyncio.Lock()):
            row = await asyncio.to_thread(service.history.session, sid)
            if not row or row["device_id"] != device_id or row["status"] != "active":
                await ws.close(code=1008)
                return
            existing = service.sockets.get(device_id)
            if existing:
                with suppress(Exception):
                    await existing[1].close(code=1012)
            await ws.accept()
            service.sockets[device_id] = (sid, ws)
        try:
            await dialog(service, ws, device_id, sid)
        finally:
            if service.sockets.get(device_id) == (sid, ws):
                service.sockets.pop(device_id)

    @app.get(PREFIX + "/sessions", dependencies=[Depends(admin)])
    def list_sessions(device_id: str | None = None, day: date | None = None,
                      limit: int = Query(50, ge=1, le=200), offset: int = Query(0, ge=0)):
        query = select(sessions)
        if device_id:
            query = query.where(sessions.c.device_id == device_id)
        if day:
            query = query.where(sessions.c.started_at >= day.isoformat(),
                                sessions.c.started_at < (day + timedelta(days=1)).isoformat())
        return [public_session(row) for row in state().history.all(
            query.order_by(sessions.c.started_at.desc()).limit(limit).offset(offset),
        )]

    @app.get(PREFIX + "/sessions/{session_id}/chat", dependencies=[Depends(admin)])
    def chat(session_id: UUID):
        required_session(session_id)
        service, sid = state(), str(session_id)
        video = service.history.all(select(parts).where(parts.c.session_id == sid).order_by(parts.c.started_at))
        rows = service.history.all(select(turns).where(turns.c.session_id == sid).order_by(turns.c.started_at))
        return [dict(row, video_position=service.recorder.position(row["started_at"], video)) for row in rows]

    @app.get(PREFIX + "/sessions/{session_id}/recording", dependencies=[Depends(admin)])
    def recording(session_id: UUID):
        required_session(session_id)
        service, sid = state(), str(session_id)
        result = service.history.one(select(recordings).where(recordings.c.session_id == sid))
        rows = service.history.all(select(parts).where(parts.c.session_id == sid).order_by(parts.c.started_at))
        return {**result, "parts": [{
            "part_id": row["part_id"], "started_at": row["started_at"], "duration_ms": row["duration_ms"],
            "playback_path": f"{PREFIX}/sessions/{sid}/recording/{row['part_id']}",
        } for row in rows]}

    playback_secret = secrets.token_bytes(32)

    def playback_signature(session_id, part_id, expires):
        return hmac.new(playback_secret, f"{session_id}/{part_id}/{expires}".encode(), hashlib.sha256).hexdigest()

    @app.get(PREFIX + "/sessions/{session_id}/recording/{part_id}/access", dependencies=[Depends(admin)])
    def playback_access(session_id: UUID, part_id: str):
        row = state().history.one(select(parts.c.part_id).where(
            parts.c.session_id == str(session_id), parts.c.part_id == part_id,
        ))
        if not row:
            raise HTTPException(404, "片段不存在")
        expires = int(time.time()) + 300
        signature = playback_signature(session_id, part_id, expires)
        return {"url": f"{PREFIX}/sessions/{session_id}/recording/{part_id}?expires={expires}&signature={signature}"}

    @app.get(PREFIX + "/sessions/{session_id}/recording/{part_id}")
    def playback(session_id: UUID, part_id: str, expires: int = 0, signature: str = "",
                 authorization: str | None = Header(default=None)):
        signed = expires >= time.time() and hmac.compare_digest(
            signature.encode(), playback_signature(session_id, part_id, expires).encode(),
        )
        if not signed and not allowed(settings.admin_token, authorization):
            raise HTTPException(401, "回看授权无效或已过期")
        service = state()
        row = service.history.one(select(parts).where(parts.c.session_id == str(session_id), parts.c.part_id == part_id))
        if not row:
            raise HTTPException(404, "片段不存在")
        source = service.recorder.playback(row)
        if isinstance(source, str):
            return RedirectResponse(source)
        if not source.is_file():
            raise HTTPException(404, "媒体不可用")
        return FileResponse(source, media_type="video/mp4")

    @app.get(PREFIX + "/parameter-versions", dependencies=[Depends(admin)])
    def list_parameters():
        return state().history.all(select(versions).order_by(versions.c.created_at.desc()))

    @app.post(PREFIX + "/parameter-versions", dependencies=[Depends(admin)])
    def create_parameters(payload: Parameters):
        model = settings.models.get(payload.model)
        if not model:
            raise HTTPException(422, "模型不在 Live 模型列表内")
        if model["client"] == "moss_live" and payload.voice:
            raise HTTPException(422, "MOSS Live 当前使用服务端默认音色")
        return state().history.create_version(payload.model_dump())

    @app.get(PREFIX + "/devices/{device_id}/parameter-activations", dependencies=[Depends(admin)])
    def list_activations(device_id: str):
        if device_id not in DEVICES:
            raise HTTPException(404, "设备不存在")
        history = state().history
        return {"active": history.active_version(device_id), "history": history.all(
            select(activations).where(activations.c.device_id == device_id).order_by(activations.c.id.desc()),
        )}

    @app.post(PREFIX + "/devices/{device_id}/parameter-activations", dependencies=[Depends(admin)])
    def activate(device_id: str, payload: Activate):
        history = state().history
        if device_id not in DEVICES or not history.version(payload.version_id):
            raise HTTPException(404, "设备或参数版本不存在")
        return history.activate(device_id, payload.version_id)

    return app


def public_session(row):
    return {key: value for key, value in row.items() if key != "active_device"}


async def finish_session(service, device, session_id):
    async with service.locks.setdefault(device, asyncio.Lock()):
        await asyncio.to_thread(service.history.end_session, session_id)
        service.last_frame.pop(session_id, None)
        existing = service.sockets.get(device)
        if existing and existing[0] == session_id:
            with suppress(Exception):
                await existing[1].close(code=1000)
        job = service.recorder.jobs.get(session_id)
        if job:
            # Keep recording shutdown outside the client's HTTP response.
            job[0].set()
            job[1].add_done_callback(lambda task: service.recorder.jobs.pop(session_id, None))


async def expire(service):
    while True:
        await asyncio.sleep(5)
        for sid, last in list(service.last_frame.items()):
            row = await asyncio.to_thread(service.history.session, sid)
            if not row or row["status"] != "active":
                service.last_frame.pop(sid, None)
                continue
            device = row["device_id"]
            frame = await service.frames.latest(device, sid, 7000, resize=False)
            if frame:
                service.last_frame[sid] = time.monotonic() - frame.age_ms / 1000
            elif time.monotonic() - last > service.settings.inactive_seconds:
                await finish_session(service, device, sid)


async def dialog(service, ws, device, sid):
    turn = None
    await ws.send_json({"type": "session.ready", "session_id": sid})
    try:
        while True:
            message = await ws.receive()
            if message["type"] == "websocket.disconnect" or service.sockets.get(device) != (sid, ws):
                break
            data = message.get("bytes")
            event = {}
            try:
                if data is not None:
                    if turn and not turn.task.done():
                        turn.audio(data)
                    continue
                event = json.loads(message["text"])
                if not isinstance(event, dict):
                    raise ValueError("invalid event")
                kind = event.get("type")
                request_id = str(UUID(event.get("turn_id", "")))
                if kind == "turn.start":
                    if turn and not turn.task.done():
                        if turn.turn_id == request_id:
                            continue
                        if not turn.reply_ended:
                            await ws.send_json({"type": "turn.error", "turn_id": request_id, "code": "busy"})
                            continue
                        await asyncio.gather(turn.task, return_exceptions=True)
                    version = await asyncio.to_thread(service.history.active_version, device)
                    parameters = version["parameters"]
                    model = service.settings.models[parameters["model"]]
                    version["parameters"] = {
                        **parameters,
                        "model_name": model["model_name"],
                        "voice": parameters["voice"] or model.get("voice"),
                        "turn_detection": "automatic" if model["client"] in {"seed_realtime", "moss_live"} else "manual",
                    }
                    started = await asyncio.to_thread(service.history.start_turn, sid, request_id, version)
                    if not started:
                        await ws.send_json({"type": "turn.error", "turn_id": request_id, "code": "duplicate_turn"})
                        continue
                    turn = Turn(service, ws, device, sid, request_id, version)
                elif turn and turn.turn_id == request_id and not turn.task.done():
                    if kind == "turn.commit":
                        turn.commit()
                    elif kind == "turn.cancel":
                        turn.task.cancel()
                        await asyncio.gather(turn.task, return_exceptions=True)
                        await turn.message("turn.cancelled")
            except ProviderError as exc:
                if turn:
                    turn.task.cancel()
                    await asyncio.gather(turn.task, return_exceptions=True)
                    await turn.message("turn.error", code=str(exc))
            except (ValueError, TypeError, KeyError, AttributeError):
                await ws.send_json({"type": "turn.error", "code": "invalid_message"})
    finally:
        if turn and not turn.task.done():
            if not turn.reply_ended:
                turn.task.cancel()
            await asyncio.gather(turn.task, return_exceptions=True)


app = create_app()
