// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

package ws.willner.thb;

/** Prints the demo output. The method under test stays in {@link Average}. */
public class AverageDemo {

  /** Creates the executable demo. */
  public AverageDemo() {}

  void main() {
    IO.println(
        "average(new int[]{1,2}) = "
            + Average.average(new int[] {1, 2})
            + "  (expected 1.5, truncated by integer division)");
    IO.println(
        "THB founded "
            + Average.THB_FOUNDED
            + ", renamed "
            + Average.THB_RENAMED
            + ", midpoint "
            + Average.average(new int[] {Average.THB_FOUNDED, Average.THB_RENAMED}));
  }
}
