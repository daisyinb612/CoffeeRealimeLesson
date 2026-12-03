# Rokid Glasses × Qwen 实时交互架构

首版面向当前运行 Coffee LiveCam 的 Rokid Glasses。佩戴者在直播过程中发起语音提问，Qwen 根据眼镜传来的画面和问题生成语音，眼镜通过镜腿扬声器边接收边播放。网页同时观看直播，课后可按场次查阅问答、回放视频和核对当时使用的参数。眼镜直接连接自家后端，后端接入百炼 `qwen3.8-omni-flash-realtime`。 [Coffee LiveCam](../glassAPP/README.md) · [百炼模型规格](https://help.aliyun.com/zh/model-studio/qwen3-8-omni-flash-realtime)

## 组件和数据流

```mermaid
flowchart LR
    G["Rokid 眼镜 App"] -->|"HTTPS 上传 JPEG"| I["现有画面接收器"]
    I -->|"内网 MJPEG"| S["FFmpeg → SRS"]
    S -->|"HLS / HTTP-FLV"| W["直播网页与评分端"]
    I -->|"内网读取指定设备的最新 JPEG"| A["自家实时会话服务"]
    G <-->|"WSS · 提问语音、回复音频、控制"| A
    A <-->|"WSS · 音频、画面、模型事件"| Q["百炼 Qwen Omni Realtime 3.8"]
    G -->|"AudioTrack"| P["镜腿扬声器"]
    S -->|"内网 HTTP-FLV"| R["录像任务"]
    A -->|"场次、问答和参数版本"| D["SQLite / PostgreSQL"]
    R -->|"录像状态和片段索引"| D
    R -->|"录像文件"| O["私有文件目录 / 对象存储"]
```

| 组件 | 责任 |
| --- | --- |
| Rokid 眼镜 App | 在现有眼镜 APK 中复用相机采集和 `CloudPublisher` 的 JPEG 上传。新增问答状态、`AudioRecord` 录音、WebSocket 客户端和 `AudioTrack` 播放。直播与问答共用一次相机采集。 |
| 画面接收器 | 在 `streaming/push_ingest.py` 收到并验证一批 JPEG 后，更新最新帧缓存，同时投递到该设备的现有直播队列。 |
| 实时会话服务 | 在 `realtime_forglass/` 实现，首版作为同机独立进程部署，建议用 Python/FastAPI。验证设备身份、管理场次和问答、读取画面、连接百炼并流式回传模型音频。 |
| 转播 | `stream_push.py` 从现有 `/source/{device_id}` 拉 MJPEG，FFmpeg 发布到 SRS。网页 HLS 和评分端 HTTP-FLV 使用现有流名 `rokid-0321` 和 `rokid-0935`。 |
| 历史与录像 | `realtime_forglass/` 提供历史查询和参数管理 API。独立录像任务从 SRS 拉流。单机联调用 SQLite 与本地 MP4，通过部署配置切换 PostgreSQL 和私有对象存储。 |

`/source/{device_id}` 每次读取会从队列取走 JPEG。模型服务通过新增的仅回环可访问的 `GET /latest-frame/{device_id}` 读取最新 JPEG，校验返回的场次 ID，并按帧 ID 去重。升级后的 APK 在 JPEG 上传请求头附带 `session_id`，方便区分同一设备前后两场。现有上传包没有拍摄时间戳，帧龄以服务端接收时间计算。Qwen 的压缩、采样和等待发生在实时服务进程中，接收器更新缓存后即可继续转播。 [现有转播流程](../streaming/README.md#眼镜主动推流) · [JPEG 接收与消费逻辑](../streaming/push_ingest.py)

## 从提问到播出

1. **开始直播。** 用户轻触触控板开始直播，返回或退出应用停止直播。开始时眼镜生成 `session_id` 并向自家后端登记，后台启动录像任务。收到 `session.ready` 后，眼镜显示问答已连接并播放一次开场白。直播期间单指轻触一次开始录音，检测到说话后停顿约一秒自动提交。眼镜在推流状态下方显示「正在和 Qwen 对话」及录音、等待或播音进度。 [现有眼镜操作](../glassAPP/README.md#眼镜实时问答) · [Rokid 按键文档](https://custom.rokid.com/prod/rokid_web/ff28c865a9634876be98cbc293588460/pc/cn/index.html?documentId=89cdeabac11f493bab24eac21150b984)
2. **开始一轮问答。** 眼镜在直播期间维持一条到自家后端的 WSS，开始录音时发送 `turn.start`。后端登记该轮及生效参数版本，同时开启百炼连接并暂存已收到的音频块。收到 `session.created` 后配置音频与文本输出、用户语音转录、Manual 模式（`turn_detection: null`）及课程提示词。收到 `session.updated` 后开始转发音频。每轮建立独立的百炼会话，自家后端的场次 ID 将各轮归入同一份聊天历史。 [百炼 WebSocket 会话](https://help.aliyun.com/zh/model-studio/omni-realtime-websocket-access) · [百炼用户语音转录事件](https://help.aliyun.com/zh/model-studio/server-events#conversation-item-input-audio-transcription-completed)
3. **输入语音和画面。** 后端用 `input_audio_buffer.append` 送入首个音频块，再按约 1 张/秒通过 `input_image_buffer.append` 送入同设备的新 JPEG。模型侧从 480p 起步，服务端确认单张 Base64 编码后的大小在官方 256 KB 限制内。首版以 **接收后 2 秒**作为可配置的帧龄初值。提交前检查本轮最后一张已发送的画面，缺失或过旧时补取一次。拿不到符合条件的画面时显示「画面暂不可用，请重试」，结束本轮。 [百炼图片输入规则](https://help.aliyun.com/zh/model-studio/client-events#input-image-buffer-append)
4. **提交并生成回复。** 眼镜在本地检测说话后的停顿，发送最后的录音块并释放麦克风，再发送 `turn.commit`。后端在同一百炼会话中提交 `input_audio_buffer.commit`，收到 `input_audio_buffer.committed` 后发送 `response.create`。 [百炼 Manual 模式](https://help.aliyun.com/zh/model-studio/realtime#realtime-image-input)
5. **开始播音并保存记录。** 后端逐块 Base64 解码 `response.audio.delta`，将二进制 PCM 发给眼镜。眼镜缓冲首批数据后立即用 `AudioTrack` 播放。本轮麦克风在提交时停止，眼镜在本地缓冲播完后才恢复可提问。后台收集用户语音转录，并用 `response.audio_transcript.done` 记录模型说出的文本。收到 `response.done` 后检查模型状态并结束音频流，历史写入和等待晚到的转录使用独立的后台处理。 [百炼流式音频事件](https://help.aliyun.com/zh/model-studio/server-events#response-audio-delta) · [百炼回复转录事件](https://help.aliyun.com/zh/model-studio/server-events#response-audio-transcript-done)

## 应用接口

现有反向代理增加 `wss://<自家域名>/api/v1/rokid/realtime/{device_id}?session_id=…`，这样眼镜可以主动连接。握手使用 `Authorization: Bearer <设备令牌>`，首版复用当前每台设备独立的发布令牌。服务端校验令牌、设备编号和场次归属，再绑定连接与画面读取。百炼 API Key 和业务空间 ID 由实时服务配置，模型 ID 从该轮生效的参数版本读取。 [百炼地址与鉴权](https://help.aliyun.com/zh/model-studio/omni-realtime-websocket-access)

| 方向 | 消息 | 语义 |
| --- | --- | --- |
| 眼镜 → 后端 | `turn.start` | JSON，包含眼镜生成的 `turn_id`。连接上同一时刻只处理一轮。 |
| 眼镜 → 后端 | 二进制 PCM | 开始录音后按顺序发送给当前轮次。每块包含完整的 PCM 样本。 |
| 眼镜 → 后端 | `turn.commit` / `turn.cancel` | JSON，携带 `turn_id`。提交前先发完录音数据，相同轮次重复提交只触发一次生成。 |
| 后端 → 眼镜 | `reply.start`、二进制 PCM、`reply.end` | 第一块前发 `reply.start` 和实际采样率，最后一块后发 `reply.end`。两个控制消息都带 `turn_id`，结束消息表示数据已发完，眼镜继续播放缓冲余量。 |
| 后端 → 眼镜 | `turn.cancelled` / `turn.error` | JSON，携带 `turn_id`。发送终止事件前丢弃这一轮尚未发出的音频，异常事件附带可识别的错误码。 |

眼镜与后端之间用 JSON 文本帧传控制、用二进制帧传 PCM。双方顺序发送，每条连接只接收当前轮次的 PCM。取消时眼镜立即清空播放缓存并丢弃该轮后续音频，收到终止事件或重新连上后可以开始下一轮。到百炼的 WebSocket 由后端将音频和 JPEG 编成 API 要求的 Base64 消息。

| 数据 | 首版格式 |
| --- | --- |
| 眼镜麦克风 → 百炼 | 16 kHz、16-bit、小端、单声道裸 PCM。用 `AudioRecord` 采集，进入连接前统一为该格式。 |
| 百炼 → 眼镜扬声器 | 24 kHz、16-bit、小端、单声道裸 PCM。眼镜播放器使用同样的采样率和声道。 |
| 眼镜相机 → 百炼 | 复用上传的 JPEG，按轮采样和限尺寸，再通过百炼图像事件发送。 |

[百炼 3.8 Manual 音频示例](https://help.aliyun.com/zh/model-studio/realtime#qwen38-realtime) · [Rokid 音频采集文档](https://custom.rokid.com/prod/rokid_web/ff28c865a9634876be98cbc293588460/pc/cn/index.html?documentId=2650c9d9ea964097bd65fd73d0c0ebe8)

## 历史记录与参数版本

每次主动开启直播创建一个业务场次 `session_id`。同一场可包含零轮或多轮问答，也可包含多段录像。WSS 重连时带原 `session_id`，后端校验后续用同一场次。主动结束直播时登记结束时间并收尾录像。眼镜意外离线后，后台按最近收到该场画面的时间和重连宽限期收尾，避免录像任务一直占用设备。创建与结束接口支持幂等重试。

| 历史或数据表 | 保存内容 |
| --- | --- |
| `sessions` 场次 | `session_id`、`device_id`、开始和结束时间、状态。历史页面按设备和日期查场次。 |
| `chat_turns` 聊天历史 | `session_id`、`turn_id`、提问语音转写、Qwen 回复文本、问答时间、首音延迟、已发送帧的 ID 和接收时间、实际使用的参数版本、完成或失败状态。每轮最多一条记录，转写未返回时显示「未转写」。首版保存文本和事件数据，原始提问录音与回复 PCM 的留存可作为独立开关。 |
| `recordings`、`recording_parts` 视频历史 | 每场一份录像记录和若干片段，保存各段覆盖时间、时长、对象存储路径和断流缺口。状态包括录像中、可回看、部分可回看、失败和已过期。首版回放沿用当前的纯视频流。 |
| `parameter_versions`、`parameter_activations` 参数与修改历史 | 版本含模型 ID、系统提示词、音色、对话触发方式、抽帧频率和帧龄限制。每次保存生成不可变版本；启用记录写设备、版本、操作者和时间。回滚时重新启用某个旧版本，照常记一次操作。 |

后端在 `turn.start` 解析并保存该轮的 `parameter_version_id` 和实际使用的版本字段。启用的新参数从下一轮起生效，已完成的记录可查回原参数。默认 `qwen3.8-omni-flash-realtime` 使用 Manual 模式，模型列表同时保留 Seed、Gemini Live 和 MOSS Live。模型凭据和设备令牌由服务配置管理。用户转写和模型回复以 `session_id`、`turn_id` 更新同一条聊天记录。生成失败或超时时保留状态和已有内容。转写等待设独立的短超时，供事件晚到时更新历史。 [实时后端与模型联调情况](../realtime_forglass/README.md)

录像任务从 SRS 内网 HTTP-FLV 拉流，按场切分并归档。确认片段可解码后发布回看索引。断流时封存已录片段，恢复后写下一段。录像由后台任务运行，网页关掉时仍按场次录制，归档延迟也不会卡住镜腿播音。当前画面缺少拍摄时间戳，聊天跳转录像按服务端时间匹配片段和近似播放位置。 [直播接收流程](../streaming/README.md#眼镜主动推流) · [录像归档实现](../realtime_forglass/app/recording.py)

| 计划接口 | 用途 |
| --- | --- |
| `POST /api/v1/rokid/sessions`、`POST /api/v1/rokid/sessions/{session_id}/end` | 眼镜开启和结束场次。 |
| `GET /api/v1/rokid/sessions`、`GET /api/v1/rokid/sessions/{session_id}/chat` | 按设备和日期分页列场次，查看单场聊天历史。 |
| `GET /api/v1/rokid/sessions/{session_id}/recording` | 查看录像状态和片段，经授权后取得短期回放地址。 |
| `GET/POST /api/v1/rokid/parameter-versions`、`GET/POST /api/v1/rokid/devices/{device_id}/parameter-activations` | 查询或新建参数版本，查询设备启用记录或启用指定版本。 |

历史查询使用网页操作者权限，参数变更使用管理员权限。后端以 UTC 保存时间，页面可按北京时间呈现。部署配置明确回放权限和视频保留期，到期后更新视频记录并清理对象文件。

## 异常、隔离和观测

- **设备隔离。** `0321` 和 `0935` 的缓存、WSS、百炼会话和播放数据各自绑定设备。第二条会话连接占用同设备时先结束旧连接及对应的百炼会话。对外代理保留现有的 JPEG 上传地址，并向实时服务转发新 WSS 路径；最新帧接口只在本机供实时服务读取。
- **断网和模型错误。** 直播上传与问答各自重连。实时连接断开时，眼镜停止录音、清空播放缓冲，后端关闭对应的百炼会话。重连后由用户发起新一轮。百炼建连、等首音和音频缓冲均设置可配置的超时或大小上限。超过上限时结束本轮并提示重试，避免积压导致延迟播出。停止直播时结束问答并关闭实时连接，眼镜 App 退出时释放相机、麦克风和播放器。
- **首音延迟。** 后端按 `device_id`、`session_id` 和 `turn_id` 记录是否拿到新帧、百炼建连耗时、提交到首个 PCM 块的耗时和错误码。眼镜用同一个本机时钟记录「提交 → 收到首块 → 播放起点」，现场同步录音复核实际可听到的首音。服务端日志记录事件和耗时，聊天文本走历史表，录像由后台归档。

## 真机验收顺序

| 步骤 | 验收方式 |
| --- | --- |
| 1. 后端接通 3.8 | 用短录音和一张已知画面提交一轮，收到 `response.audio.delta`，按 24 kHz PCM 播放正常。 |
| 2. 0321 验证眼镜录放 | 直播时采集麦克风并播测试 PCM，确认声音从镜腿出来，核对问答手势与直播手势。 |
| 3. 0321 验证完整链路 | 让网页持续播放直播，依次把不同器具放入眼镜视野，问「我手上拿的是什么？」。验证回复随画面变化、语音边收边播，记录首音延迟。 |
| 4. 双设备与恢复 | 0321、0935 同时直播并各自提问，确认画面和播音归属。模拟实时服务断开和百炼超时，验证直播持续，问答按预期结束并能在恢复后重试。 |
| 5. 历史与回放 | 同一场作两轮问答，中间切换音色或提示词。结束后能分别查聊天和录像，核对每轮实际参数并从聊天跳到对应录像片段。模拟断流后检查缺口，模拟问答错误后检查失败记录。 |

公开的 Glass3 原型提供了百炼 WebSocket 和 `AudioTrack` 回放的实现，其默认模型是 Qwen 3.5，播音经过 Android 手机蓝牙。本设计采用眼镜直连自家后端。当前结论来自现有项目和公开文档，眼镜固件的按键、相机与麦克风并行、镜腿音频路由及端到端延迟以真机结果为准。 [Glass3 × Qwen 公开原型](https://github.com/zfyaryan-wq/rokid-qwen-integration)
