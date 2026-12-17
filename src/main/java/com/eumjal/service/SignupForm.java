//20241476-김도훈-(2026-12-17)
package com.eumjal.service;

import java.nio.charset.StandardCharsets;

import com.eumjal.util.ApiException;
import com.eumjal.model.CharacterCode;

/** 회원가입 입력. check() 를 지난 값만 DB 로 간다. */
public record SignupForm(String loginId, String password, String nickname, String characterCode) {

    // BCrypt 는 72바이트 뒤를 조용히 버린다
    private static final int MAX_PASSWORD_BYTES = 72;

    public SignupForm check() {
        if (loginId == null || !loginId.matches("[a-z0-9]{4,20}")) {
            throw new ApiException(400, "loginId", "아이디는 영문 소문자와 숫자로 4~20자예요");
        }
        checkPassword(password);
        return new SignupForm(loginId, password, checkProfile(nickname, characterCode), characterCode);
    }

    static void checkPassword(String password) {
        if (password == null || password.length() < 8) {
            throw new ApiException(400, "password", "비밀번호는 8자 이상이에요");
        }
        if (password.getBytes(StandardCharsets.UTF_8).length > MAX_PASSWORD_BYTES) {
            throw new ApiException(400, "password", "비밀번호가 너무 길어요");
        }
    }

    /** 앞뒤 빈칸을 뺀 닉네임을 돌려준다. */
    static String checkProfile(String nickname, String characterCode) {
        String name = nickname == null ? "" : nickname.strip();
        if (name.isEmpty() || name.length() > 12) {
            throw new ApiException(400, "nickname", "닉네임은 1~12자예요");
        }
        if (!CharacterCode.exists(characterCode)) {
            throw new ApiException(400, "characterCode", "캐릭터를 골라 주세요");
        }
        return name;
    }
}
