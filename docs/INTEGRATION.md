# 外部集成说明

版本：v2.0.0-rc.2
状态等级采用任务书定义：Dot D0—D5、QQ 音乐 Q0—Q4。

本文件只记录可复现的真实能力；模拟、UI 占位或规划不会被写成已完成。

## 1. Dot 同步

### 当前等级：D1

**已实现并验证：**

- 完整 JSON 导出：`FocusFlow-backup-YYYY-MM-DD.json`，包含 `app`、`exportedAt`、`schemaVersion` 与 `data`。
- JSON 导入：校验 `app` / `data`，合并任务与专注记录，按 ID 去重；导入前自动创建本地快照。
- 任务、专注会话、睡眠记录、情绪记录、设置、目标作息与模板均在导出范围内。
- 导入文件中的文本只作为数据渲染，不执行任何指令；非法 JSON / Schema 会被拒绝。
- 可选设备标识，支持不同设备记录合并到同一浏览器。

**已实际检查的通道：**

- 当前工作区没有可验证的 Dot Skill 调用入口。
- 没有可从 FocusFlow 调用的 AgentBridge、任务派发通道或自动回执接口。
- 没有授权的 Dot/Device A 同步目录，可用于真实端到端测试。
- 用户级安全指令禁止自动派发其他 Agent，因此本轮不模拟 Dot 双向同步。

**未实现：**

- D2：Dot Skill 实际读取与生成计划。
- D3：自动单向同步。
- D4：自动双向同步。
- D5：状态查询与回执闭环。

**原因：** 缺少可验证的 Dot 本地通道、权限与真实会话。应用与文档均保持 D1，不冒充 D4。

### 手动同步流程

1. 在 FocusFlow「设置 → 数据」点击「导出数据」，得到 JSON。
2. 将 JSON 提供给 Dot 会话或你信任的本地 Agent。
3. Dot 生成或修改计划后，输出同 Schema 的 JSON。
4. 在 FocusFlow 中「导入数据」，确认合并策略。
5. 导入前自动备份当前状态；重复记录按 `completionId` / `id` 去重。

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

### 当前等级：Q4（本机真实验证）

RC.2 新增 `integration/qqmusic/FocusFlowQQBridge.ps1`，通过 Windows `GlobalSystemMediaTransportControlsSessionManager` 读取和控制 QQ 音乐的媒体会话。桥接只在本机回环地址监听，不控制错误播放器，不读取或导出受保护音频。

### 已验证能力

- 识别 `QQMusic.exe` 的系统媒体会话。
- 获取真实播放状态、媒体控件能力、曲目/艺术家/专辑元数据。
- 播放、暂停、上一首、下一首。
- 开始专注时播放 QQ 音乐。
- 手动暂停计时时保持音乐播放。
- 继续计时时不重复发送播放命令。
- 专注完成时暂停。
- 科研截止时暂停。
- 夜间停止策略通过现有设置控制，可主动发送暂停。

### 真实联动结果

测试时间：2026-12-04（本机）
测试对象：最新 RC.2 + `QQMusic.exe` + 默认回环端口 `17823`

| 步骤 | 结果 |
| --- | --- |
| 开始专注 | PASS，状态 `Playing` |
| 手动暂停计时 | PASS，音乐保持 `Playing` |
| 继续计时 | PASS，保持播放，未重复 `play` |
| 专注完成 | PASS，状态 `Paused` |
| 科研截止 | PASS，状态 `Paused` |
| 控制台 / 页面错误 | 0 |

安全测试：

| 场景 | 结果 |
| --- | --- |
| 错误 Token | 401 `UNAUTHORIZED` |
| 非白名单 Origin | 403 `ORIGIN_REJECTED` |
| 非法命令 | 400 `COMMAND_NOT_ALLOWED` |

### 启动方式

1. 打开 QQ 音乐并开始播放任意内容，使 Windows 出现对应媒体会话。
2. 在 PowerShell 中设置至少 16 位随机令牌：

```powershell
$env:FOCUSFLOW_BRIDGE_TOKEN = "<至少 16 位的随机字符串>"
& .\integration\qqmusic\start-bridge.cmd
```

3. 在 FocusFlow「设置 → 音乐与系统 → QQ音乐本地桥接」填写：
   - 地址：`http://127.0.0.1:17823`
   - 令牌：与 `FOCUSFLOW_BRIDGE_TOKEN` 完全一致
4. 点击「检测连接」，再开启自动播放/暂停开关。

桥接必须使用 STA 模式运行；`start-bridge.cmd` 已包含 `powershell.exe -NoProfile -STA`。使用其他终端启动时需自行保证 STA。

### API

| 方法 | 路径 | 用途 |
| --- | --- | --- |
| `GET` | `/status` | 返回 QQ 音乐是否找到、真实播放状态、媒体控件能力与媒体元数据 |
| `POST` | `/command` | 接收 `play`、`pause`、`next`、`previous` |

`POST /command` 请求示例，`requestId` 必须为 4—100 字符：

```json
{
  "app": "FocusFlow",
  "command": "pause",
  "deviceId": "device_xxx",
  "requestId": "qqcmd_xxx",
  "at": 1764838800000
}
```

### 安全设计

- 默认绑定 `127.0.0.1`，拒绝非回环地址。
- Bearer Token 至少 16 字符；使用逐字节常量时间比较。
- Origin 仅允许 `null`（`file://`）或 `http://localhost` / `http://127.0.0.1`。
- 命令白名单仅 `play/pause/next/previous`，不执行任意命令。
- 请求体最大 64 KiB；命令限流 20 次 / 10 秒。
- `requestId` 幂等窗口默认 120 秒。
- 不记录令牌；不写真实曲名或用户媒体数据到日志。
- 媒体控制能力不可用时返回 409，不强行绕过客户端限制。

### 能力边界

- 仅支持 Windows + 已安装并正在运行 QQ 音乐的环境。
- 浏览器不能直接访问系统媒体会话，必须依靠本地桥接。
- QQ 必须暴露可控制的 Windows 媒体会话；部分会员、版权或客户端状态可能使某个命令不可用。
- 不绕过登录、会员限制、DRM、版权保护，不提取音频。
- GitHub Pages 在线版默认不连接访客本机桥接；Q4 是本机 `file://` 场景的增强能力。
- 未配置桥接时，应用核心计时和自有音频播放器不受影响。

## 3. 跨设备同步

### 当前状态：BLOCKED

**已实现：**

- 每个安装实例生成独立 `deviceId`。
- JSON 导出包含设备标识与时间戳。
- 导入按 ID 合并、按 `completionId` 去重，支持多设备记录汇总。
- 数据经过 Schema 归一化；导入前自动备份。
- 设置、模板、目标作息合并；桥接令牌保留本机值。

**未实现 / 未能验证：**

- 真实传输通道（局域网、同步目录、云盘或桥接服务）。
- 自动增量同步、版本向量、冲突提示、失败重试、设备回执。
- Device A / Device B 真实端到端验证。

**原因：** 当前环境只有一台设备，且没有授权的跨设备传输服务。应用明确标注 JSON 合并，不把文件导入冒充真实双设备同步。

## 4. 数据安全边界

- 不公开用户任务、睡眠、情绪、音乐、设备配置、Dot 会话或桥接日志。
- 公开仓库仅包含应用代码、设计文档、虚构示例截图与脱敏测试摘要。
- `.gitignore` 排除 `work/`、`outputs/`、浏览器 profile、导出文件、日志与本地数据库。
- QQ 令牌只保存在本机浏览器 `localStorage`；不写入 JSON 导出、本地快照或被导入文件覆盖。
- 任何本地增强能力不得影响核心计时；桥接停止或网络中断时自动降级。

## 5. 后续路线

| 方向 | 需要的前置条件 |
| --- | --- |
| Dot D2—D5 | 可验证且获授权的 Dot Skill / AgentBridge / 文件通道 |
| 双设备真实同步 | 第二台设备、授权传输目录或局域网通道、端到端冲突与重试验证 |
| QQ 音乐跨机器验证 | 第二台 Windows 设备 + QQ 音乐 + SMTC 可用媒体会话 |
| 人类听感与独立审查 | 真实人类审听者 / 被授权且独立的审查 Agent |
