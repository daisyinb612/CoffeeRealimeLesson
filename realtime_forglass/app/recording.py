import asyncio
from contextlib import suppress
from datetime import datetime, timedelta
from uuid import uuid4

import boto3
from sqlalchemy import insert, update

from .history import now, parts, recordings


class Recorder:
    def __init__(self, settings, history, frames):
        self.settings = settings
        self.history = history
        self.frames = frames
        self.jobs = {}
        self.s3 = boto3.client("s3", endpoint_url=settings.s3_endpoint) if settings.bucket else None
        self.directory = settings.data_dir / "recordings"
        self.directory.mkdir(exist_ok=True, mode=0o700)

    def start(self, device, session_id):
        if self.settings.archive and session_id not in self.jobs:
            flag = asyncio.Event()
            self.jobs[session_id] = (flag, asyncio.create_task(self.run(device, session_id, flag)))

    async def stop(self, session_id):
        job = self.jobs.get(session_id)
        if job:
            job[0].set()
            await job[1]
            self.jobs.pop(session_id, None)

    async def close(self):
        await asyncio.gather(*(self.stop(id_) for id_ in list(self.jobs)), return_exceptions=True)

    async def run(self, device, session_id, stop):
        saved, had_gap = 0, False
        try:
            while not stop.is_set():
                if not await self.frames.latest(device, session_id, 3000, resize=False):
                    had_gap = had_gap or saved > 0
                else:
                    result = await self.record_part(device, session_id, stop)
                    saved += bool(result)
                    had_gap = had_gap or not result
                with suppress(TimeoutError):
                    await asyncio.wait_for(stop.wait(), 1)
        except Exception:
            had_gap = True
        status = "partial" if saved and had_gap else "ready" if saved else "failed"
        await asyncio.to_thread(
            self.history.execute, update(recordings).where(recordings.c.session_id == session_id)
            .values(status=status, error_code="recording_gap" if had_gap else None),
        )

    async def record_part(self, device, session_id, stop):
        part_id = uuid4().hex
        path = self.directory / (part_id + ".mp4")
        started_at = now()
        process = await asyncio.create_subprocess_exec(
            "ffmpeg", "-nostdin", "-loglevel", "error", "-rw_timeout", "4000000",
            "-i", f"{self.settings.srs_url}/rokid-{device}.flv", "-map", "0:v:0",
            "-an", "-c:v", "copy", "-t", "120", "-movflags", "+faststart", "-y", str(path),
            stdout=asyncio.subprocess.DEVNULL, stderr=asyncio.subprocess.DEVNULL,
        )
        wait_stop = asyncio.create_task(stop.wait())
        wait_exit = asyncio.create_task(process.wait())
        try:
            await asyncio.wait((wait_stop, wait_exit), timeout=130, return_when=asyncio.FIRST_COMPLETED)
        finally:
            if process.returncode is None:
                with suppress(ProcessLookupError):
                    process.terminate()
                try:
                    await asyncio.wait_for(process.wait(), 5)
                except TimeoutError:
                    process.kill()
                    await process.wait()
            for task in (wait_stop, wait_exit):
                task.cancel()
            await asyncio.gather(wait_stop, wait_exit, return_exceptions=True)
        if not path.is_file():
            return False
        indexed = False
        try:
            probe = await asyncio.create_subprocess_exec(
                "ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "format=duration",
                "-of", "default=noprint_wrappers=1:nokey=1", str(path),
                stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.DEVNULL,
            )
            stdout, _ = await probe.communicate()
            if probe.returncode:
                return False
            duration_ms = round(float(stdout) * 1000)
            if duration_ms <= 0:
                return False
            key = f"rokid/{session_id}/{part_id}.mp4" if self.s3 else path.name
            if self.s3:
                await asyncio.to_thread(self.s3.upload_file, str(path), self.settings.bucket, key,
                                        ExtraArgs={"ContentType": "video/mp4"})
            await asyncio.to_thread(self.history.execute, insert(parts).values(
                session_id=session_id, part_id=part_id, object_key=key,
                started_at=started_at, duration_ms=duration_ms,
            ))
            indexed = True
            return True
        finally:
            if self.s3 or not indexed:
                path.unlink(missing_ok=True)

    def playback(self, row):
        if self.s3:
            return self.s3.generate_presigned_url("get_object", Params={
                "Bucket": self.settings.bucket, "Key": row["object_key"],
            }, ExpiresIn=300)
        return self.directory / row["object_key"]

    def position(self, when, rows):
        turn_time = datetime.fromisoformat(when)
        for part in rows:
            start = datetime.fromisoformat(part["started_at"])
            delta = turn_time - start
            if timedelta(0) <= delta < timedelta(milliseconds=part["duration_ms"]):
                return {"part_id": part["part_id"], "offset_ms": round(delta.total_seconds() * 1000)}
        return None
