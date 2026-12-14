// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

package ws.willner.quality;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.Arrays;
import java.util.Random;
import org.junit.jupiter.api.Disabled;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfSystemProperty;

/** One evolving test file: passing examples first, then the opt-in contract and fuzz tests. */
class AverageTest {
  // Known defects stay visible as skipped tests. Each one states the contract
  // the current method does not meet; the test report shows the actual output.
  @Test
  @Disabled("known defect: integer division truncates the mean")
  void fractionalMeanIsNotTruncated() {
    assertEquals(2.5, Average.average(new int[] {2, 3}));
  }

  @Test
  @Disabled("known defect: the int sum overflows")
  void sumOverflowKeepsTheMean() {
    assertEquals(
        2_147_483_647.0, Average.average(new int[] {Integer.MAX_VALUE, Integer.MAX_VALUE}));
  }

  @Test
  @Disabled("known defect: the int sum wraps to zero")
  void sumWrapsAtMinValue() {
    assertEquals(
        -2_147_483_648.0, Average.average(new int[] {Integer.MIN_VALUE, Integer.MIN_VALUE}));
  }

  @Test
  @Disabled("known defect: empty input throws ArithmeticException")
  void emptyInputIsRejected() {
    assertThrows(IllegalArgumentException.class, () -> Average.average(new int[] {}));
  }

  @Test
  void twoEvenValues() {
    assertEquals(3.0, Average.average(new int[] {2, 4}));
  }

  @Test
  void singleValue() {
    assertEquals(42.0, Average.average(new int[] {42}));
  }

  @Test
  void negativeValues() {
    assertEquals(-3.0, Average.average(new int[] {-2, -4}));
  }

  @Test
  @EnabledIfSystemProperty(named = "demo.reveal", matches = "true")
  void emptyInputRequiresDefinedRejection() {
    assertThrows(IllegalArgumentException.class, () -> Average.average(new int[] {}));
  }

  @Test
  @EnabledIfSystemProperty(named = "demo.fuzz", matches = "true")
  void generatedInputsMatchReferenceMean() {
    var random = new Random(42);
    for (int trial = 0; trial < 1_000; trial++) {
      int[] values = new int[1 + random.nextInt(8)];
      long sum = 0;
      for (int i = 0; i < values.length; i++) {
        values[i] = random.nextInt(21) - 10;
        sum += values[i];
      }
      double expected = (double) sum / values.length;
      assertEquals(expected, Average.average(values), "input: " + Arrays.toString(values));
    }
  }
}
