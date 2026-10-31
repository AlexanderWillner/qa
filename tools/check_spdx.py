# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
"""Fail when a versioned file lacks the SPDX tags used across this repository.

Runs from the pre-commit hook with the staged file names, so untracked junk
such as macOS `.DS_Store` files cannot fail a commit.
"""
import sys
from pathlib import Path

TAGS = ("SPDX-FileCopyrightText:", "SPDX-License-Identifier:")
# Formats without comment syntax, license texts and generated wrapper files
# (Apache-licensed upstream, see AGENTS.md): nothing to tag there.
UNTAGGED = {"LICENSE.md", ".markdownlint.json", "devcontainer.json", "jvm.config",
             "maven-wrapper.properties", "mvnw", "mvnw.cmd"}


def missing_tags(paths):
    """Return the paths that do not carry both SPDX tags."""
    missing = []
    for name in paths:
        path = Path(name)
        if path.name in UNTAGGED or path.parent.name == "LICENSES":
            continue
        text = path.read_text(encoding="utf-8", errors="ignore")
        if not all(tag in text for tag in TAGS):
            missing.append(name)
    return missing


def main(paths):
    missing = missing_tags(paths)
    for name in missing:
        print(f"{name}: add SPDX-FileCopyrightText and SPDX-License-Identifier")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
