// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

package ws.willner.thb;

import edu.umd.cs.findbugs.annotations.SuppressFBWarnings;

/** Demonstrates static and dynamic testing with an intentional integer-division bug. */
public class Average {

  // THB milestones, shared by the demo and the tests.
  static final int THB_FOUNDED = 1992;
  static final int THB_RENAMED = 2016;

  // JML: this method carries no specification on purpose. `just prove` shows what
  // OpenJML cannot establish here: possibly divide by zero, overflow and
  // underflow in the int sum. A //@ requires would hide the first one.
  @SuppressFBWarnings(
      value = "ICAST_IDIV_CAST_TO_DOUBLE",
      justification = "intentional bug for the demo")
  static double average(int[] values) { // SpotBugs: ICAST_IDIV_CAST_TO_DOUBLE (intentional)
    int sum = 0;
    for (int v : values) sum += v;
    return sum / values.length; // bug: integer division truncates the fraction
  }
}
