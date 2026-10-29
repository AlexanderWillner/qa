// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

package ws.willner.thb;

import edu.umd.cs.findbugs.annotations.SuppressFBWarnings;

/** Demonstrates static and dynamic testing with an intentional integer-division bug. */
public class Average {

  /** Creates the executable teaching demo. */
  public Average() {}

  // THB milestones, shared by the demo and the tests.
  static final int THB_FOUNDED = 1992;
  static final int THB_RENAMED = 2016;

  @SuppressFBWarnings(
      value = "ICAST_IDIV_CAST_TO_DOUBLE",
      justification = "intentional bug for the demo")
  static double average(int[] values) { // SpotBugs: ICAST_IDIV_CAST_TO_DOUBLE (intentional)
    int sum = 0;
    for (int v : values) sum += v;
    return sum / values.length; // bug: integer division truncates the fraction
  }

  static double averageFixed(int[] values) {
    if (values == null || values.length == 0)
      throw new IllegalArgumentException("values must not be null or empty");
    int sum = 0;
    for (int v : values) sum += v;
    return (double) sum / values.length;
  }

  void main() {
    IO.println(
        "average(new int[]{1,2}) = "
            + average(new int[] {1, 2})
            + "  (expected 1.5, truncated by integer division)");
    IO.println(
        "THB founded "
            + THB_FOUNDED
            + ", renamed "
            + THB_RENAMED
            + ", midpoint "
            + averageFixed(new int[] {THB_FOUNDED, THB_RENAMED}));
  }
}
