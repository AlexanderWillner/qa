# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
import unittest

from check_citation import citation_version, mismatch, pom_version

POM = """<project xmlns="http://maven.apache.org/POM/4.0.0">
  <version>1.2.3</version>
  <dependencies>
    <dependency><version>9.9.9</version></dependency>
  </dependencies>
</project>
"""

CITATION = """cff-version: 1.2.0
version: 1.2.3
authors:
  - family-names: Example
"""


class CitationVersionTest(unittest.TestCase):
    def test_matching_versions_pass(self):
        self.assertIsNone(mismatch(POM, CITATION))

    def test_project_version_not_dependency_version(self):
        self.assertEqual(pom_version(POM), "1.2.3")

    def test_mismatch_names_both_versions(self):
        message = mismatch(POM, CITATION.replace("1.2.3", "2.0.0"))
        self.assertIn("2.0.0", message)
        self.assertIn("1.2.3", message)

    def test_missing_version_fails(self):
        with self.assertRaises(ValueError):
            citation_version("cff-version: 1.2.0\n")


if __name__ == "__main__":
    unittest.main()
