# Rokid 实时后端

`realtime_forglass/` 处理模型会话、聊天与录像历史、参数版本。眼镜端仍在 `../glassAPP/`，通过 HTTPS 上传画面，通过 WSS 录音与收听回复。`../streaming/push_ingest.py` 向本地后端提供独立的最新帧，FFmpeg 从原有 MJPEG 队列转播。

## 启动

在本目录建立 Python 3.11+ 虚拟环境并安装本项目依赖。按 `.env.example` 配置服务。已有 `.env` 时补充部署项，保留模型凭据项。

```bash
python -m venv .venv
.venv/bin/pip install .
.venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 18125 --workers 1
```

现有服务器的 `ROKID_PUBLISH_CONFIG` 可指向 `/home/maxuejiao/CoffeeRealtimeLesson/.deploy/rokid/publish.json`。这套 SRS 的内网 `ROKID_SRS_URL` 是 `http://127.0.0.1:18123/live`，仓库 Compose 默认使用 18080。配置 `ROKID_ADMIN_TOKEN` 后，打开 `/api/v1/rokid/history` 输入管理令牌，查看聊天和录像、保存与启用参数版本。

默认使用本地 SQLite 和受限目录中的 MP4，适合单机联调。部署时可配置 PostgreSQL 的 `ROKID_DATABASE_URL` 和私有 S3 兼容存储的 `ROKID_RECORDING_BUCKET`，按存储配置提供凭据。录制依赖 `ffmpeg` 和 `ffprobe`，MOSS 还需要 `libvpx`。同设备的连接管理与录制任务运行在单个服务进程。

HTTPS 代理将 `/api/v1/rokid/` 转到服务端口，WebSocket 路径保留 `Upgrade` 和 `Connection` 头并允许长连接。原有 JPEG 上传请求应转发 `X-Session-ID`。最新帧接口 `/latest-frame/` 由画面接收器在本机提供。

### Rokid 0321 和 0935 公网部署

现有 HTTPS 网关将 `/skill/public/52025/` 下的请求转给本机 `52025`，并去掉此前缀。在项目 Nginx 的 `http` 块中设置连接头映射。

```nginx
map $http_upgrade $rokid_connection_upgrade {
    default upgrade;
    '' close;
}
```

在监听 `52025` 的 `server` 块中加入问答代理。

```nginx
location ^~ /api/v1/rokid/ {
    proxy_pass http://127.0.0.1:18125;
    proxy_http_version 1.1;
    proxy_set_header Host $http_host;
    proxy_set_header Authorization $http_authorization;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection $rokid_connection_upgrade;
    proxy_buffering off;
    proxy_read_timeout 180s;
    proxy_send_timeout 180s;
}
```

用仓库当前的 `streaming/push_ingest.py` 在 `18122` 运行 JPEG 接收器，并继续使用原有设备令牌、推流地址和两路转播配置。在用于打包的私有 `publish.json` 中，将 `https_realtime_base` 设为 `https://innojudge.ecnu.edu.cn/skill/public/52025/api/v1/rokid`，按设备编号重新打包并覆盖安装。问答地址写在 APK 内。使用原开发签名可覆盖安装同一应用。

## 模型

`model_list.json` 保留 CoffeeJudge 的四类实时模型，默认启用 Qwen 3.8。Qwen 使用飞书评测文档给出的北京工作空间和对应 Key，其中工作空间专属地址通过 `DASHSCOPE_REALTIME_URL` 覆盖。服务端从环境、同目录私有 `.env` 或 `ROKID_PROVIDER_ENV_FILES` 读取 Key。模型列表 API 只返回可展示字段和本地凭据是否已配置。

| 目录项 | 凭据环境变量 | 联调结果 |
| --- | --- | --- |
| `qwen3.8-omni-flash-realtime` | `DASHSCOPE_API_KEY` | 发送合成语音和 JPEG，收到 24 kHz 流式 PCM |
| `seed-realtime` | `SEED_REALTIME_API_KEY` | 发送合成语音和 JPEG，收到流式 PCM |
| `gemini-3.8-live-yinli` | `YINLI_GEMINI_API_KEY` | 网关返回 HTTP 200，未升级到 WebSocket |
| `moss-live-1.0` | `MOSS_API_KEY` | 服务端返回 HTTP 402 |

MOSS 的 VP8、二进制音频和自动判停在服务恢复后需要实测。Gemini 的会话事件和返回音频在可用网关上需要实测。

## 接口

以下路径均以 `/api/v1/rokid` 为前缀。FastAPI 的 `/docs` 可查看 HTTP 接口。

| 请求 | 用途 |
| --- | --- |
| `POST /sessions`、`POST /sessions/{session_id}/end` | 设备开启和结束场次，使用发布令牌 |
| `WS /realtime/{device_id}?session_id=…` | 眼镜问答。JSON 控制消息搭配单声道 16-bit 裸 PCM 二进制帧。上行 16 kHz，下行采样率由 `reply.start` 通知 |
| `GET /models` | 管理端可选模型 |
| `GET /sessions`、`GET /sessions/{session_id}/chat` | 场次和聊天历史 |
| `GET /sessions/{session_id}/recording` | 录像状态与片段路径，片段可经管理端授权播放 |
| `GET/POST /parameter-versions` | 参数版本 |
| `GET/POST /devices/{device_id}/parameter-activations` | 查询生效记录或启用指定版本，下一轮生效 |

后端帧时间是接收时间，录像时间取片段开始时的服务端记录。聊天到视频片段的跳转位置是近似值。独立历史页面通过短期回看地址请求录像。现有评分台菜单接入和录像保留期任务属于后续部署工作。

[架构文档](../glassqwenAPP/ARCHITECTURE.md) · [Rokid 眼镜 APK](../glassAPP/README.md)
