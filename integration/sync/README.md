# Cross-device Sync Boundary

Current status: **BLOCKED for real two-device sync.**

## Implemented locally

- Each installation has a `deviceId`.
- JSON export contains device identity and timestamps.
- Import merges plans by task ID and sessions by `completionId`, with duplicate suppression.
- Import creates a local snapshot before merging and reports counts.

## Missing

- A real transport channel between devices.
- Incremental sync, conflict detection, retry and receipts.
- Device A / Device B end-to-end verification.

The UI labels the capability `单设备`, not `双向同步`. JSON merge import is not equivalent to cross-device sync.
