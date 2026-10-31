// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

// The same body as Average.average, without the JML precondition. This is what a
// prover sees when nobody states an assumption: the division-by-zero obligation
// stays open, next to the int-sum range obligations.
// `just prove` runs this file so the lecture can compare it with Average.java,
// which carries the precondition instead.

class AverageUnannotated {
  static double average(int[] values) {
    int sum = 0;
    for (int v : values) sum += v;
    return sum / values.length;
  }
}
