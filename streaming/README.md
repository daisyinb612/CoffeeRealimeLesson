# Rokid 直播转播

两副眼镜使用固定的 SRS 流名 `rokid-0321` 和 `rokid-0935`。以下地址中的 `SRS_HOST` 替换成客户端可访问的 SRS 主机名或 IP。同机运行时使用 `127.0.0.1`。

| 眼镜 | RTMP 发布地址 | 评分脚本 HTTP-FLV | 网页 HLS |
| --- | --- | --- | --- |
| 0321 | `rtmp://SRS_HOST:1935/live/rokid-0321` | `http://SRS_HOST:18080/live/rokid-0321.flv` | `http://SRS_HOST:18080/live/rokid-0321.m3u8` |
| 0935 | `rtmp://SRS_HOST:1935/live/rokid-0935` | `http://SRS_HOST:18080/live/rokid-0935.flv` | `http://SRS_HOST:18080/live/rokid-0935.m3u8` |

当前 Coffee LiveCam APK 在眼镜上提供局域网 MJPEG 地址。开启传输后，把 App 显示的地址填到转播电脑上。转播电脑拉取这一路画面，由 FFmpeg 编成 H.264 并向 SRS 发布。眼镜换 IP 时只更新采集地址，评分脚本和网页继续使用上表的地址。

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

将两副眼镜显示的 `http://眼镜IP:8080/` 分别填到 `streams.json` 的 `sources` 对应编号。SRS 在另一台机器时，也更新 `rtmp_base_url` 中的主机名。两个终端各启动一路，方便单独重连和查看日志。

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

等 SRS 生成 HLS 片段后，在网页选择对应编号。要让评分页直接使用两个 SRS 直播地址，在 `frontend/.env.local` 中设置 `VITE_SRS_BASE_URL=http://127.0.0.1:18080`。如果网页通过同源代理转发 `/live/`，设置 `VITE_SRS_BASE_URL=/`。修改后重启 Vite 或重新构建网页。评分脚本使用对应的 HTTP-FLV 地址。
