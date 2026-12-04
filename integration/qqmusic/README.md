# QQ Music Integration

Current level: **Q4 — real local media control and timer linkage verified on Windows.**

## Verified on the test machine

- QQ Music is discoverable as a Windows System Media Transport Controls (SMTC) session.
- Real playback state is readable.
- Play, pause, previous and next are available when the client exposes them.
- Starting focus sends `play`.
- Manually pausing the timer keeps music playing.
- Resuming does not duplicate `play`.
- Focus completion and research cutoff send `pause`.
- Wrong token -> 401, bad Origin -> 403, disallowed command -> 400.
- No console or page errors during real linkage testing.

Track titles and user media metadata are intentionally omitted from public documentation and screenshots.

## Start

1. Open QQ Music and start a track so Windows exposes its media session.
2. Set a random token of at least 16 characters, then launch the bridge:

```powershell
$env:FOCUSFLOW_BRIDGE_TOKEN = "<random token of at least 16 characters>"
& .\start-bridge.cmd
```

3. In FocusFlow Settings → Music & System → QQ Music local bridge, enter:
   - Address: `http://127.0.0.1:17823`
   - Token: the same value as `FOCUSFLOW_BRIDGE_TOKEN`
4. Test the connection and enable automatic play/pause if desired.

The bridge must run in Windows PowerShell STA mode. `start-bridge.cmd` already invokes `powershell.exe -NoProfile -STA`.

## Endpoints

### `GET /status`

Returns:

- `qqMusicFound`
- real playback status
- available controls (`canPlay`, `canPause`, `canNext`, `canPrevious`)
- media metadata for the local client

The FocusFlow UI does not need to expose track titles.

### `POST /command`

Request:

```json
{
  "app": "FocusFlow",
  "command": "pause",
  "deviceId": "device_xxx",
  "requestId": "qqcmd_xxx",
  "at": 1764838800000
}
```

Allowed commands: `play`, `pause`, `next`, `previous`.

## Security boundary

- Loopback bind only (`127.0.0.1`).
- Bearer Token >= 16 characters, constant-time byte comparison.
- Origin allowlist: `null` (`file://`) or `localhost` / `127.0.0.1` HTTP origins.
- Command allowlist and schema validation.
- Request body <= 64 KiB.
- 20 commands per 10-second window.
- `requestId` idempotency for 120 seconds.
- No token logging, no arbitrary command execution.
- If a media control is unavailable, return 409 instead of pretending success.

## Capability limits

- Windows + QQ Music + a controllable system media session are required.
- Browser pages cannot access SMTC directly; the local bridge is required.
- The bridge does not bypass login, membership, DRM or copyright restrictions.
- It does not extract or redistribute audio.
- Q4 is verified on the tested local machine, not automatically on GitHub Pages or another device.
- Without the bridge, the timer, task system, synthesized cues and FocusFlow local music continue to work normally.
