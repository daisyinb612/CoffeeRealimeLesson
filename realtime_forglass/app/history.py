from datetime import datetime, timezone
from uuid import uuid4

from sqlalchemy import (
    JSON, Column, ForeignKey, Index, Integer, MetaData, String, Table,
    create_engine, insert, select, update,
)
from sqlalchemy.exc import IntegrityError

metadata = MetaData()


def text_column(name, **kwargs):
    return Column(name, String, **kwargs)


sessions = Table(
    "sessions", metadata, text_column("session_id", primary_key=True),
    text_column("device_id", nullable=False), text_column("started_at", nullable=False),
    text_column("ended_at"), text_column("status", nullable=False),
    Column("active_device", String, unique=True),
    Index("sessions_device_time", "device_id", "started_at"),
)
versions = Table(
    "parameter_versions", metadata, text_column("version_id", primary_key=True),
    Column("parameters", JSON, nullable=False), text_column("created_at", nullable=False),
    text_column("actor", nullable=False),
)
activations = Table(
    "parameter_activations", metadata, Column("id", Integer, primary_key=True),
    text_column("device_id", nullable=False),
    Column("version_id", ForeignKey("parameter_versions.version_id"), nullable=False),
    text_column("actor", nullable=False), text_column("activated_at", nullable=False),
    Index("activations_device", "device_id", "id"),
)
turns = Table(
    "chat_turns", metadata,
    Column("session_id", ForeignKey("sessions.session_id"), primary_key=True),
    text_column("turn_id", primary_key=True), text_column("started_at", nullable=False),
    text_column("ended_at"), Column("version_id", ForeignKey("parameter_versions.version_id")),
    Column("parameters", JSON, nullable=False), text_column("status", nullable=False),
    text_column("question"), text_column("answer"), text_column("error_code"),
    Column("first_audio_ms", Integer), Column("frames", JSON), Column("usage", JSON),
    Index("turns_session_time", "session_id", "started_at"),
)
recordings = Table(
    "recordings", metadata,
    Column("session_id", ForeignKey("sessions.session_id"), primary_key=True),
    text_column("status", nullable=False), text_column("error_code"),
)
parts = Table(
    "recording_parts", metadata,
    Column("session_id", ForeignKey("recordings.session_id"), primary_key=True),
    text_column("part_id", primary_key=True), text_column("object_key", nullable=False),
    text_column("started_at", nullable=False), Column("duration_ms", Integer, nullable=False),
)


def now():
    return datetime.now(timezone.utc).isoformat(timespec="milliseconds")


class History:
    def __init__(self, url, defaults):
        self.engine = create_engine(url, pool_pre_ping=True)
        metadata.create_all(self.engine)
        try:
            with self.engine.begin() as db:
                db.execute(insert(versions).values(
                    version_id="default", parameters=defaults, created_at=now(), actor="system",
                ))
        except IntegrityError:
            pass

    def one(self, query):
        with self.engine.connect() as db:
            row = db.execute(query).mappings().first()
            return dict(row) if row is not None else None

    def all(self, query):
        with self.engine.connect() as db:
            return [dict(row) for row in db.execute(query).mappings()]

    def execute(self, query):
        with self.engine.begin() as db:
            return db.execute(query).rowcount

    def create_session(self, device, session_id, archive):
        row = dict(session_id=session_id, device_id=device, status="active",
                   active_device=device, started_at=now())
        try:
            with self.engine.begin() as db:
                db.execute(insert(sessions).values(**row))
                db.execute(insert(recordings).values(
                    session_id=session_id, status="recording" if archive else "disabled",
                ))
        except IntegrityError:
            existing = self.session(session_id)
            if existing and existing["device_id"] == device:
                return existing
            return None
        return row

    def session(self, session_id):
        return self.one(select(sessions).where(sessions.c.session_id == session_id))

    def end_session(self, session_id):
        self.execute(update(sessions).where(
            sessions.c.session_id == session_id, sessions.c.status == "active",
        ).values(status="ended", active_device=None, ended_at=now()))
        return self.session(session_id)

    def version(self, version_id):
        return self.one(select(versions).where(versions.c.version_id == version_id))

    def active_version(self, device):
        active = self.one(select(activations).where(
            activations.c.device_id == device,
        ).order_by(activations.c.id.desc()).limit(1))
        return self.version(active["version_id"] if active else "default")

    def create_version(self, parameters):
        version_id = str(uuid4())
        self.execute(insert(versions).values(
            version_id=version_id, parameters=parameters, created_at=now(), actor="admin",
        ))
        return self.version(version_id)

    def activate(self, device, version_id):
        row = dict(device_id=device, version_id=version_id, actor="admin", activated_at=now())
        self.execute(insert(activations).values(**row))
        return row

    def start_turn(self, session_id, turn_id, version):
        try:
            self.execute(insert(turns).values(
                session_id=session_id, turn_id=turn_id, status="recording", started_at=now(),
                version_id=version["version_id"], parameters=version["parameters"],
            ))
        except IntegrityError:
            return False
        return True

    def finish_turn(self, session_id, turn_id, **values):
        self.execute(update(turns).where(
            turns.c.session_id == session_id, turns.c.turn_id == turn_id,
        ).values(ended_at=now(), **values))

    def recover(self):
        self.execute(update(turns).where(turns.c.status == "recording").values(
            status="failed", error_code="server_restarted", ended_at=now(),
        ))
        self.execute(update(sessions).where(sessions.c.status == "active").values(
            status="ended", active_device=None, ended_at=now(),
        ))
        recorded = select(parts.c.session_id).distinct()
        self.execute(update(recordings).where(recordings.c.status == "recording").values(
            status="failed", error_code="server_restarted",
        ))
        self.execute(update(recordings).where(
            recordings.c.error_code == "server_restarted", recordings.c.session_id.in_(recorded),
        ).values(status="partial"))
