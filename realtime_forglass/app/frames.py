import asyncio
from dataclasses import dataclass
from io import BytesIO

import httpx
from PIL import Image, ImageOps


@dataclass(frozen=True)
class Frame:
    id: str
    received_at: str
    age_ms: int
    jpeg: bytes


class FrameSource:
    def __init__(self, client: httpx.AsyncClient, base_url: str):
        self.client = client
        self.base_url = base_url.rstrip("/")

    async def latest(self, device, session_id, max_age, *, resize=True):
        try:
            response = await self.client.get(f"{self.base_url}/latest-frame/{device}")
            if response.status_code != 200 or response.headers.get("X-Session-ID") != session_id:
                return None
            age = int(response.headers["X-Frame-Age-Ms"])
            if not 0 <= age <= max_age:
                return None
            jpeg = response.content
            if resize:
                jpeg = await asyncio.to_thread(for_model, jpeg)
            return Frame(response.headers["X-Frame-ID"], response.headers["X-Frame-Received-At"], age, jpeg)
        except (httpx.HTTPError, OSError, ValueError, KeyError, Image.DecompressionBombError):
            return None


def for_model(jpeg):
    with Image.open(BytesIO(jpeg)) as source:
        if source.width * source.height > 3840 * 2160:
            raise ValueError("JPEG too large")
        image = ImageOps.exif_transpose(source).convert("RGB")
        image.thumbnail((854, 480) if image.width >= image.height else (480, 854))
        for quality in (82, 65, 45):
            output = BytesIO()
            image.save(output, format="JPEG", quality=quality)
            if output.tell() <= 192_000:
                return output.getvalue()
    raise ValueError("JPEG exceeds model limit")
