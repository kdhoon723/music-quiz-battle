//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

import java.security.SecureRandom;

/** 주소와 토큰에 쓰는 무작위 글자. */
public final class Codes {

    private static final String LETTERS = "abcdefghijkmnpqrstuvwxyz23456789";
    private static final SecureRandom RANDOM = new SecureRandom();

    private Codes() {
    }

    public static String random(int length) {
        StringBuilder code = new StringBuilder(length);
        for (int i = 0; i < length; i++) {
            code.append(LETTERS.charAt(RANDOM.nextInt(LETTERS.length())));
        }
        return code.toString();
    }

    /** 결과·문제집 주소에 쓰는 10자리 코드. */
    public static String share() {
        return random(10);
    }
}
