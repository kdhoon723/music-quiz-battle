//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import java.security.SecureRandom;

/** 방 코드. 말로 불러 줄 때 헷갈리는 0·O, 1·I·L 은 쓰지 않는다. */
public final class RoomCode {

    private static final String LETTERS = "23456789ABCDEFGHJKMNPQRSTUVWXYZ";
    private static final int LENGTH = 4;
    private static final SecureRandom RANDOM = new SecureRandom();

    private RoomCode() {
    }

    public static String create() {
        StringBuilder code = new StringBuilder(LENGTH);
        for (int i = 0; i < LENGTH; i++) {
            code.append(LETTERS.charAt(RANDOM.nextInt(LETTERS.length())));
        }
        return code.toString();
    }

    public static boolean isValid(String code) {
        return code != null && code.length() == LENGTH && code.chars().allMatch(c -> LETTERS.indexOf(c) >= 0);
    }
}
