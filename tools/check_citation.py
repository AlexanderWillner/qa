# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
"""Fail when CITATION.cff and pom.xml declare different versions."""
import re
import sys
from pathlib import Path
from xml.etree import ElementTree

ROOT = Path(__file__).resolve().parent.parent


def pom_version(pom: str) -> str:
    """Return the project version, not a dependency or plugin version."""
    project = ElementTree.fromstring(pom)
    namespace = project.tag[: project.tag.index("}") + 1] if "}" in project.tag else ""
    version = project.find(f"{namespace}version")
    if version is None or not version.text:
        raise ValueError("pom.xml has no project version")
    return version.text.strip()


def citation_version(citation: str) -> str:
    """Return the version from the top-level YAML key."""
    match = re.search(r"^version:\s*(\S+)\s*$", citation, re.MULTILINE)
    if not match:
        raise ValueError("CITATION.cff has no version")
    return match.group(1).strip("'\"")


def mismatch(pom: str, citation: str) -> str | None:
    """Return a message when the versions differ, otherwise None."""
    pom_value = pom_version(pom)
    citation_value = citation_version(citation)
    if pom_value == citation_value:
        return None
    return f"CITATION.cff version {citation_value} != pom.xml {pom_value}"


def main() -> int:
    try:
        problem = mismatch(
            (ROOT / "pom.xml").read_text(encoding="utf-8"),
            (ROOT / "CITATION.cff").read_text(encoding="utf-8"),
        )
    except (OSError, ValueError, ElementTree.ParseError) as error:
        print(f"Citation version check failed: {error}")
        return 1
    if problem:
        print(problem)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
