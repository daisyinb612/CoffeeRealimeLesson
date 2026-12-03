"""Accept authenticated Rokid JPEG batches and serve local multipart MJPEG."""

import argparse
import hmac
import json
import struct
from collections import deque
from datetime import datetime, timezone
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Condition
from time import monotonic, sleep
from uuid import UUID, uuid4


DEVICES = ("0321", "0935")
MAX_BODY = 2 * 1024 * 1024
MAX_FRAMES = 5
FRAME_INTERVAL = 0.1


class Frames:
    def __init__(self):
        self.pending = deque()
        self.updated = Condition()
        self.latest = None

    def replace(self, frames, session_id):
        with self.updated:
            self.pending.clear()
            self.pending.extend(frames)
            self.latest = (frames[-1], session_id, uuid4().hex, monotonic(),
                           datetime.now(timezone.utc).isoformat(timespec="milliseconds"))
            self.updated.notify()

    def snapshot(self):
        with self.updated:
            return self.latest

    def take(self):
        with self.updated:
            if not self.updated.wait_for(lambda: self.pending, timeout=4):
                return None
            return self.pending.popleft()


def read_batch(payload):
    frames = []
    while payload:
        if len(payload) < 4 or len(frames) == MAX_FRAMES:
            raise ValueError("invalid batch")
        size = struct.unpack_from(">I", payload)[0]
        frame = payload[4:4 + size]
        if len(frame) != size or not frame.startswith(b"\xff\xd8") or not frame.endswith(b"\xff\xd9"):
            raise ValueError("invalid JPEG")
        frames.append(frame)
        payload = payload[4 + size:]
    if not frames:
        raise ValueError("empty batch")
    return frames


class IngestHandler(BaseHTTPRequestHandler):
    def setup(self):
        super().setup()
        self.connection.settimeout(10)

    def do_POST(self):
        _, _, device = self.path.rpartition("/ingest/")
        if device not in DEVICES or self.path != f"/ingest/{device}":
            self.send_error(HTTPStatus.NOT_FOUND)
            return
        received = self.headers.get("Authorization", "").encode("utf-8")
        if not hmac.compare_digest(received, self.server.authorization[device]):
            self.send_error(HTTPStatus.UNAUTHORIZED)
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            self.send_error(HTTPStatus.BAD_REQUEST)
            return
        if not 0 < length <= MAX_BODY:
            self.send_error(HTTPStatus.REQUEST_ENTITY_TOO_LARGE)
            return
        if self.headers.get_content_type() != "application/octet-stream":
            self.send_error(HTTPStatus.UNSUPPORTED_MEDIA_TYPE)
            return
        try:
            payload = self.rfile.read(length)
            if len(payload) != length:
                raise ValueError("truncated batch")
            frames = read_batch(payload)
        except ValueError:
            self.send_error(HTTPStatus.BAD_REQUEST)
            return
        except TimeoutError:
            self.send_error(HTTPStatus.REQUEST_TIMEOUT)
            return
        session = self.headers.get("X-Session-ID")
        if session:
            try:
                session = str(UUID(session))
            except ValueError:
                self.send_error(HTTPStatus.BAD_REQUEST)
                return
        self.server.frames[device].replace(frames, session)
        self.send_response(HTTPStatus.NO_CONTENT)
        self.end_headers()

    def serve_latest(self):
        device = self.path.rsplit("/", 1)[-1]
        source = self.server.frames.get(device)
        if not source or self.path != f"/latest-frame/{device}":
            self.send_error(HTTPStatus.NOT_FOUND)
            return
        frame = source.snapshot()
        if not frame or not frame[1]:
            self.send_error(HTTPStatus.SERVICE_UNAVAILABLE)
            return
        jpeg, session, frame_id, received, received_at = frame
        self.send_response(HTTPStatus.OK)
        self.send_header("Content-Type", "image/jpeg")
        self.send_header("Content-Length", str(len(jpeg)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Session-ID", session)
        self.send_header("X-Frame-ID", frame_id)
        self.send_header("X-Frame-Received-At", received_at)
        self.send_header("X-Frame-Age-Ms", str(int((monotonic() - received) * 1000)))
        self.end_headers()
        self.wfile.write(jpeg)

    def do_GET(self):
        if self.path.startswith("/latest-frame/"):
            return self.serve_latest()
        _, _, device = self.path.rpartition("/source/")
        if device not in DEVICES or self.path != f"/source/{device}":
            self.send_error(HTTPStatus.NOT_FOUND)
            return
        source = self.server.frames[device]
        try:
            frame = source.take()
            if frame is None:
                self.send_error(HTTPStatus.SERVICE_UNAVAILABLE)
                return
            self.send_response(HTTPStatus.OK)
            self.send_header("Content-Type", "multipart/x-mixed-replace; boundary=CoffeeFrame")
            self.end_headers()
            next_frame = monotonic()
            while frame is not None:
                self.wfile.write(f"--CoffeeFrame\r\nContent-Type: image/jpeg\r\nContent-Length: {len(frame)}\r\n\r\n".encode())
                self.wfile.write(frame)
                self.wfile.write(b"\r\n")
                next_frame = max(next_frame + FRAME_INTERVAL, monotonic())
                sleep(max(0, next_frame - monotonic()))
                frame = source.take()
        except (BrokenPipeError, ConnectionResetError, TimeoutError):
            pass

    def log_request(self, code="-", size="-"):
        if code != HTTPStatus.NO_CONTENT and not self.path.startswith("/latest-frame/"):
            super().log_request(code, size)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=18122)
    parser.add_argument("--config", type=Path, required=True, help="JSON configuration shared with the APK build")
    args = parser.parse_args()
    try:
        tokens = json.loads(args.config.read_text())["tokens"]
        values = [tokens[device] for device in DEVICES]
        if any(not isinstance(value, str) or len(value) < 32 or not value.isascii() or value.strip() != value
               for value in values) or values[0] == values[1]:
            raise ValueError("provide distinct ASCII tokens of at least 32 characters")
    except (OSError, ValueError, TypeError, KeyError) as error:
        parser.error(str(error))
    with ThreadingHTTPServer(("127.0.0.1", args.port), IngestHandler) as server:
        server.authorization = {device: f"Bearer {tokens[device]}".encode("ascii") for device in DEVICES}
        server.frames = {device: Frames() for device in DEVICES}
        server.serve_forever()


if __name__ == "__main__":
    main()
