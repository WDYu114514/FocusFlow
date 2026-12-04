# Contributing

FocusFlow is deliberately small: one HTML file and a set of local-first features. Contributions should preserve that boundary.

## Ground rules

- Keep `FocusFlow.html` runnable by double-click, offline, without a build step.
- Do not add external CDNs, remote fonts, trackers, accounts or backend dependencies.
- Do not add real user data, credentials, private screenshots or licensed audio that cannot be redistributed.
- Preserve the product ethics: no sleep shaming, no medical scoring, no manipulative gamification.

## Development

```powershell
# Static checks (no dependencies)
node qa/automated-tests/static-check.mjs

# Browser smoke tests
npm install
npx playwright install chromium
npx playwright test
```

## Commit convention

Use Conventional Commits:

```text
feat: add custom audio event binding
fix: prevent duplicate timer completion
test: cover cross-midnight sleep calculation
docs: update integration boundaries
chore: configure GitHub Actions
```

## Pull requests

- Describe the user-visible change and the exact test evidence.
- Keep unrelated refactors out of functional fixes.
- Include screenshots for visual changes (fictional example data only).
- Run the static check and the Playwright smoke suite before pushing.

## Data safety

Never commit `work/`, `outputs/`, browser profiles, exported JSON/CSV, audio files, logs or any file containing personal task, sleep or mood data. See `SECURITY.md` and `.gitignore`.
