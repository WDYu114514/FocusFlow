# FocusFlow · Focus & Rhythm

> A local-first personal focus, research and daily-rhythm system.

**Version: v2.0.0-rc.1 (pre-release)** · Single-file HTML · Fully offline · Data stays in your browser

FocusFlow is a low-distraction workspace for graduate students, researchers and heavy AI users. It combines a Pomodoro timer, daily planning, deep-work tracking, sleep/rhythm recovery and mood check-ins in one place. Open `FocusFlow.html` by double-clicking it — no install, no backend, no network required.

![FocusFlow Today](docs/screenshots/01-today-light.png)

## What it does

- **Timer** — Standard 25/5, Deep Research 50/10, Deep Reading 45/10, Light Recovery 15/5, Emotional Check-in 15/5, Long Break 15 and Custom. Timestamp-based countdown survives background tabs, refresh and window minimization. Start / pause / resume / reset / skip / manual finish, automatic next phase, long break after four focus cycles.
- **Daily plan** — Create, edit, delete and restore tasks with categories, priority, start/end time and planned pomodoros. Conflict warnings, current-task highlight, recurring tasks, template reuse, original/current/actual timeline views, shift-and-undo for future tasks.
- **Sleep & rhythm** — Editable transition template, current and final target schedule (default 23:00–07:00), configurable research cutoff (default 22:30), countdown, bedtime reminder, sleep logs with cross-midnight calculation, awake time and naps, editable history and trends. No scoring, no punishment.
- **Mood** — Anxiety and energy 0–10, emotion labels, rumination, next action and "park it" notes, plus a 15-minute check-in timer. Local only; no diagnosis.
- **Stats** — Today's focus time, completed pomodoros, completed tasks, category distribution, 7/30-day focus trends, sleep and mood trends, recent sessions. Honest empty states.
- **Sound** — 12 event sounds synthesized offline with Web Audio, white/brown noise, custom audio import into IndexedDB, playlist modes, segments, fades, timed playback, night volume.
- **Data** — `localStorage` persistence, JSON export/import with merge and dedupe, CSV export, five local snapshots, schema migration, corrupt-data isolation and storage-unavailable fallback.
- **Themes** — Follow system, light, dark, warm eye-care and low-stimulus night themes; reduced-motion support; responsive from 390 px phones to 2560 px desktops.

## Feature status

| Area | Status | Notes |
| --- | --- | --- |
| Core timer / tasks / rhythm / mood / stats | ✅ Implemented & verified | 18 automated regression groups pass; real 25-minute test passed |
| Themes & responsive layout | ✅ Implemented & verified | Four visual themes plus system-follow, six viewports |
| Local audio import & event binding | ✅ Implemented & verified | IndexedDB persistence and playback entry verified; no subjective listening review |
| JSON import / export / backup | ✅ Implemented & verified | Merge/dedupe, invalid JSON/schema rejection |
| Mini timer | ✅ Implemented (limited) | Normal browser popup; not guaranteed always-on-top |
| QQ Music | ⚠️ Q1 | QQ Music 21.81 confirmed launchable; Q2–Q4 unverified; bridge config UI only |
| Dot sync | ⚠️ D1 | Manual JSON import/export only; no verified automatic channel |
| Cross-device sync | ⛔ BLOCKED | Device-tagged JSON merge available; no real transport between devices |

See [TEST_REPORT.md](TEST_REPORT.md) and [docs/INTEGRATION.md](docs/INTEGRATION.md) for evidence and boundaries.

## Quick start

1. Double-click `FocusFlow.html` (or the `FocusFlow` shortcut on the Windows desktop).
2. Pick a focus mode in the center, choose a task above the timer, or start directly.
3. Everything auto-saves to the current browser profile.

> Opening the file via `file://` supports all core features. Browser notifications require permission; in-page reminders always work.

## Privacy

- No account, no cloud, no analytics, no external requests.
- Tasks, sleep logs, mood entries and audio stay on this device.
- Exported JSON may contain private records — store it carefully.
- Clearing site data removes app data; export a JSON backup regularly.

## Development

```powershell
node qa/automated-tests/static-check.mjs
npm install
npx playwright install chromium
npx playwright test
```

## License

Original code is released under the [MIT License](LICENSE). FocusFlow bundles no third-party audio, fonts or icons; all icons are inline SVG and all cue sounds are synthesized at runtime with the Web Audio API.

---

FocusFlow helps you see what actually happened — it does not grade you.
