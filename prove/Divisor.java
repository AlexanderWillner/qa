// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

// The input check of average() as a standalone excerpt for the OpenJML demo.
// The two JML assertions are plain comments for javac and proof obligations for
// `just prove`. Maven does not compile this file: the proof runs on the source,
// and the demo, the tests and the reports stay untouched by it.

class Divisor {
  static int checkedLength(int /*@ nullable @*/ [] values) {
    if (values == null || values.length == 0) throw new IllegalArgumentException();
    //@ assert values != null;
    //@ assert values.length > 0;
    return values.length;
  }
}
