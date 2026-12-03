# 咖啡实操评测与录像归档设计

评测以一场实操为单位。一位考生可以参加多场评测，每场保留当时的考评员、Rokid 设备、评分标准版本、各评分点结果和录像。目前考生和考评员共用同一份四人名单。同一人在不同场次可担任不同角色。评测记录是查询入口，录像状态可以在评分提交后继续更新。

## 计划目录

```text
CoffeeRealimeLesson/
├── frontend/                       # 评分台、评测记录、浏览器播放
├── streaming/                      # 已有 Rokid 接收、转码及 SRS 转播
├── backend/                        # 后续实现
│   ├── api/
│   │   ├── participants/           # 考生与考评员名单、查询权限
│   │   ├── evaluations/            # 开始评测、暂存、提交、查历史
│   │   └── recordings/             # 录像状态及回看授权
│   ├── domain/
│   │   ├── evaluations/            # 状态迁移、成绩与评分规则
│   │   └── rubrics/                # 冻结后的评分标准版本
│   ├── workers/
│   │   └── recording/              # 按场拉流、断流重连、校验及归档
│   └── db/
│       └── migrations/             # PostgreSQL 表结构与索引
├── dataset/                        # 后续实现，仅放结构定义和可复用工具
│   ├── schemas/                    # manifest、评分标签和数据版本的契约
│   └── tools/                      # 导出、校验、划分与复现
└── docs/
    └── evaluation-architecture.md
```

录像、含个人信息的导出与数据集版本产物放在私有对象存储。仓库内的示例使用虚构 ID 和人工生成的样例。

## 数据关系

| 数据 | 主键与关键字段 | 用途 |
| --- | --- | --- |
| `participants` | `participant_id`、显示名、启用状态、可担任的角色、认证账户关联 | 两个下拉共用人员身份，按角色提供候选名单 |
| `devices` | `device_id`、`stream_name`、启用状态 | 将 0321 和 0935 映射到各自的 SRS 流 |
| `rubric_versions` | `rubric_version_id`、项目、评分点和错误项定义 | 保留提交时看到的 13 项评分标准 |
| `evaluations` | `evaluation_id`、`student_id`、`assessor_id`、`device_id`、`rubric_version_id`、`status`、`started_at`、`operation_ended_at`、`submitted_at`、通过项数、总项数 | 两个人员字段分别引用 `participants.participant_id`。每次实操有独立记录，保留起评时的姓名快照 |
| `evaluation_steps` | `evaluation_id` + `step_id`，通过/不通过、错误项 ID 列表 | 明细及趋势统计。错误项按评分版本与评分点解释 |
| `recordings` | `recording_id`、`evaluation_id`（唯一）、状态、首末有效媒体时间、缺口区间、失败原因 | 关联一场评测的录像及完整性 |
| `recording_parts` | `recording_id` + `part_index`、对象键、起止时间、媒体时长、SHA-256 | 保存一次或多次拉流产生的文件，支持按顺序回看 |

数据库用 UTC 存时间，界面按北京时间展示。历史列表以提交时间倒序分页，按考生 ID 和考评员 ID 过滤。查询最近实操时用 `(student_id, submitted_at, evaluation_id)` 索引。回放的媒体时间以文件起点为零，若以后标记评分证据，用 `recording_id`、片段序号和片段内毫秒偏移定位。

## 从开始评测到回看

1. 考评员选择考生与设备，点击「开始评测」。服务器根据登录身份确认考评员本人或允许的代评权限。一个事务创建 `in_progress` 评测与 `pending` 录像任务，并占用该设备。对同一请求的重试按幂等键返回同一场。每台眼镜同一时段只归一场实操，避免把别人的画面录进来。
2. 录像任务按绑定的设备从内网 SRS 拉 HTTP-FLV，例如 `/live/rokid-0321.flv`，从可解码关键帧开始写入临时片段。连接中断时保存已录部分，记录缺口并用下一片段继续。录像由服务器维护，收起播放器、切换页面或关闭浏览器时仍按该场状态执行。
3. 初版以「提交评分」作为录像的截止指令。若现场在操作结束后还有较长复核时间，可在后续联调加独立的「结束实操」，保存 `operation_ended_at`，让录像先结束、评分继续；两种流程均以服务器记录的事件为准。取消评测时释放设备占用，取消归档并回收临时片段。进程退出或连接长时间中断时由记录任务恢复并写入最终状态。
4. 提交时验证 13 项齐全，每个不通过项至少选一项有效错误类型。在同一事务固定明细、成绩与提交时间，评分状态更新为 `submitted`。录像可依次进入 `recording`、`finalizing`、`ready`，有可播片段但存在缺口时为 `partial`，无可用帧时为 `failed`。任务重复执行时复用 `recording_id` 和对象键。录完校验文件可解码后再发布回看状态。
5. 评测记录表显示考生、考评员、设备、通过项数、日期和录像状态。详情按原评分版本展示。只有有权查看该场的用户可请求回看，API 对可用片段签发短期播放地址。按录制顺序播放，明确标出断流区间。

计划接口包括 `GET /api/participants`、`POST /api/evaluations`、`PATCH /api/evaluations/{id}/steps`、`POST /api/evaluations/{id}/submit`、`POST /api/evaluations/{id}/cancel`、`GET /api/evaluations`、`GET /api/evaluations/{id}` 和 `GET /api/evaluations/{id}/recording`。列表、详情和录像经过同一场次的权限检查。上线前需要确定录像保留期、删除流程与可见范围。

## 数据集导出

- 业务表保留过程数据。研究数据集由审核过的已提交评测生成独立版本，导出时固定评分版本、筛选条件、数据格式版本和媒体校验值。
- 每个版本包含 `manifest.jsonl`、`labels.jsonl`、`splits.json` 和 `dataset.json`。清单保存样本 ID、去标识化的考生键、录像对象键、分段和缺口；标签按评分点存通过/不通过、错误项和可选的证据偏移。数据集使用拥有独立访问权限的存储路径。
- 以考生为单位划分训练、验证与测试集。同一个考生的多次实操、整场与裁剪片段进入同一集合。明确记录部分录制与缺失样本，默认仅导出有可用完整录像且已授权的真实评测。

当前前端提供模拟评测结果。新评分保存在当前浏览器，录像列按本机原型的状态展示。后续接入 API 时，由服务端统一生成场次 ID 与时间戳并持久化。
