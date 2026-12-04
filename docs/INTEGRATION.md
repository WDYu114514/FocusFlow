# 外部集成说明

本文件如实记录 FocusFlow 与 Dot、QQ 音乐、跨设备同步的能力边界。状态等级采用任务书定义：Dot D0—D5、QQ 音乐 Q0—Q4。

## 1. Dot 同步

### 当前等级：D1

**已实现并验证：**

- 完整 JSON 导出：`FocusFlow-backup-YYYY-MM-DD.json`，包含 `app`、`exportedAt`、`schemaVersion` 与 `data`。
- JSON 导入：校验 `app` / `data` 字段，合并任务与专注记录，按 ID 去重；导入前自动创建本地快照。
- 任务、专注会话、睡眠记录、情绪记录、设置、目标作息与模板均在导出范围内。
- 导入文件中的文本只作为数据渲染，不执行任何指令；非法 JSON / Schema 会被拒绝。

**未实现：**

- D2：Dot Skill 实际读取与生成计划。
- D3：自动单向同步。
- D4：自动双向同步。
- D5：状态查询与回执闭环。

**原因：** 当前环境未发现可验证的 Dot 本地通道、AgentBridge 或可写入的消息接口。应用界面与 README 均标注「本地协议 / D1」，没有冒充 D4。

### 手动同步流程

1. 在 FocusFlow「设置 → 数据」点击「导出数据」，得到 JSON。
2. 将 JSON 提供给 Dot 会话或你信任的本地 Agent。
3. Dot 生成或修改计划后，输出同 Schema 的 JSON。
4. 在 FocusFlow 中「导入数据」，确认合并策略。
5. 导入前会自动备份当前状态；重复记录按 `completionId` / `id` 去重。

### 协议要点

```json
{
  "app": "FocusFlow",
  "exportedAt": "2026-12-04T09:00:00.000Z",
  "schemaVersion": 2,
  "data": {
    "deviceId": "device_xxx",
    "updatedAt": 1764838800000,
    "settings": {},
    "targets": {},
    "plans": {},
    "sessions": [],
    "sleepLogs": [],
    "moodLogs": [],
    "trash": []
  }
}
```

完整 Schema 见 `integration/schemas/focusflow.schema.json`。

## 2. QQ 音乐

### 当前等级：Q1

**已确认：**

- 本机已安装 QQ 音乐 21.81。
- 可以手动启动 QQ 音乐客户端（Q1）。

**已实现但仅为界面能力：**

- FocusFlow「设置 → 音乐与系统 → QQ音乐本地桥接」提供地址输入、检测与开关。
- 只接受 `http://localhost:*` 或 `http://127.0.0.1:*`，避免把凭据或数据发往远程主机。
- 检测 `GET /status`，期望返回 `{ "app": "FocusFlowBridge", "playing": false }`。
- 控制 `POST /command`，发送 `{ app, command, deviceId, at }`。

**未实现 / 未验证：**

- Q2：读取真实播放状态。
- Q3：播放、暂停、上一首、下一首等基本媒体控制。
- Q4：与番茄钟自动联动（专注开始恢复、结束暂停、夜间停止）。

**原因：** 浏览器无法直接访问 Windows 系统媒体会话；当前没有可用的本地桥接服务。应用不会绕过登录、会员、DRM 或版权保护，也不依赖私有接口。QQ 音乐未启动或桥接不可用时，核心计时与自有音频播放器正常工作。

## 3. 跨设备同步

### 当前状态：BLOCKED（真实双设备）

**已实现：**

- 每个安装实例生成独立 `deviceId`。
- JSON 导出包含设备标识与时间戳。
- 导入采用按 ID 合并、`completionId` 去重，支持多设备记录汇总到同一浏览器。
- 设置、模板、目标作息以导入文件为准（覆盖本地同名字段）。

**未实现：**

- 真实传输通道（局域网、同步目录、云盘或桥接服务）。
- 自动增量同步、冲突提示、失败重试、设备间回执。
- Device A / Device B 真实端到端验证。

**原因：** 当前环境只有一台设备，且没有授权的跨设备传输服务。界面标注「单设备」，不把 JSON 合并导入冒充双设备同步。

## 4. 数据安全边界

- 不公开用户任务、睡眠、情绪、音乐与设备配置。
- 公开仓库仅包含应用代码、设计文档、虚构示例截图与脱敏测试报告。
- `.gitignore` 排除 `work/`、`outputs/`、浏览器 profile、导出文件、日志与本地数据库。
- 任何本地增强能力不得影响核心计时；桥接停止或网络中断时自动降级。

## 5. 后续路线

| 方向 | 需要的前置条件 |
| --- | --- |
| Dot D2—D5 | 可验证的 Dot 本地 Skill / AgentBridge 通道 |
| QQ 音乐 Q2—Q4 | 本地桥接服务（只读媒体会话 + 控制 API） |
| 双设备同步 | 第二台设备与授权传输目录 / 局域网通道 |
| GitHub Pages 在线体验 | 静态托管即可，核心计时无需后端 |
