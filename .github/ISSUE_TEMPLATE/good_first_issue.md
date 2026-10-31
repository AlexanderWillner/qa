---
name: Windows verification
about: Verify the teaching demo on real Windows hardware
labels: good first issue
---

<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Windows verification

## Task

Verify this repo on real Windows hardware and report the result.

## Background

The project targets macOS and Linux (tested) plus Windows (untested).
CI runs the Windows job as a blocking job, so its result is real evidence;
nobody has confirmed the workflow on a real Windows machine yet. The helper
scripts are POSIX shell, so Windows needs Git Bash (ships with Git for
Windows); the justfile already forces `sh` via `set windows-shell`.

## Do

- [ ] Install Git for Windows (Git Bash), Temurin JDK 25, `just`
- [ ] Run `just check`, `just test`, `just verify`, `just run`, `just report`
- [ ] Paste the outputs (or the first error) into this issue
- [ ] If green: note the exact version stack and close the issue
- [ ] If red: describe the failure so it becomes a follow-up issue

## Hint

Start with `just check` - it prints install hints for every missing piece.
