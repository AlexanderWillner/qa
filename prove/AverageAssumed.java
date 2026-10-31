// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

// The body of Average.average with one JML precondition added. A precondition is
// an assumption about the caller, not a proof of the code: it silences the
// division-by-zero obligation instead of discharging it, and it says nothing
// about average(new int[]{}). Only the int-sum range obligations stay open.
// `just prove` runs this file to show that difference next to the unannotated
// Average.average.

class AverageAssumed {
  //@ requires values != null && values.length > 0;
  static double average(int[] values) {
    int sum = 0;
    for (int v : values) sum += v;
    return sum / values.length;
  }
}
