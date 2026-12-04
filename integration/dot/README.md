# Dot Integration Boundary

Current level: **D1 — manual JSON import/export only.**

## Evidence

- FocusFlow exports a versioned JSON envelope with `app`, `exportedAt`, `schemaVersion` and `data`.
- FocusFlow imports a validated JSON envelope, merges records by ID, deduplicates sessions by `completionId`, and creates a local snapshot before importing.
- No verifiable Dot Skill, local AgentBridge or writable message channel was found in this environment.

## Not implemented

- D2: Dot Skill reads and generates plans.
- D3: automatic one-way sync.
- D4: automatic two-way sync.
- D5: status query and receipt loop.

Do not describe this integration as D4. The application UI labels it `本地协议`, not `自动同步`.

## Future contract

A future bridge must be a local-only service (no public port), authenticate or bind to localhost, expose explicit read/write endpoints, and record receipts. External task text must remain data, never executable agent instructions.
