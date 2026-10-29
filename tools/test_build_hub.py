# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path


class BuildHubTest(unittest.TestCase):
    def test_html_entities_survive_template_substitution(self):
        source = Path(__file__).parent
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            tools = root / "tools"
            tools.mkdir()
            for name in ("build-hub.sh", "reports-template.html", "thb.css"):
                shutil.copy2(source / name, tools / name)
            script = tools / "build-hub.sh"
            script.write_text(script.read_text().replace(
                'heading="All reports"', 'heading="Tests &amp; reports"'
            ))
            subprocess.run(["sh", str(tools / "build-hub.sh")], check=True, capture_output=True)
            page = (root / "target/reports.html").read_text()
            self.assertNotRegex(page, r"__[A-Z_]+__")
            self.assertIn("<h1>Tests &amp; reports</h1>", page)
            self.assertNotIn("same THB design", page)


if __name__ == "__main__":
    unittest.main()
