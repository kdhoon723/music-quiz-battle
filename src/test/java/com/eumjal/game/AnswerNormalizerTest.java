//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.text.Normalizer;

import org.junit.jupiter.api.Test;

class AnswerNormalizerTest {

    @Test
    void 자모가_풀린_한글과_전각_문자도_같은_값이_된다() {
        assertEquals("밤편지", AnswerNormalizer.normalize(Normalizer.normalize("밤편지", Normalizer.Form.NFD)));
        assertEquals("ditto200", AnswerNormalizer.normalize("Ｄｉｔｔｏ ２００%"));
    }
}
