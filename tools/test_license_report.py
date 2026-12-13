# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
import unittest
from pathlib import Path

from license_report import render

TEMPLATE = (Path(__file__).resolve().parent / "reports-template.html").read_text(encoding="utf-8")


class LicenseReportTest(unittest.TestCase):
    def test_inventory_is_escaped_and_unknown_licenses_stay_visible(self):
        page = render(
            "Lists of 2 third-party dependencies.\n"
            " (MIT) Example <script> (example:demo:1)\n"
            " (Unknown license) Missing & metadata (example:unknown:2)\n",
            TEMPLATE,
        )
        self.assertIn("&lt;script&gt;", page)
        self.assertNotIn("<script>", page)
        self.assertIn("Unknown license", page)
        self.assertIn("Missing &amp; metadata", page)
        self.assertEqual(page.count("<li>"), 2)
        self.assertIn("Third-party licenses", page)
        self.assertIn("reports.css", page)
        self.assertNotIn("__", page)

    def test_empty_inventory_fails(self):
        with self.assertRaises(ValueError):
            render("\n", TEMPLATE)


if __name__ == "__main__":
    unittest.main()
