//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

import java.io.Serializable;

/** 로그인한 회원. 비밀번호 해시는 담지 않아 세션이나 JSON 으로 새어 나갈 일이 없다. */
public record User(long id, String loginId, String nickname, String characterCode, Role role, int skillScore)
        implements Serializable {

    public enum Role {
        USER, ADMIN
    }
}
