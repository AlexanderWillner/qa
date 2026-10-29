# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
import tempfile
import unittest
from pathlib import Path

from package_pages import REQUIRED, build_pages


class PackagePagesTest(unittest.TestCase):
    def test_missing_report_fails_before_replacing_existing_output(self):
        with tempfile.TemporaryDirectory() as directory:
            target = Path(directory)
            output = target / "pages"
            output.mkdir()
            (output / "previous.html").write_text("previous build")
            with self.assertRaises(FileNotFoundError):
                build_pages(target)
            self.assertTrue((output / "previous.html").exists())

    def test_packages_only_reports_and_replaces_stale_output(self):
        with tempfile.TemporaryDirectory() as directory:
            target = Path(directory)
            for name in REQUIRED:
                path = target / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(name)
            (target / "private.txt").write_text("not for publishing")
            output = build_pages(target)
            self.assertEqual((output / "index.html").read_text(), "reports.html")
            self.assertTrue((output / ".nojekyll").is_file())
            for name in REQUIRED:
                self.assertTrue((output / name).is_file(), name)
            self.assertFalse((output / "private.txt").exists())
            (output / "stale.html").write_text("old")
            build_pages(target)
            self.assertFalse((output / "stale.html").exists())


if __name__ == "__main__":
    unittest.main()
