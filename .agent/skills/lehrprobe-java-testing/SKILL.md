---
name: lehrprobe-java-testing
description: Build, test and report workflow for this Java 25 teaching demo (static vs dynamic testing). Use when changing code, tests or reports in lehrprobe/ — it defines the commands, gates and conventions. Source of truth for rules is AGENTS.md.
---

<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Lehrprobe Java Testing Skill

## When to use

Any code, test, report or docs change in this repo.

## Workflow

1. Check prerequisites first: `just check` (prints install hints if JDK 25 is missing).
2. Run tests with visible output: `just test` (JUnit 6, ASCII summary, also on failures).
3. Lint with the shared hook set: `just lint` (Java format, Markdown, shell, Actions, Dockerfiles, SPDX, report tests). Fix Java formatting with `just format`.
4. Full gate before finishing: `just ci-local` (`just lint` plus `just verify`: tests, JaCoCo gate 40 %, SpotBugs + FindSecBugs, SBOM, license inventory). Must be green.
5. Demo the bug: `just run`.
6. Rebuild the THB-styled HTML reports: `just report` (`target/report.html`, hub `target/reports.html`).
7. Everything incl. Maven site and license inventory: `just site`, then `just licenses`. Opt-in mutation testing: `just mutation` (PITest, 80 % score gate, `main` excluded). Containerized runs need no local JDK: `just docker`, `just docker-test`, `just docker-docs`.

## Rules (details in AGENTS.md)

- Everything in English (code, comments, docs, test names). Proper nouns (THB, faculty names) stay as they are.
- No local or OS-specific paths in project code; students receive this code later.
- JDK 25 is required; `./mvnw` wrapper is included so Maven needs no install.
- Hook set and CI share `.pre-commit-config.yaml`; `just hooks` installs `pre-commit` and `commit-msg` hooks (Conventional Commits).
- Every versioned file carries `SPDX-FileCopyrightText` and `SPDX-License-Identifier`; the hook set checks it. Generated files (`mvnw`, `mvnw.cmd`, `.mvn/`), `LICENSE.md` and the comment-free JSON configs are exempt.
- THB facts used in tests are verified: founded 1992, renamed 2016, three faculties.
- Keep the toolchain focused (JUnit, JaCoCo, SpotBugs): no new dependencies without prior agreement.
