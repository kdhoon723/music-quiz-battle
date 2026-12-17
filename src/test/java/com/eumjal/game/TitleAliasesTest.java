//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.util.List;

import org.junit.jupiter.api.Test;

class TitleAliasesTest {

    @Test
    void 괄호와_버전_표시를_뺀_제목이_먼저_온다() {
        assertEquals(List.of("eight", "eight (feat. SUGA)"), TitleAliases.from("eight (feat. SUGA)"));
        assertEquals("거리에서", TitleAliases.from("거리에서 - Remastered").get(0));
    }

    @Test
    void 두_언어로_적은_제목은_둘_다_정답이다() {
        assertEquals(List.of("봄날", "봄날 (Spring Day)", "Spring Day"), TitleAliases.from("봄날 (Spring Day)"));
    }

    @Test
    void 피처링이나_버전은_정답이_되지_않는다() {
        assertEquals(List.of("밤편지", "밤편지 (feat. Kim)"), TitleAliases.from("밤편지 (feat. Kim)"));
        assertEquals(List.of("사랑", "사랑 (Live)"), TitleAliases.from("사랑 (Live)"));
    }
}
