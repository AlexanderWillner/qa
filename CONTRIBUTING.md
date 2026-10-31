<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Contributing

## Short rules

- Small, focused commits in Conventional Commits style,
  imperative summary, max 50 characters,
  e.g. `fix: stop truncating fractions`.
- `./mvnw verify` must be green before every push
  (tests, coverage, SpotBugs).
- Code comments in English, no local paths,
  no OS-specific calls in the project code
  (the demo goes to students later).
- No new dependencies without prior agreement.

## Workflow

1. Briefly describe the issue or idea.
2. Implement the change, add or adjust tests.
3. Run `just format`, then `just ci-local` (lint + Maven verification).
4. Open a pull request with description and check status.

Install `pre-commit` 4.6+ and Node.js 22+ for the lint tools; versions are
pinned in `.pre-commit-config.yaml`. Run `just hooks` once to install the
`pre-commit` and `commit-msg` hooks (Conventional Commits is enforced). Hooks
fix whitespace issues and verify formatting without running the full Maven
build. CI runs the same lint definitions plus `just verify`.
The optional `.devcontainer/` supplies these tools without IDE preferences.

## Good first issues

- Verify Windows support on real hardware:
  <https://github.com/AlexanderWillner/thb-lehrprobe/issues/7>
