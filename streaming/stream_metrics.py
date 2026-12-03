"""Record completed Rokid HLS segments and serve per-minute statistics."""

import argparse
import base64
import binascii
import hmac
import json
import logging
import re
import sqlite3
from contextlib import closing
from datetime import date, datetime, time, timedelta
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from secrets import token_urlsafe
from time import monotonic, time_ns
from urllib.parse import parse_qs, urlsplit
from zoneinfo import ZoneInfo


DEVICES = ("0321", "0935")
SECOND = 1_000_000_000
MINUTE = 60 * SECOND
ONLINE_SECONDS = 10
TIME_ZONE = ZoneInfo("Asia/Shanghai")
SEGMENT = re.compile(r"#EXTINF:([0-9]+(?:\.[0-9]+)?),[^\n]*\n(?:/live/|\./)?(rokid-(0321|0935)-(\d+)\.ts)(?:\?[^\n]*)?$")


def connect(path):
    return sqlite3.connect(path, timeout=2)


def initialize(db):
    db.executescript("""
        PRAGMA journal_mode = WAL;
        CREATE TABLE IF NOT EXISTS streams (
            device TEXT PRIMARY KEY, sequence INTEGER NOT NULL, last_ns INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS minutes (
            minute INTEGER, device TEXT, first_ns INTEGER NOT NULL, last_ns INTEGER NOT NULL,
            segments INTEGER NOT NULL, media_s REAL NOT NULL, bytes INTEGER NOT NULL,
            pace_media_s REAL NOT NULL, pace_wall_s REAL NOT NULL,
            PRIMARY KEY (minute, device)
        );
    """)


def segments(directory, device, cutoff):
    try:
        playlist = (directory / f"rokid-{device}.m3u8").read_text(encoding="utf-8")
    except (FileNotFoundError, UnicodeError):
        return []
    samples = []
    for duration, name, stream, sequence in SEGMENT.findall(playlist):
        if stream != device or not 0 < float(duration) <= 30:
            continue
        try:
            segment = (directory / name).stat()
        except FileNotFoundError:
            continue  # SRS may have rotated the window after the playlist was read.
        if segment.st_ctime_ns >= cutoff and segment.st_size:
            samples.append((segment.st_ctime_ns, int(sequence), float(duration), segment.st_size))
    return sorted(samples)


def collect(db, directory, now):
    cutoff = now - 20 * SECOND
    with db:
        for device in DEVICES:
            previous = db.execute("SELECT last_ns, sequence FROM streams WHERE device = ?", (device,)).fetchone()
            for published, sequence, duration, size in segments(directory, device, cutoff):
                if previous and (published, sequence) <= previous:
                    continue
                interval = (published - previous[0]) / SECOND if previous and sequence == previous[1] + 1 else 0
                if not 0 < interval < ONLINE_SECONDS:
                    interval = 0
                db.execute("""
                    INSERT INTO minutes VALUES (?, ?, ?, ?, 1, ?, ?, ?, ?)
                    ON CONFLICT (minute, device) DO UPDATE SET
                        last_ns = excluded.last_ns, segments = segments + 1,
                        media_s = media_s + excluded.media_s, bytes = bytes + excluded.bytes,
                        pace_media_s = pace_media_s + excluded.pace_media_s,
                        pace_wall_s = pace_wall_s + excluded.pace_wall_s
                """, (published // MINUTE, device, published, published, duration, size, duration if interval else 0, interval))
                db.execute("""
                    INSERT INTO streams VALUES (?, ?, ?)
                    ON CONFLICT (device) DO UPDATE SET sequence = excluded.sequence, last_ns = excluded.last_ns
                """, (device, sequence, published))
                previous = published, sequence


def report(db, day, now):
    start = int(datetime.combine(day, time.min, TIME_ZONE).timestamp()) // 60
    end = int(datetime.combine(day + timedelta(days=1), time.min, TIME_ZONE).timestamp()) // 60
    db.row_factory = sqlite3.Row
    rows = db.execute("""
        SELECT minute * 60000 AS minute, device, first_ns / 1000000 AS first, last_ns / 1000000 AS last,
               segments, ROUND(media_s, 2) AS seconds, ROUND(bytes * 8.0 / media_s / 1000000, 3) AS mbps,
               ROUND(pace_media_s / NULLIF(pace_wall_s, 0), 2) AS pace
        FROM minutes WHERE minute >= ? AND minute < ? ORDER BY minute DESC, device
    """, (start, end))
    streams = {
        row["device"]: {"last": row["last_ns"] // 1_000_000, "online": 0 <= now - row["last_ns"] < ONLINE_SECONDS * SECOND}
        for row in db.execute("SELECT device, last_ns FROM streams")
    }
    return {"date": day.isoformat(), "updated": now // 1_000_000, "streams": streams, "minutes": [dict(row) for row in rows]}


class Handler(BaseHTTPRequestHandler):
    def authorized(self):
        scheme, _, credentials = self.headers.get("Authorization", "").partition(" ")
        if scheme.lower() == "basic":
            try:
                supplied = base64.b64decode(credentials, validate=True)
            except (ValueError, binascii.Error):
                supplied = b""
            if hmac.compare_digest(supplied, self.server.authorization):
                return True
        self.send_response(HTTPStatus.UNAUTHORIZED)
        self.send_header("WWW-Authenticate", 'Basic realm="Rokid live records"')
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", "0")
        self.end_headers()
        return False

    def do_GET(self):
        request = urlsplit(self.path)
        if request.path != "/live-metrics.json":
            self.send_error(HTTPStatus.NOT_FOUND)
            return
        if not self.authorized():
            return
        try:
            default = datetime.now(TIME_ZONE).date().isoformat()
            day = date.fromisoformat(parse_qs(request.query).get("date", [default])[0])
            if not 2000 <= day.year <= 2099:
                raise ValueError("date out of range")
        except ValueError:
            self.send_error(HTTPStatus.BAD_REQUEST, "Invalid date")
            return
        try:
            with closing(connect(self.server.database)) as db:
                body = json.dumps(report(db, day, time_ns()), separators=(",", ":")).encode()
        except sqlite3.Error:
            logging.exception("Could not read live metrics")
            self.send_error(HTTPStatus.SERVICE_UNAVAILABLE)
            return
        self.send_response(HTTPStatus.OK)
        self.send_header("Content-Type", "application/json")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        try:
            self.wfile.write(body)
        except (BrokenPipeError, ConnectionResetError):
            pass

    def log_request(self, code="-", size="-"):
        if code != HTTPStatus.OK:
            super().log_request(code, size)


class Server(ThreadingHTTPServer):
    def __init__(self, port, database, directory, password_file):
        self.database = database
        self.directory = directory
        self.next_sample = 0
        database.parent.mkdir(parents=True, exist_ok=True)
        if not password_file.exists():
            with password_file.open("x", opener=private_file) as file:
                file.write(token_urlsafe(24) + "\n")
        password = password_file.read_text().strip()
        if len(password) < 24 or not password.isascii():
            raise ValueError("Live metrics password must be at least 24 ASCII characters")
        self.authorization = f"rokid:{password}".encode("ascii")
        with closing(connect(database)) as db:
            initialize(db)
        super().__init__(("127.0.0.1", port), Handler)

    def service_actions(self):
        now = monotonic()
        if now < self.next_sample:
            return
        self.next_sample = now + 1
        try:
            with closing(connect(self.database)) as db:
                collect(db, self.directory, time_ns())
        except (OSError, sqlite3.Error):
            logging.exception("Could not collect live metrics")


def private_file(path, flags):
    import os

    return os.open(path, flags, 0o600)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=18124)
    parser.add_argument("--hls-dir", type=Path, required=True)
    parser.add_argument("--database", type=Path, required=True)
    parser.add_argument("--password-file", type=Path)
    args = parser.parse_args()
    password_file = args.password_file or args.database.with_suffix(".password")
    with Server(args.port, args.database, args.hls_dir, password_file) as server:
        server.serve_forever(poll_interval=0.5)


if __name__ == "__main__":
    main()
