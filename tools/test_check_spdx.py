# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
import tempfile
import unittest
from pathlib import Path

from check_spdx import missing_tags


class SpdxCheckTest(unittest.TestCase):
    def test_flags_files_without_tags_and_accepts_tagged_files(self):
        with tempfile.TemporaryDirectory() as tmp:
            tagged = Path(tmp, "Tagged.java")
            tagged.write_text("// SPDX-FileCopyrightText: 2026 Example\n"
                              "// SPDX-License-Identifier: MIT\nclass Tagged {}\n")
            untagged = Path(tmp, "Untagged.java")
            untagged.write_text("class Untagged {}\n")

            self.assertEqual(missing_tags([str(tagged)]), [])
            self.assertEqual(missing_tags([str(untagged)]), [str(untagged)])

    def test_generated_maven_wrapper_is_skipped(self):
        with tempfile.TemporaryDirectory() as tmp:
            wrapper = Path(tmp, "mvnw")
            wrapper.write_text("# Licensed to the Apache Software Foundation (ASF)\n")

            self.assertEqual(missing_tags([str(wrapper)]), [])

    def test_license_texts_are_skipped(self):
        with tempfile.TemporaryDirectory() as tmp:
            licenses = Path(tmp, "LICENSES")
            licenses.mkdir()
            mit = licenses / "MIT.txt"
            mit.write_text("MIT License\n\nPermission is hereby granted...\n")

            self.assertEqual(missing_tags([str(mit)]), [])


if __name__ == "__main__":
    unittest.main()
