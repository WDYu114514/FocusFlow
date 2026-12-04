# Security & Privacy

Version: v2.0.0-rc.2

## Design boundary

FocusFlow is a local-first, offline-first application. It has no account system, backend, analytics, telemetry or outbound user-data transmission.

The only optional network path is a user-configured QQ Music bridge on `localhost` / `127.0.0.1`. If no bridge is configured, the application makes no HTTP requests. The public GitHub Pages build does not automatically connect to a visitor's local bridge.

## Data locations

| Data | Storage | Notes |
| --- | --- | --- |
| Tasks, plans, settings, sessions, sleep logs, mood logs | `localStorage` key `focusflow:v2:state` | JSON serialized; stays in the current browser profile |
| Local snapshots (max 5) | `localStorage` key `focusflow:v2:backups` | Created manually or before import/restore; bridge token removed |
| QQ bridge token | `localStorage` in the settings object | Local-only credential; never written to JSON export or local snapshots |
| Imported audio files | IndexedDB database `focusflow-audio` | Never uploaded; not included in JSON export |
| Export files | User-selected download folder | May contain private records; user must protect them |
| QQ bridge logs | Process console only | Token is not logged; public project does not collect media metadata |

## Credential handling

- The QQ bridge requires a random Bearer token of at least 16 characters.
- The token is stored only in the current browser profile's `localStorage`.
- `exportData()` and `window.FocusFlow.exportJSON()` use a sanitized state copy; `settings.qqMusicBridgeToken` is set to an empty string.
- Local snapshots also exclude the token.
- Importing data preserves the current device's token instead of accepting a token from the file.
- Restoring a local snapshot preserves the current device token.
- The bridge uses constant-time byte comparison and never prints the token.

The UI status does not echo the token, and the token field is a password-style input.

## QQ bridge threat model

- **Wrong player:** the bridge selects only SMTC sessions whose `SourceAppUserModelId` matches `QQMusic`.
- **Remote exposure:** the listener binds only to loopback.
- **Cross-site use:** Origin is limited to `null` (`file://`) or `http://localhost` / `http://127.0.0.1`.
- **Unauthorized commands:** Bearer authentication is mandatory; failures return 401.
- **Arbitrary command execution:** only `play`, `pause`, `next`, `previous` are accepted; there is no shell execution endpoint.
- **Oversized or malformed input:** body is capped at 64 KiB; schema and request id are validated.
- **Retry storms / duplicate actions:** command rate is limited to 20 per 10 seconds and `requestId` is idempotent for 120 seconds.
- **Capability mismatch:** if QQ Music reports a control unavailable, the bridge returns 409 instead of pretending success.
- **Secrets in source:** the repository contains no real bridge token; users supply their own ephemeral token.

These are local defense-in-depth controls, not a claim that any local process on a compromised Windows account is untrusted.

## Application threat model

- **XSS from user input** — all task titles, notes, emotion text and imported values are escaped before DOM insertion. Automated test T17 confirms script payloads do not execute.
- **Malicious JSON import** — imported data is validated and normalized; JSON is treated as data, never as executable instructions. Files over 15 MB are rejected.
- **Third-party resources** — none. Fonts are system fonts, icons are inline SVG, and cue sounds are synthesized with Web Audio. No CDN, remote fonts, remote images or third-party audio.
- **Storage failure/corruption** — the app isolates corrupt data, migrates legacy keys, and falls back to an explicit temporary session when `localStorage` is unavailable.
- **Local device exposure** — data is protected by the browser profile and OS account. Anyone with access to the unlocked profile can read it. Use OS account protection and encrypted backups.

## What FocusFlow does not do

- It does not upload sleep, mood, task, audio or bridge-token data.
- It does not provide medical, psychological or diagnostic scoring.
- It does not bypass DRM, login, membership or copyright protection.
- It does not read or extract protected audio from QQ Music or another player.
- It does not guarantee system-level always-on-top behavior for the mini timer.
- It does not claim true cross-device sync; only JSON merge/import is implemented.

## Public repository hygiene

- `.gitignore` excludes local working data, exports, browser profiles, logs, databases and secrets.
- Public screenshots use fictional task, sleep, mood and music data only.
- The screenshot with a real QQ track title is intentionally excluded from public assets.
- Absolute local paths are removed from public documentation and reports.
- No real Dot session, bridge log, API key, cookie, private key or OAuth token is published.

History note: an RC.1 test-report commit contained one absolute Windows desktop shortcut path. It is not a credential, but it is still a local-path disclosure. The current tree and later releases remove it; the published history is not force-rewritten under this project's Git rules.

## Reporting

This is a personal open-source project. If you find a security issue, open a private security advisory on GitHub or contact the repository owner. Do not include real personal data, credentials or private logs in a public issue.

## Backup hygiene

- Export a JSON backup regularly; exported files may contain private records.
- Store backups in an encrypted location if they contain sleep or mood history.
- Clearing browser site data removes the application state. Keep an external backup before clearing.
