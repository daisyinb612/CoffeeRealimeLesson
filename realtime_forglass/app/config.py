import json
import os
from pathlib import Path
from urllib.parse import urlsplit

from dotenv import dotenv_values, load_dotenv


ROOT = Path(__file__).resolve().parent.parent
DEFAULT_MODEL = "qwen3.8-omni-flash-realtime"
DEVICES = ("0321", "0935")
PREFIX = "/api/v1/rokid"


class Settings:
    def __init__(self):
        load_dotenv(ROOT / ".env")
        self.models = json.loads((ROOT / "model_list.json").read_text())["realtime_model"]
        self.history_page = Path(__file__).with_name("history.html")
        credentials = os.getenv("ROKID_PROVIDER_ENV_FILES", "")
        self.provider_env = {}
        for path in filter(None, credentials.split(os.pathsep)):
            self.provider_env.update(dotenv_values(path))
        self.tokens = {}
        publish_config = os.getenv("ROKID_PUBLISH_CONFIG")
        if publish_config:
            tokens = json.loads(Path(publish_config).read_text())["tokens"]
            self.tokens = {device: tokens[device] for device in DEVICES}
            if any(not isinstance(token, str) or len(token) < 32 for token in self.tokens.values()) or (
                len(set(self.tokens.values())) != len(DEVICES)
            ):
                raise ValueError("Invalid Rokid publish tokens")
        self.admin_token = os.getenv("ROKID_ADMIN_TOKEN", "")
        self.data_dir = Path(os.getenv("ROKID_DATA_DIR", ROOT / "data")).resolve()
        self.data_dir.mkdir(parents=True, exist_ok=True, mode=0o700)
        self.database_url = os.getenv("ROKID_DATABASE_URL", f"sqlite:///{self.data_dir / 'history.db'}")
        self.frames_url = os.getenv("ROKID_FRAMES_URL", "http://127.0.0.1:18122")
        self.srs_url = os.getenv("ROKID_SRS_URL", "http://127.0.0.1:18080/live").rstrip("/")
        self.bucket = os.getenv("ROKID_RECORDING_BUCKET")
        self.s3_endpoint = os.getenv("ROKID_S3_ENDPOINT")
        self.archive = os.getenv("ROKID_RECORDING_ENABLED", "1") == "1"
        self.inactive_seconds = int(os.getenv("ROKID_SESSION_GRACE", "60"))
        self.max_turn_seconds = int(os.getenv("ROKID_MAX_TURN_SECONDS", "45"))
        self.reply_timeout = float(os.getenv("ROKID_REPLY_TIMEOUT", "45"))
        self.moss_output_rate = int(os.getenv("MOSS_OUTPUT_SAMPLE_RATE", "24000"))
        self.default_parameters = {
            "model": DEFAULT_MODEL,
            "prompt": "你是咖啡实操助手。结合佩戴者的问题和眼镜画面，用简短清晰的中文回答。看不清时直接说明。",
            "voice": self.models[DEFAULT_MODEL].get("voice", "Tina"),
            "frame_interval_ms": 1000,
            "max_frame_age_ms": 2000,
        }

    def provider_value(self, name):
        return os.getenv(name) or self.provider_env.get(name)

    def provider(self, model_id):
        config = self.models[model_id]
        key_names = [config["api_key_env"], *config.get("api_key_fallback_envs", [])]
        key = next((v for name in key_names if (v := self.provider_value(name))), None)
        if not key:
            raise ValueError(f"缺少模型凭据 {key_names[0]}")
        endpoint = self.provider_value(config["base_url_env"]) or config["base_url"]
        url = urlsplit(endpoint)
        if url.scheme != "wss" or not url.hostname or url.username or url.password or url.fragment:
            raise ValueError("模型连接地址须为 WSS")
        return config, endpoint, key

    def model_list(self):
        return [
            {
                "id": name,
                "model_name": value["model_name"],
                "configured": any(self.provider_value(env) for env in
                                  [value["api_key_env"], *value.get("api_key_fallback_envs", [])]),
                "default_voice": value.get("voice"),
            }
            for name, value in self.models.items()
        ]
