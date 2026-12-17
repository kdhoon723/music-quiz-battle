//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;

import org.junit.jupiter.api.Test;

class HangulKeysTest {

    @Test
    void 풀었다가_합치면_원래_글이_된다() {
        for (String text : List.of("밤편지", "첫눈처럼 너에게 가겠다", "사건의 지평선", "예뻤어", "값없이 앉아 읽다", "LOVE 왜 귀", "ㅋㅋ ㅠㅠ")) {
            assertEquals(text, HangulKeys.fromKeys(HangulKeys.toKeys(text)), text);
        }
    }

    @Test
    void 글쇠_순서가_바뀌면_자판_오타처럼_보인다() {
        assertEquals("밤펴닞", HangulKeys.fromKeys("ㅂㅏㅁㅍㅕㄴㅣㅈ"));
    }

    @Test
    void 닮은_제목일수록_값이_크다() {
        double near = HangulKeys.similarity("밤편지", "밤양갱");
        double far = HangulKeys.similarity("밤편지", "사건의 지평선");
        assertTrue(near > far && near < 1, near + " " + far);
    }
}
