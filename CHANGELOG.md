# Changelog

All notable changes to FocusFlow are documented here. The project follows [Semantic Versioning](https://semver.org/).

## [2.0.0-rc.1] — 2026-12-04

### Added

- Single-file offline application `FocusFlow.html` with three-column desktop workspace and responsive mobile layout.
- Timestamp-based Pomodoro engine with Standard, Deep Research, Deep Reading, Light Recovery, Emotional Check-in, Long Break and Custom modes.
- Task CRUD, categories, priority, planned pomodoros, current-task highlight, conflict detection, recurring tasks, daily-plan reuse, trash restore and original/current/actual timeline views.
- Sleep & Rhythm page with editable transition template, current/final targets, research cutoff countdown, bedtime reminder, cross-midnight sleep logs, awake time and nap tracking, editable history and trends.
- Mood check-in with anxiety/energy 0–10, emotion labels, rumination, next action, park-it notes, 15-minute timer and local history.
- Real-data statistics: today focus time, completed pomodoros, completed tasks, category distribution, 7/30-day focus trends, sleep shifts, anxiety/energy trends and recent sessions.
- Four themes plus system-follow: light, dark, warm eye-care and low-stimulus night.
- Web Audio synthesized cue system with 12 event bindings, white/brown noise, custom audio import into IndexedDB, segments, fades, shuffle/repeat and timed playback.
- JSON export/import with merge and dedupe, CSV export, five local backups, schema v2 migration, corrupt-data isolation and storage-unavailable fallback.
- Immersive focus mode, browser mini timer, strict-focus exit confirmation, notifications with in-page fallback, reduced-motion support.
- Playwright smoke tests, static checks, GitHub Actions CI and GitHub Pages demo entry.

### Fixed

- Refresh while paused followed by “continue” could end immediately because `endsAt` was read before `remainingMs`; resume now rebuilds `endsAt` from the paused remainder.
- Selecting a local audio file cleared the `FileList` before reading; the selection is now copied to an array first.
- “Shift by delay” could never target an overdue task; it now selects the most recently overdue unfinished task.
- Sleep history rows were read-only; historical sleep records can now be edited.
- First render after refresh could show a stack of overdue reminders; reminders are limited to tasks ended within the last 30 minutes and are persisted once.
- Research wrap reminder is now sent 30 minutes before the configured cutoff and uses the existing `research_wrap` sound event.
- Cutoff reminder no longer hard-codes 22:30; it follows the user’s `targets.cutoff`.
- Home screen now shows the next task hint.

### Known limitations

- QQ Music is Q1 only (launch confirmed); Q2–Q4 and automatic Pomodoro linkage are not verified.
- Dot integration is D1 only (manual JSON import/export); no verified automatic channel.
- Cross-device sync is blocked by the absence of a real transport/device.
- Mini timer is a normal browser popup, not a system-level always-on-top window.

## [1.0.0] — Internal baseline (not released)

- Initial internal prototype with timer, task list, stats and theme foundations. Retained only as a local recovery baseline; never published.
