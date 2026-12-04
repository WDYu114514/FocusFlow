# QQ Music Integration Boundary

Current level: **Q1 — application launch confirmed.**

## What was verified

- QQ Music 21.81 is installed on the test device.
- The application can be launched manually (Q1).

## What FocusFlow provides

- A localhost-only bridge configuration UI (`http://localhost:*` or `http://127.0.0.1:*`).
- `GET /status` probe expecting a JSON response with `app: "FocusFlowBridge"` or `ok`.
- `POST /command` with `{ app, command, deviceId, at }`.
- Graceful degradation: if no bridge is configured or reachable, the timer and FocusFlow audio continue normally.

## Not verified

- Q2: reading real playback status.
- Q3: play / pause / previous / next.
- Q4: automatic Pomodoro linkage.

No bridge implementation is bundled. FocusFlow does not bypass login, membership, DRM or copyright protection, and does not use private or undocumented APIs.
