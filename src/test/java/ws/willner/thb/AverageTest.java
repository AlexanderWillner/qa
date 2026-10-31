// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

package ws.willner.thb;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfSystemProperty;

/** One evolving teaching file: passing examples first, then an additional empty-input test. */
class AverageTest {
  @Test
  void twoEvenValues() {
    assertEquals(3.0, Average.average(new int[] {2, 4}));
  }

  @Test
  void singleValue() {
    assertEquals(1992.0, Average.average(new int[] {1992}));
  }

  @Test
  void negativeValues() {
    assertEquals(-3.0, Average.average(new int[] {-2, -4}));
  }

  @Test
  @EnabledIfSystemProperty(named = "lesson.reveal", matches = "true")
  void emptyInputRequiresDefinedRejection() {
    assertThrows(IllegalArgumentException.class, () -> Average.average(new int[] {}));
  }
}
