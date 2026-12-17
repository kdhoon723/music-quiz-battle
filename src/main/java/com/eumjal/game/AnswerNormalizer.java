//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import java.text.Normalizer;
import java.util.Collection;
import java.util.Locale;

/** 답을 비교하기 전에 모양을 맞춘다. song_alias.normalized 도 이 함수로 만든다. */
public final class AnswerNormalizer {

    private AnswerNormalizer() {
    }

    /** 공백, 특수문자, 대소문자, 전각 문자 차이를 없앤다. */
    public static String normalize(String text) {
        return Normalizer.normalize(text, Normalizer.Form.NFKC)
                .toLowerCase(Locale.ROOT)
                .replaceAll("[^\\p{L}\\p{N}]", "");
    }

    public static boolean isCorrect(String input, Collection<String> normalizedAliases) {
        String answer = normalize(input);
        return !answer.isEmpty() && normalizedAliases.contains(answer);
    }
}
