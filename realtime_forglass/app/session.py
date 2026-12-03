import asyncio
import logging
from contextlib import suppress
from websockets.exceptions import ConnectionClosed
from time import monotonic

from .providers import INPUT_RATE, LiveProvider, ProviderError


LOG = logging.getLogger(__name__)
_END = object()


class Turn:
    def __init__(self, service, ws, device, session_id, turn_id, version):
        self.service, self.ws, self.device = service, ws, device
        self.session_id, self.turn_id = session_id, turn_id
        self.parameters = version["parameters"]
        self.input = asyncio.Queue(maxsize=100)
        self.input_bytes = 0
        self.commit_at = None
        self.first_audio = None
        self.first_rate = None
        self.reply_ended = False
        self.question = ""
        self.transcript = ""
        self.answer = ""
        self.usage = None
        self.frames = []
        self.task = asyncio.create_task(self.run())

    async def message(self, kind, **data):
        await self.ws.send_json({"type": kind, "turn_id": self.turn_id, **data})

    def audio(self, data):
        if self.commit_at is not None or not data:
            return
        if len(data) % 2 or len(data) > 6400:
            raise ProviderError("invalid_pcm")
        self.input_bytes += len(data)
        if self.input_bytes > self.service.settings.max_turn_seconds * INPUT_RATE * 2:
            raise ProviderError("turn_too_long")
        try:
            self.input.put_nowait(data)
        except asyncio.QueueFull:
            raise ProviderError("audio_backlog") from None

    def commit(self):
        if self.commit_at is not None:
            return
        self.commit_at = monotonic()
        try:
            self.input.put_nowait(_END)
        except asyncio.QueueFull:
            raise ProviderError("audio_backlog") from None

    async def send_inputs(self, upstream):
        last_frame, frame_sent = None, 0.0

        async def send_frame():
            nonlocal last_frame, frame_sent
            frame = await self.service.frames.latest(
                self.device, self.session_id, self.parameters["max_frame_age_ms"],
            )
            if frame and frame.id != last_frame:
                received_at = monotonic() - frame.age_ms / 1000
                await upstream.image(frame.jpeg)
                self.frames.append({"id": frame.id, "received_at": frame.received_at})
                last_frame, frame_sent = frame.id, received_at

        attempt_at = 0.0
        while True:
            item = await self.input.get()
            if item is _END:
                if not self.input_bytes:
                    raise ProviderError("no_audio")
                if monotonic() - frame_sent > self.parameters["max_frame_age_ms"] / 1000:
                    await send_frame()
                if monotonic() - frame_sent > self.parameters["max_frame_age_ms"] / 1000:
                    raise ProviderError("no_fresh_frame")
                await upstream.commit()
                return
            await upstream.audio(item)
            if monotonic() >= attempt_at:
                attempt_at = monotonic() + self.parameters["frame_interval_ms"] / 1000
                await send_frame()

    async def receive_reply(self, upstream):
        events = upstream.events()
        async for kind, value in events:
            if kind in ("question", "question_delta"):
                self.question = value if kind == "question" else self.question + value
            elif kind in ("transcript", "transcript_delta"):
                self.transcript = value if kind == "transcript" else self.transcript + value
            elif kind == "final_text":
                self.answer = value
            elif kind in ("text", "text_delta"):
                self.answer = value if kind == "text" else self.answer + value
            elif kind == "audio" and self.commit_at is not None:
                data, rate = value
                if not data:
                    continue
                if len(data) % 2 or rate not in {16000, 22050, 24000, 32000, 44100, 48000}:
                    raise ProviderError("invalid_model_audio")
                if self.first_audio is None:
                    self.first_audio = round((monotonic() - self.commit_at) * 1000)
                    self.first_rate = rate
                    await self.message("reply.start", sample_rate=rate)
                if rate != self.first_rate:
                    raise ProviderError("audio_rate_changed")
                await asyncio.wait_for(self.ws.send_bytes(data), 5)
            elif kind == "done" and self.commit_at is not None:
                self.usage = value
                if self.first_audio is None:
                    raise ProviderError("no_reply_audio")
                self.reply_ended = True
                await self.message("reply.end")
                if not self.question:
                    with suppress(TimeoutError, StopAsyncIteration, ProviderError, ConnectionClosed):
                        async with asyncio.timeout(1):
                            while True:
                                field, text = await anext(events)
                                if field in ("question", "question_delta"):
                                    self.question = text
                                    break
                return
        raise ProviderError("upstream_closed")

    async def converse(self, upstream):
        async with asyncio.timeout(self.service.settings.max_turn_seconds + self.service.settings.reply_timeout):
            await upstream.start()
            send = asyncio.create_task(self.send_inputs(upstream))
            receive = asyncio.create_task(self.receive_reply(upstream))
            try:
                done, _ = await asyncio.wait((send, receive), return_when=asyncio.FIRST_COMPLETED)
                for task in done:
                    task.result()
                if send in done:
                    await asyncio.wait_for(receive, self.service.settings.reply_timeout)
                else:
                    # VAD-based providers may finish while sending their silence tail.
                    send.cancel()
            finally:
                for task in (send, receive):
                    task.cancel()
                await asyncio.gather(send, receive, return_exceptions=True)

    async def run(self):
        upstream = None
        status, error = "failed", None
        try:
            upstream = LiveProvider(self.service.settings, self.parameters)
            await self.converse(upstream)
            status = "completed"
        except asyncio.CancelledError:
            status, error = "cancelled", "cancelled"
            raise
        except Exception as exc:
            if isinstance(exc, ProviderError):
                error = str(exc)
            elif isinstance(exc, TimeoutError):
                error = "timeout"
            elif isinstance(exc, ValueError) and upstream is None:
                error = "provider_not_configured"
            else:
                error = "upstream_unavailable"
            LOG.warning("turn %s device %s ended with %s", self.turn_id, self.device, error)
            with suppress(Exception):
                await self.message("turn.error", code=error)
        finally:
            try:
                await asyncio.to_thread(
                    self.service.history.finish_turn, self.session_id, self.turn_id,
                    status=status, error_code=error, first_audio_ms=self.first_audio,
                    question=self.question.strip() or None, answer=(self.transcript or self.answer).strip() or None,
                    frames=self.frames, usage=self.usage,
                )
            finally:
                if upstream:
                    await upstream.close()
