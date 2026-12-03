"""Publish one Rokid HTTP multipart MJPEG stream to SRS using FFmpeg."""

import argparse
import json
import shutil
import signal
import subprocess
import sys
from pathlib import Path
from time import sleep
from urllib.parse import urlsplit


def stream_urls(config_path, device):
    config = json.loads(config_path.read_text(encoding="utf-8"))
    source = config["sources"][device]
    rtmp_base = config["rtmp_base_url"]
    if not isinstance(source, str):
        raise ValueError(f"sources[{device}] 必须是 HTTP MJPEG 地址")
    source = source.strip()
    input_url = urlsplit(source)
    if input_url.scheme not in ("http", "https") or not input_url.hostname:
        raise ValueError(f"请在 {config_path} 的 sources[{device}] 填写眼镜显示的 HTTP MJPEG 地址")
    if not isinstance(rtmp_base, str):
        raise ValueError("rtmp_base_url 必须是 rtmp://服务器:端口/live")
    rtmp_base = rtmp_base.strip().rstrip("/")
    output_url = urlsplit(rtmp_base)
    if (
        output_url.scheme != "rtmp"
        or not output_url.hostname
        or output_url.path != "/live"
        or output_url.query
        or output_url.fragment
    ):
        raise ValueError("rtmp_base_url 必须是 rtmp://服务器:端口/live")
    return source, f"{rtmp_base}/rokid-{device}"


def publish(command):
    with subprocess.Popen(command, start_new_session=True) as process:
        try:
            return process.wait()
        except KeyboardInterrupt:
            process.terminate()
            try:
                process.wait(timeout=4)
            except subprocess.TimeoutExpired:
                process.kill()
                process.wait()
            raise


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("device", choices=("0321", "0935"), help="眼镜编号")
    parser.add_argument("--config", type=Path, default=Path(__file__).with_name("streams.json"))
    parser.add_argument("--once", action="store_true", help="FFmpeg 退出后结束，便于联调")
    args = parser.parse_args()

    try:
        source, target = stream_urls(args.config, args.device)
    except FileNotFoundError:
        parser.error(f"找不到 {args.config}，请复制 streams.example.json 并填入眼镜地址")
    except (OSError, ValueError, TypeError, KeyError) as error:
        parser.error(f"{args.config} 配置无效：{error}")

    ffmpeg = shutil.which("ffmpeg")
    if ffmpeg is None:
        parser.error("请先安装带 libx264 的 FFmpeg")

    fps = 15
    # Multipart JPEG carries no timestamps. Stamp decoded frames by arrival
    # time before making the output frame rate constant.
    video_filter = f"setpts=(RTCTIME-RTCSTART)/(1000000*TB),fps={fps},pad=ceil(iw/2)*2:ceil(ih/2)*2"
    command = [
        ffmpeg, "-hide_banner", "-nostdin", "-loglevel", "warning",
        "-rw_timeout", "5000000", "-probesize", "32768", "-analyzeduration", "100000",
        "-f", "mpjpeg", "-i", source, "-map", "0:v:0", "-an",
        "-vf", video_filter,
        "-c:v", "libx264", "-pix_fmt", "yuv420p", "-preset", "veryfast",
        "-tune", "zerolatency", "-crf", "21", "-maxrate", "3M", "-bufsize", "3M",
        "-g", str(fps), "-keyint_min", str(fps), "-sc_threshold", "0",
        "-rw_timeout", "5000000", "-flvflags", "no_duration_filesize", "-f", "flv", target,
    ]

    def stop(_signum, _frame):
        raise KeyboardInterrupt

    signal.signal(signal.SIGTERM, stop)

    try:
        while True:
            print(f"[{args.device}] 启动转播", file=sys.stderr)
            code = publish(command)
            if args.once:
                return code if code >= 0 else 128 - code
            print(f"[{args.device}] FFmpeg 已退出（{code}），3 秒后重连", file=sys.stderr)
            sleep(3)
    except KeyboardInterrupt:
        return 0
    except OSError as error:
        print(f"[{args.device}] 无法运行 FFmpeg：{error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
