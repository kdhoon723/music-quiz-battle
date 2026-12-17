//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class RoomCodeTest {

    @Test
    void 만든_코드는_모두_올바른_코드다() {
        for (int i = 0; i < 1_000; i++) {
            assertTrue(RoomCode.isValid(RoomCode.create()));
        }
    }

    @Test
    void 헷갈리는_글자와_길이가_다른_코드는_받지_않는다() {
        assertFalse(RoomCode.isValid("K7O2"));
        assertFalse(RoomCode.isValid("K7Q"));
        assertFalse(RoomCode.isValid("k7q2"));
        assertFalse(RoomCode.isValid(null));
    }
}
