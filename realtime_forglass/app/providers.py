import asyncio
import base64
import json
import re
import struct
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit
from uuid import uuid4

from websockets.asyncio.client import connect


INPUT_RATE = 16000
OUTPUT_RATE = 24000


class ProviderError(Exception):
    pass


def b64(data):
    return base64.b64encode(data).decode("ascii")


class LiveProvider:
    def __init__(self, settings, parameters):
        self.settings = settings
        self.parameters = parameters
        self.config, self.url, key = settings.provider(parameters["model"])
        self.seed = self.config["client"] == "seed_realtime"
        self.gemini = self.config["client"] == "gemini_live"
        self.moss = self.config["client"] == "moss_live"
        if self.seed:
            self.headers = {"X-Api-Key": key}
        elif self.gemini:
            self.headers = {"x-goog-api-key": key}
        else:
            self.headers = {"Authorization": f"Bearer {key}"}
            url = urlsplit(self.url)
            query = dict(parse_qsl(url.query), model=self.config["model_name"])
            self.url = urlunsplit(url._replace(query=urlencode(query)))
        self.socket = None
        self.sent_samples = 0
        self.moss_stream = {}
        self.output_rate = settings.moss_output_rate if self.moss else OUTPUT_RATE
        self.moss_audio_context = None
        self.moss_early = set()
        self.moss_committed = False

    async def start(self):
        self.socket = await connect(
            self.url, additional_headers=self.headers, open_timeout=10,
            close_timeout=2, max_size=4 * 1024 * 1024,
        )
        try:
            await asyncio.wait_for(self.configure(), 15)
        except BaseException:
            await self.socket.close()
            raise

    async def close(self):
        if self.socket:
            await self.socket.close()

    async def send(self, event, **fields):
        if self.moss:
            message = {"action": event, **fields}
        else:
            message = {"type": event, "event_id": uuid4().hex, **fields}
        await self.send_json(message)

    async def send_json(self, value):
        await self.socket.send(json.dumps(value, ensure_ascii=False))

    async def receive(self):
        message = await self.socket.recv()
        if isinstance(message, bytes) and self.moss:
            return "binary", message
        value = json.loads(message)
        kind = value.get("action" if self.moss else "type")
        data = (value.get("data") or {}) if self.moss else value
        if kind in {"error", "session.closing"} or "error" in value or (
            self.moss and data.get("error")
        ):
            raise ProviderError("upstream_error")
        return kind, data

    async def wait(self, expected):
        while True:
            kind, value = await self.receive()
            if kind == expected:
                return value

    async def configure(self):
        prompt = self.parameters["prompt"]
        voice = self.parameters["voice"] or self.config.get("voice")
        if self.seed:
            await self.send("session.create", session={
                "model": self.config["model_name"], "instructions": prompt,
                "audio": {"input": {"format": {"type": "pcm", "rate": INPUT_RATE}},
                          "output": {"format": {"type": "pcm_s16le", "rate": OUTPUT_RATE}, "voice": voice}},
                "extension": {"video": {"frame_format": "JPEG", "frame_rate": 1}},
            })
            await self.wait("session.created")
        elif self.gemini:
            setup = {
                "model": "models/" + self.config["model_name"],
                "generationConfig": {"responseModalities": ["AUDIO"]},
                "systemInstruction": {"parts": [{"text": prompt}]},
                "inputAudioTranscription": {}, "outputAudioTranscription": {},
                "realtimeInputConfig": {"automaticActivityDetection": {"disabled": True}},
            }
            if voice:
                setup["generationConfig"]["speechConfig"] = {
                    "voiceConfig": {"prebuiltVoiceConfig": {"voiceName": voice}},
                }
            await self.send_json({"setup": setup})
            _, result = await self.receive()
            if "setupComplete" not in result:
                raise ProviderError("setup_failed")
            await self.send_json({"realtimeInput": {"activityStart": {}}})
        elif self.moss:
            await self.send("attach_session", session_id=None)
            await self.wait("session_attached")
            await self.send("session.update", session={"instructions": prompt})
            await self.wait("session.updated")
            await self.send("media.mode", binary_protocol=self.config["binary_protocol"])
            await self.send("media.configure", playback="server", input_audio={"format": "pcm16"},
                            video={"stream": {"codecs": self.config["video_codecs"], "fps": 1},
                                   "interval_ms": 1000})
            media = await self.wait("media.configured")
            audio = media.get("input_audio") or {}
            self.moss_stream = (media.get("video") or {}).get("stream") or {}
            if audio.get("sample_rate") != INPUT_RATE or self.moss_stream.get("codec") != "vp8":
                raise ProviderError("unsupported_media")
            output = media.get("output_audio") or {}
            self.output_rate = int(output.get("sample_rate") or self.output_rate)
            await self.send("video.state", source="camera", enabled=True)
            await self.send("mic_state", enabled=True)
        else:
            await self.wait("session.created")
            await self.send("session.update", session={
                "instructions": prompt, "modalities": ["text", "audio"], "turn_detection": None,
                "input_audio_transcription": {"model": "qwen3-asr-flash-realtime"},
                "audio": {
                    "input": {"format": {"type": "pcm", "sample_rate": INPUT_RATE, "sample_format": "s16le",
                                         "channels": 1, "packing": "interleaved", "channel_layout": "mono"}},
                    "output": {"voice": voice, "format": {"type": "pcm", "sample_rate": OUTPUT_RATE}},
                },
            })
            await self.wait("session.updated")

    async def audio(self, pcm):
        if self.moss:
            await self.socket.send(b"\x00" + pcm)
        elif self.gemini:
            await self.send_json({"realtimeInput": {"audio": {"mimeType": "audio/pcm;rate=16000", "data": b64(pcm)}}})
        else:
            await self.send("input_audio_buffer.append", audio=b64(pcm))
        self.sent_samples += len(pcm) // 2

    async def image(self, jpeg):
        if self.moss:
            cap = min(int(self.moss_stream.get("max_long_side", 640)), 854)
            process = await asyncio.create_subprocess_exec(
                "ffmpeg", "-nostdin", "-loglevel", "error", "-f", "image2pipe", "-c:v", "mjpeg", "-i", "pipe:0",
                "-frames:v", "1", "-vf", f"scale={cap}:{cap}:force_original_aspect_ratio=decrease:force_divisible_by=2",
                "-an", "-c:v", "libvpx", "-pix_fmt", "yuv420p", "-threads", "1", "-deadline", "realtime",
                "-cpu-used", "8", "-lag-in-frames", "0", "-f", "ivf", "pipe:1",
                stdin=asyncio.subprocess.PIPE, stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.DEVNULL,
            )
            try:
                encoded, _ = await asyncio.wait_for(process.communicate(jpeg), 4)
            finally:
                if process.returncode is None:
                    process.kill()
                    await process.wait()
            if process.returncode or len(encoded) < 45 or encoded[:4] != b"DKIF":
                raise ProviderError("video_encode_failed")
            start = struct.unpack_from("<H", encoded, 6)[0]
            size = struct.unpack_from("<I", encoded, start)[0]
            payload = encoded[start + 12:]
            if len(payload) != size or not payload or payload[0] & 1:
                raise ProviderError("video_encode_failed")
            await self.socket.send(struct.pack("<BQB", 0x05, self.sent_samples, 1) + payload)
        elif self.gemini:
            await self.send_json({"realtimeInput": {"video": {"mimeType": "image/jpeg", "data": b64(jpeg)}}})
        else:
            await self.send("input_image_buffer.append", image=b64(jpeg))

    async def commit(self):
        if self.gemini:
            await self.send_json({"realtimeInput": {"activityEnd": {}}})
        elif self.moss:
            self.moss_committed = True
            # Deliver a silence tail on the same clock as CoffeeJudge's Live client.
            for _ in range(50):
                await self.audio(bytes(640))
                await asyncio.sleep(0.02)
            await self.send("mic_state", enabled=False)
        else:
            await self.send("input_audio_buffer.commit")
            if self.seed:
                await self.send("input_audio_mute.commit")

    async def events(self):
        while True:
            kind, event = await self.receive()
            if self.gemini:
                content = event.get("serverContent") or {}
                if content.get("interrupted"):
                    raise ProviderError("upstream_interrupted")
                for part in (content.get("modelTurn") or {}).get("parts", []):
                    if part.get("thought"):
                        continue
                    blob = part.get("inlineData") or {}
                    mime = blob.get("mimeType", "")
                    if mime.startswith("audio/pcm"):
                        match = re.search(r"\brate=(\d+)", mime)
                        rate = int(match.group(1)) if match else OUTPUT_RATE
                        yield "audio", (base64.b64decode(blob["data"], validate=True), rate)
                    elif part.get("text"):
                        yield "text_delta", part["text"]
                for field, label in (("inputTranscription", "question_delta"), ("outputTranscription", "transcript_delta")):
                    if text := (content.get(field) or {}).get("text"):
                        yield label, text
                if content.get("turnComplete"):
                    yield "done", event.get("usageMetadata")
            elif self.moss:
                if kind == "binary":
                    if self.moss_audio_context is not None and self.moss_audio_context not in self.moss_early:
                        yield "audio", (event, self.output_rate)
                    self.moss_audio_context = None
                    continue
                turn = (event.get("run_id"), event.get("turn_id"))
                if turn[0] and not self.moss_committed:
                    self.moss_early.add(turn)
                if kind == "input.transcript.done" and event.get("text"):
                    yield "question", event["text"]
                if not self.moss_committed or turn in self.moss_early:
                    continue
                if kind == "response.audio.context":
                    self.moss_audio_context = turn
                elif kind == "output.transcript.done" and event.get("text"):
                    yield "transcript", event["text"]
                elif kind == "response.ended" and turn[0]:
                    if event.get("status") != "completed":
                        raise ProviderError("upstream_interrupted")
                    yield "done", event.get("usage")
            elif kind == "input_audio_buffer.committed" and not self.seed:
                await self.send("response.create")
            elif kind in {"response.audio.delta", "response.output_audio.delta"}:
                yield "audio", (base64.b64decode(event["delta"], validate=True), OUTPUT_RATE)
            elif kind in {"response.audio_transcript.done", "response.output_audio_transcript.done"}:
                yield "transcript", event.get("transcript") or event.get("text") or ""
            elif kind in {"response.text.done", "response.output_text.done"}:
                yield "text", event.get("text") or ""
            elif kind in {"conversation.item.input_audio_transcription.completed", "input_audio_transcription.completed"}:
                yield "question", event.get("transcript") or event.get("text") or ""
            elif kind == "response.done":
                response = event.get("response") or {}
                if response.get("status") in {"failed", "cancelled", "canceled", "incomplete"}:
                    raise ProviderError("upstream_incomplete")
                for output in response.get("output") or []:
                    for content in output.get("content") or []:
                        if text := content.get("transcript") or content.get("text"):
                            yield "final_text", text
                yield "done", response.get("usage")
