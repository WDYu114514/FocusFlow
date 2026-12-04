# Changelog

All notable changes to FocusFlow are documented here. The project follows [Semantic Versioning](https://semver.org/).

## [2.0.0-rc.2] — 2026-12-04

### Added

- Action-first RC.2 visual system: 272px / minmax(540px, 1fr) / 260px desktop rails, lower-weight side panels, a 190×52px labeled primary capsule, and a consolidated low-weight Today status area.
- Six synthesized zen cues (wood, zen bell, singing bowl, water drop, wind chime, airy chord), a redesigned sound center, and progressive disclosure for advanced audio settings.
- Optional Windows QQ Music bridge (`integration/qqmusic/`) using the System Media Transport Controls (SMTC) manager.
- Real QQ Music Q4 integration: media-session discovery, actual status, play/pause/previous/next, focus-start play, completion/cutoff pause, manual-pause preservation, idempotency and local security controls.
- RC.1/RC.2 comparison screenshots, RC.2 responsive evidence, and independent-review handoff material.

### Changed

- Moved the current task above the timer and reduced reset/skip to secondary icon controls so each timer state has only one dominant action.
- Reduced visual competition from task lists and statistics; secondary status now uses compact dividers, smaller type and lower card weight.
- Added a low-height desktop breakpoint for 1366×768 and explicit mobile primary-button sizing for 768 / 390 / 370px viewports.
- Sound center opens with chimes, ambience, local music and volume; event bindings, segments, looping and fades are folded under Advanced.
- Exported JSON and local snapshots now omit the QQ bridge token; imports and snapshot restores preserve the current device token.

### Fixed

- Fixed the primary action falling below the initial viewport at 1366×768.
- Fixed generic `.control-round` rules overriding primary-button height on 768 / 390 / 370px layouts.
- Added the missing `#i-monitor` symbol used by the narrow-screen system-theme control.
- Fixed manual timer pause incorrectly pausing QQ Music.
- Prevented duplicate `play` commands and 409 responses when resuming a paused timer.
- Prevented QQ bridge credentials from leaking into JSON exports or local backups.
- Prevented duplicate focus-session records when both UI and timer callbacks observe the same completion.

### Known limitations

- Dot integration remains D1 only (manual JSON import/export); no verified automatic channel.
- Real two-device sync remains BLOCKED.
- Independent quality review is not done; handoff material is provided.
- Human subjective listening review is not tested.
- QQ Music Q4 is verified only on the tested Windows machine with a local bridge; GitHub Pages does not connect to a visitor's local bridge.
- Mini timer is a normal browser popup, not a system-level always-on-top window.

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
