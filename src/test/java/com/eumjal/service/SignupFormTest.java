//20241476-김도훈-(2026-12-17)
package com.eumjal.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.Test;

import com.eumjal.util.ApiException;

class SignupFormTest {

    @Test
    void 닉네임_앞뒤_공백은_지운다() {
        assertEquals("준서", new SignupForm("junseo99", "password1", " 준서 ", "drum").check().nickname());
    }

    @Test
    void 잘못된_칸의_이름을_알려_준다() {
        assertEquals("loginId", wrongField(new SignupForm("Jun", "password1", "준서", "drum")));
        assertEquals("password", wrongField(new SignupForm("junseo99", "short", "준서", "drum")));
        assertEquals("password", wrongField(new SignupForm("junseo99", "가".repeat(25), "준서", "drum")));
        assertEquals("nickname", wrongField(new SignupForm("junseo99", "password1", "  ", "drum")));
        assertEquals("characterCode", wrongField(new SignupForm("junseo99", "password1", "준서", "cat")));
    }

    private static String wrongField(SignupForm form) {
        return assertThrows(ApiException.class, form::check).getField();
    }
}
