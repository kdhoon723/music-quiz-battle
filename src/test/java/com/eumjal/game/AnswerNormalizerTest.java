//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.text.Normalizer;
import java.util.Set;

import org.junit.jupiter.api.Test;

class AnswerNormalizerTest {

    private static final Set<String> NIGHT_LETTER = Set.of("밤편지", "throughthenight");

    @Test
    void 띄어쓰기와_대소문자와_문장부호는_달라도_정답이다() {
        assertTrue(AnswerNormalizer.isCorrect(" 밤 편지 ", NIGHT_LETTER));
        assertTrue(AnswerNormalizer.isCorrect("Through the NIGHT!!", NIGHT_LETTER));
    }

    @Test
    void 비슷한_제목은_오답이다() {
        assertFalse(AnswerNormalizer.isCorrect("밤양갱", NIGHT_LETTER));
        assertFalse(AnswerNormalizer.isCorrect("밤편", NIGHT_LETTER));
    }

    @Test
    void 글자가_없는_입력은_정답이_될_수_없다() {
        assertFalse(AnswerNormalizer.isCorrect(" !? ", Set.of("")));
    }

    @Test
    void 자모가_풀린_한글과_전각_문자도_같은_값이_된다() {
        assertEquals("밤편지", AnswerNormalizer.normalize(Normalizer.normalize("밤편지", Normalizer.Form.NFD)));
        assertEquals("ditto200", AnswerNormalizer.normalize("Ｄｉｔｔｏ ２００%"));
    }
}
