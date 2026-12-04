# Security & Privacy

## Design boundary

FocusFlow is a local-first, offline-first application. It has no account system, no backend service, no analytics and no outbound data transmission. The only network calls are optional requests to a user-configured `localhost` / `127.0.0.1` QQ Music bridge; when no bridge is configured, the application makes no network requests at all.

## Data locations

| Data | Storage | Notes |
| --- | --- | --- |
| Tasks, plans, settings, sessions, sleep logs, mood logs | `localStorage` key `focusflow:v2:state` | JSON serialized; stays in the current browser profile |
| Local snapshots (max 5) | `localStorage` key `focusflow:v2:backups` | Created manually or before import/restore |
| Imported audio files | IndexedDB (`focusflow-audio` database) | Never uploaded; not included in JSON export |
| Export files | User-selected download folder | May contain private records; protect them yourself |

## Threat model

- **XSS from user input** — All task titles, notes, emotion text and imported values are escaped before insertion into the DOM. Automated test T17 confirms script payloads do not execute.
- **Malicious JSON import** — Imported data is validated and normalized; JSON is treated as data, never as executable instructions. Oversized files (>15 MB) are rejected.
- **Third-party resources** — None. Fonts are system fonts, icons are inline SVG and all cue sounds are synthesized locally with Web Audio. No CDN, no remote fonts, no remote images.
- **Credentials** — FocusFlow stores no account passwords, tokens, cookies or OAuth credentials. The optional QQ Music bridge only accepts a localhost URL, not credentials.
- **Local device exposure** — Data is protected by the browser profile and operating-system account. Anyone with access to the unlocked profile can read it. Use OS account protection and encrypted backups.

## What FocusFlow does not do

- It does not upload sleep, mood, task or audio data.
- It does not provide medical, psychological or diagnostic scoring.
- It does not bypass DRM, login, membership or copyright protection.
- It does not read or extract protected audio from QQ Music or any other player.
- It does not guarantee system-level always-on-top behaviour for the mini timer.

## Reporting

This is a personal local project. If you find a security issue, please open a private security advisory on GitHub or contact the repository owner directly. Do not include real personal data, credentials or private logs in a public issue.

## Backup hygiene

- Export a JSON backup regularly; exported files may contain private records.
- Store backups in an encrypted location if they contain sleep or mood history.
- Clearing browser site data removes the application state. Keep an external backup before clearing.
