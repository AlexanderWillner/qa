// SPDX-FileCopyrightText: 2026 Alexander Willner
// SPDX-License-Identifier: MIT

package ws.willner.thb;

import static org.junit.jupiter.api.Assertions.*;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class AverageTest {

  @Test
  @DisplayName("fraction is preserved (the core of the bug)")
  void fractionalAverage() {
    assertEquals(1.5, Average.averageFixed(new int[] {1, 2}), 1e-9);
  }

  @Test
  @DisplayName("bug documented: integer division truncates")
  void buggyTruncation() {
    assertEquals(1.0, Average.average(new int[] {1, 2}), 1e-9);
  }

  @Test
  @DisplayName("THB founding year as a single value (1992)")
  void foundingYearAlone() {
    assertEquals(1992.0, Average.averageFixed(new int[] {Average.THB_FOUNDED}), 1e-9);
  }

  @Test
  @DisplayName("midpoint between founding (1992) and renaming (2016)")
  void foundingToRename() {
    assertEquals(
        2004.0, Average.averageFixed(new int[] {Average.THB_FOUNDED, Average.THB_RENAMED}), 1e-9);
  }

  @Test
  @DisplayName("three faculties: computer science and media, technology, business")
  void threeFaculties() {
    assertEquals(2.0, Average.averageFixed(new int[] {1, 2, 3}), 1e-9);
  }

  @Test
  @DisplayName("empty array throws IllegalArgumentException")
  void emptyThrows() {
    assertThrows(IllegalArgumentException.class, () -> Average.averageFixed(new int[] {}));
  }

  @Test
  @DisplayName("null throws IllegalArgumentException")
  void nullThrows() {
    assertThrows(IllegalArgumentException.class, () -> Average.averageFixed(null));
  }
}
