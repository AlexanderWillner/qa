# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
"""Render Maven's dependency license inventory using the existing report shell."""
import sys
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
INVENTORY = ROOT / "target" / "generated-sources" / "license" / "THIRD-PARTY.txt"
TEMPLATE = ROOT / "tools" / "reports-template.html"
OUTPUT = ROOT / "target" / "licenses.html"


def render(inventory: str, template: str) -> str:
    lines = [line.strip() for line in inventory.splitlines() if line.strip()]
    if len(lines) < 2:
        raise ValueError("Dependency license inventory is empty")
    entries = "\n".join(f"<li>{escape(line)}</li>" for line in lines[1:])
    content = (
        '<section class="card wide"><h2>Dependency licenses</h2>'
        f'<p>{escape(lines[0])}</p><ul class="dependency-list">{entries}</ul>'
        '<p>Includes transitive, test and provided dependencies. '
        'Build plugins and container packages are outside this inventory. '
        'Unknown licenses require review; metadata is not legal clearance.</p>'
        '<p><a href="generated-sources/license/THIRD-PARTY.txt">Raw inventory</a>'
        ' · <a href="reports.html">All reports</a></p></section>'
    )
    return (
        template.replace("__PAGE_TITLE__", "Third-party licenses")
        .replace("__PAGE_HEADING__", "Third-party licenses")
        .replace("__PAGE_INTRO__", "Dependency license inventory from Maven metadata.")
        .replace(
            "__PAGE_DESCRIPTION__",
            "Dependency license inventory of the software quality demo, generated from Maven metadata.",
        )
        .replace("__REPORTS__", content)
    )


if __name__ == "__main__":
    OUTPUT.write_text(
        render(
            INVENTORY.read_text(encoding="utf-8"),
            TEMPLATE.read_text(encoding="utf-8"),
        ),
        encoding="utf-8",
    )
    print(f"License report: {OUTPUT.relative_to(ROOT)}", file=sys.stderr)
