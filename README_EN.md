# FocusFlow · Focus & Rhythm

> A local-first personal focus, research and daily-rhythm system.

**Version: v2.0.0-rc.2 (pre-release)** · Single-file HTML · Fully offline · Data stays in your browser

FocusFlow is a low-distraction workspace for graduate students, researchers and heavy AI users. It combines a Pomodoro timer, daily planning, deep-work tracking, sleep/rhythm recovery and mood check-ins in one place. Open `FocusFlow.html` by double-clicking it — no install, no backend, no network required.

![FocusFlow RC.2 Today](docs/screenshots-rc2/rc2-01-default-light.png)

## RC.2 highlights

- Action-first hierarchy: the current task, circular countdown and single primary action are the visual center; both side rails are deliberately quieter.
- A 190×52 px capsule primary button replaces the unlabeled round control and exposes Start / Pause / Resume / Start break directly.
- The three equal-weight right-rail cards are merged into a compact Today status area.
- The sound center exposes chimes, ambience, music and volume first; event bindings, segments, loops and fades remain under Advanced.
- Six synthesized zen cues: wood, zen bell, singing bowl, water drop, wind chime and airy chord.
- Optional Windows-local QQ Music bridge reaches **Q4**: real system media session discovery, play/pause/previous/next, focus-start and focus-end linkage, and research-cutoff pause.
- Bridge tokens are excluded from JSON exports and local snapshots, and imports/restores cannot overwrite the local token.
- Fixes for 1366×768 primary-action visibility, 768/390/370 px touch sizing, and the missing narrow-screen system-theme icon.

See [docs/screenshots-rc2/comparisons](docs/screenshots-rc2/comparisons) for same-data, same-viewport RC.1↔RC.2 comparisons.

## What it does

- **Timer** — Standard 25/5, Deep Research 50/10, Deep Reading 45/10, Light Recovery 15/5, Emotional Check-in 15/5, Long Break 15 and Custom. Timestamp-based countdown survives background tabs, refresh and window minimization. Start / pause / resume / reset / skip / manual finish, automatic next phase, and a long break after 2–8 configured focus cycles.
- **Daily plan** — Create, edit, delete and restore tasks with categories, priority, start/end time and planned pomodoros. Conflict warnings, current-task highlight, recurring tasks, template reuse, original/current/actual timeline views, shift-and-undo for future tasks.
- **Sleep & rhythm** — Editable transition template, current and final target schedule (default 23:00–07:00), configurable research cutoff (default 22:30), countdown, bedtime reminder, sleep logs with cross-midnight calculation, awake time and naps, editable history and trends. No scoring, no punishment.
- **Mood** — Anxiety and energy 0–10, emotion labels, rumination, next action and "park it" notes, plus a 15-minute check-in timer. Local only; no diagnosis.
- **Stats** — Today's focus time, completed pomodoros, completed tasks, category distribution, 7/30-day focus trends, sleep and mood trends, recent sessions. Honest empty states.
- **Sound** — 12 event bindings with six offline Web Audio zen cues, white/brown noise, custom audio import into IndexedDB, playlist modes, segments, fades, timed playback and night volume.
- **QQ Music** — Optional localhost bridge on Windows using SMTC. Supports real media status and play/pause/previous/next, with focus start/end and cutoff automation. It never bypasses login, membership, DRM or copyright protection.
- **Data** — `localStorage` persistence, JSON export/import with merge and dedupe, CSV export, five local snapshots, schema migration, corrupt-data isolation and storage-unavailable fallback.
- **Themes** — Follow system, light, dark, warm eye-care and low-stimulus night themes; reduced-motion support; responsive from 370 px phones to 2560 px desktops.

## Feature status

| Area | Status | Notes |
| --- | --- | --- |
| Core timer / tasks / rhythm / mood / stats | Implemented & verified | 18 regression groups, 42 static checks and 9 RC.2 checks pass; the real 25-minute timer evidence is retained from RC.1 because the RC.2 changes did not touch the timing baseline |
| Themes & responsive layout | Implemented & verified | Four visual themes plus system-follow; eight viewports checked |
| Local audio import & event binding | Implemented & verified | IndexedDB persistence and playback entry verified; no subjective human listening review |
| JSON import / export / backup | Implemented & verified | Merge/dedupe, invalid JSON/schema rejection and token exclusion verified |
| Mini timer | Implemented (limited) | Normal browser popup; not guaranteed always-on-top |
| QQ Music | **Q4 (real local verification)** | Windows SMTC bridge; 5/5 real linkage checks and 401/403/400 security checks passed |
| Dot sync | D1 | Manual JSON import/export only; no verified automatic channel |
| Cross-device sync | BLOCKED | Device-tagged JSON merge available; no real transport between devices |

See [TEST_REPORT.md](TEST_REPORT.md) and [docs/INTEGRATION.md](docs/INTEGRATION.md) for evidence and boundaries.

## Quick start

1. Double-click `FocusFlow.html` (or the `FocusFlow` shortcut on the Windows desktop).
2. Pick a focus mode in the center, choose a task above the timer, or start directly.
3. Everything auto-saves to the current browser profile.

> Opening the file via `file://` supports all core features. Browser notifications require permission; in-page reminders always work.

## Optional QQ Music bridge

1. Open QQ Music and start a track so Windows exposes its media session.
2. In PowerShell, set a random token of at least 16 characters and start the bridge:

```powershell
$env:FOCUSFLOW_BRIDGE_TOKEN = "<random token of at least 16 characters>"
& .\integration\qqmusic\start-bridge.cmd
```

3. In FocusFlow, open Settings → Music & System → QQ Music local bridge and enter:
   - Address: `http://127.0.0.1:17823`
   - Token: the same value as `FOCUSFLOW_BRIDGE_TOKEN`
4. Test the connection, then enable automatic play/pause if desired.

The bridge is loopback-only, requires a Bearer token, checks Origin, allows only four media commands, limits request size and rate, and handles idempotency. GitHub Pages does not connect to a visitor's local bridge by default.

## OpenDesign MCP

The environment exposes only `search_components`; no OpenDesign design-system generation, canvas editing, preview or export tools are available.

RC.2 searches:

- `focus timer circular countdown primary action hierarchy` (21st.dev): no matches.
- `circular timer countdown focus`: two shadcn registry references (`@registrydirectory/uday-a/pomodoro-focus-timer`, `@pulld/progress-ring`).
- `primary button pill minimal` (shadcn): no matches.

Only the structural idea of a circular timer and a focused workspace informed the design. No third-party component was installed or redistributed. The shipped visual system is native HTML/CSS/SVG/JavaScript implementation.

## Privacy

- No account, no cloud, no analytics, no user-data upload.
- Tasks, sleep logs, mood entries, audio and bridge tokens stay on this device.
- Exported JSON may contain private records — store it carefully.
- Clearing site data removes app data; export a JSON backup regularly.
- Public screenshots use fictional tasks, sleep, mood and music state only.

## Development

```powershell
node qa/automated-tests/static-check.mjs
npm install
npx playwright install chromium
npx playwright test
```

## Known limitations

- Dot automation remains D1 pending a verifiable local Skill/AgentBridge channel.
- Real two-device sync remains BLOCKED.
- Human subjective listening review and independent quality review are not done.
- The mini timer cannot guarantee system-level always-on-top behavior.

The independent-review handoff is available at [docs/INDEPENDENT_REVIEW_HANDOFF.md](docs/INDEPENDENT_REVIEW_HANDOFF.md); it is not evidence of a completed review.

## License

Original code is released under the [MIT License](LICENSE). FocusFlow bundles no third-party audio, fonts or icons; all icons are inline SVG and all cue sounds are synthesized at runtime with the Web Audio API.

---

FocusFlow helps you see what actually happened — it does not grade you.
