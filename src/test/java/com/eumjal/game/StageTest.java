//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class StageTest {

    @Test
    void 시안에_적힌_점수가_그대로_나온다() {
        assertEquals(1180, Stage.ONE.score(1_000));
        assertEquals(720, Stage.TWO.score(4_000));
        assertEquals(340, Stage.FOUR.score(8_000));
    }

    @Test
    void 시간이_다_지나면_기본_점수만_받는다() {
        assertEquals(1000, Stage.ONE.score(10_000));
        assertEquals(300, Stage.FOUR.score(60_000));
    }

    @Test
    void 시계가_어긋나_음수가_와도_최대_점수를_넘지_않는다() {
        assertEquals(1200, Stage.ONE.score(-500));
    }
}
