// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

package ws.willner.quality;

import edu.umd.cs.findbugs.annotations.SuppressFBWarnings;

/** Demonstrates static and dynamic testing with an intentional integer-division bug. */
public class Average {

  /** Not instantiated: the demo uses the static method only. */
  private Average() {}

  /**
   * Returns the mean of the values, truncated towards zero by integer division.
   *
   * <p>Known defects: the {@code int} sum overflows for large values, the fraction of the mean is
   * truncated, and an empty array divides by zero.
   *
   * @param values values to average, must not be empty
   * @return the truncated mean
   * @throws ArithmeticException if {@code values} is empty
   */
  @SuppressFBWarnings(
      value = "ICAST_IDIV_CAST_TO_DOUBLE",
      justification = "intentional bug for the demo")
  static double average(int[] values) { // SpotBugs: ICAST_IDIV_CAST_TO_DOUBLE (intentional)
    int sum = 0;
    for (int v : values) sum += v;
    return sum / values.length; // bug: integer division truncates the fraction
  }
}
