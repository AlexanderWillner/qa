# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
"""Package the generated reports, never the entire build or source directory."""
import shutil
from pathlib import Path

REQUIRED = (
    "reports.html",
    "report.html",
    "licenses.html",
    "reports.css",
    "generated-sources/license/THIRD-PARTY.txt",
    "site/spotbugs.html",
    "site/apidocs/index.html",
    "site/jacoco/index.html",
    "pit-reports/index.html",
)


def build_pages(target: Path) -> Path:
    missing = [name for name in REQUIRED if not (target / name).is_file()]
    if missing:
        raise FileNotFoundError(f"Missing reports: {', '.join(missing)}")
    output = target / "pages"
    if output.exists():
        shutil.rmtree(output)
    output.mkdir()
    for name in ("reports.html", "report.html", "licenses.html", "reports.css"):
        shutil.copy2(target / name, output / name)
    for name in ("site", "pit-reports", "generated-sources/license"):
        shutil.copytree(target / name, output / name)
    shutil.copy2(output / "reports.html", output / "index.html")
    (output / ".nojekyll").touch()
    return output


if __name__ == "__main__":
    print(f"Pages artifact: {build_pages(Path('target'))}")
