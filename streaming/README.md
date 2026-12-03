# Rokid 直播转播

两副眼镜使用固定的 SRS 流名 `rokid-0321` 和 `rokid-0935`。以下地址中的 `SRS_HOST` 替换成客户端可访问的 SRS 主机名或 IP。同机运行时使用 `127.0.0.1`。

| 眼镜 | RTMP 发布地址 | 评分脚本 HTTP-FLV | 网页 HLS |
| --- | --- | --- | --- |
| 0321 | `rtmp://SRS_HOST:1935/live/rokid-0321` | `http://SRS_HOST:18080/live/rokid-0321.flv` | `http://SRS_HOST:18080/live/rokid-0321.m3u8` |
| 0935 | `rtmp://SRS_HOST:1935/live/rokid-0935` | `http://SRS_HOST:18080/live/rokid-0935.flv` | `http://SRS_HOST:18080/live/rokid-0935.m3u8` |

## 眼镜主动推流

Coffee LiveCam 1.0.0-dev.5 在眼镜上通过 HTTPS 发布 JPEG 帧。服务器上的 `push_ingest.py` 将收到的帧提供给本机 `stream_push.py`，由 FFmpeg 转成 H.264 并发布到 SRS。眼镜换网或换 IP 后，仍使用按编号分配的同一条直播。

在服务器上为 `0321` 和 `0935` 分别生成发布令牌。打包和服务器使用同一份私有 JSON，包含 `https_ingest_base`（HTTPS 域名下代理到 `/ingest` 的路径）和 `tokens`（设备编号到令牌的映射）。使用 `python3 push_ingest.py --config /path/to/publish.json` 启动接收器。HTTPS 代理只转发 `/ingest/0321` 和 `/ingest/0935` 到接收器的回环端口 `18122`。给两路转播配置的采集地址分别是 `http://127.0.0.1:18122/source/0321` 和 `http://127.0.0.1:18122/source/0935`。

## 启动 SRS

如果已有 SRS，启用 `http_remux` 和 `hls` 即可使用已有服务器。以下方式用 Docker Compose 启动本地 SRS，命令在 `streaming/` 运行。

```sh
docker compose up -d
```

本地配置将 RTMP 和 HTTP 都绑定到回环地址。转播电脑和 SRS 分开部署时，在 SRS 主机启动 Compose 时设置 `SRS_RTMP_BIND` 为转播电脑能访问的内网地址。网页或评分脚本在其他电脑运行时，给 `SRS_HTTP_BIND` 设置它们能访问的地址。如果评分网页走 HTTPS，设置 HTTPS 的 SRS 访问地址或同源代理。

## 启动转播

在能访问眼镜 MJPEG 和 SRS RTMP 的电脑安装 Python 3 和带 `libx264` 的 FFmpeg。以下命令在 `streaming/` 运行。

```sh
cp streams.example.json streams.json
```

将服务器接收器的 `/source/` 地址填到 `streams.json` 的 `sources` 对应编号。旧版局域网 MJPEG APK 可以继续用眼镜显示的 `http://眼镜IP:8080/` 作为采集地址。SRS 在另一台机器时，也更新 `rtmp_base_url` 中的主机名。两个终端各启动一路，方便单独重连和查看日志。

```sh
python3 stream_push.py 0321
```

```sh
python3 stream_push.py 0935
```

默认在 FFmpeg 退出后重连。修改某副眼镜的采集地址后，重启对应脚本即可。

## 验证播放

本机运行 SRS 时，用 FFmpeg 验证两路分别能解出五秒画面。

```sh
for device in 0321 0935; do
  ffmpeg -hide_banner -rw_timeout 5000000 \
    -i "http://127.0.0.1:18080/live/rokid-${device}.flv" \
    -t 5 -an -f null -
done
```

等 SRS 生成 HLS 片段后，在网页选择对应编号并点击开始直播。网页默认使用其部署路径下的 `live/`，由同源代理转发到 SRS。本地调试可在 `frontend/.env.local` 中设置 `VITE_SRS_BASE_URL=http://127.0.0.1:18080`，让浏览器直连 SRS。修改后重启 Vite 或重新构建网页。评分脚本使用对应的 HTTP-FLV 地址。

## 直播记录

`stream_metrics.py` 每秒从 SRS 的 HLS 目录读取已出片的文件，按北京时间和设备编号将每分钟的统计写入 SQLite。通过同源代理提供 `/live-metrics.json?date=YYYY-MM-DD`，评分台菜单中的「直播记录」可按日期和设备查看。不需要一直开着网页。

```sh
python3 stream_metrics.py --hls-dir /path/to/srs/objs/nginx/html/live --database /path/to/live.sqlite3
```

记录包括每分钟首末出片时间、视频总时长、HLS 码率和出片速度。出片速度用相邻分片的视频时长除以实际出片间隔，跨断流的间隔不参与计算。评分台和独立直播页还会记录各浏览器成功显示首帧的时间与用时，最近 250 条保存在该浏览器中。当前眼镜上传的图像没有拍摄时间戳，记录无法反推出拍摄到显示的端到端延迟。
