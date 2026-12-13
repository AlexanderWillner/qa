// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

package ws.willner.quality;

/** Prints the demo output. The method under test stays in {@link Average}. */
public class AverageDemo {

  /** Creates the executable demo. */
  public AverageDemo() {}

  /** Prints integer division, int overflow and the empty-input exception. */
  void main() {
    IO.println(
        "integer division: average({1, 2}) = "
            + Average.average(new int[] {1, 2})
            + " (expected 1.5)");
    IO.println(
        "int overflow:     average({2147483647, 2147483647}) = "
            + Average.average(new int[] {Integer.MAX_VALUE, Integer.MAX_VALUE})
            + " (expected 2.147483647E9)");
    try {
      Average.average(new int[] {});
    } catch (RuntimeException expected) {
      IO.println(
          "empty input:      "
              + expected.getClass().getSimpleName()
              + " (expected IllegalArgumentException)");
    }
  }
}
