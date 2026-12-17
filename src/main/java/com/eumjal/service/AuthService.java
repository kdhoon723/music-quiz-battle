//20241476-김도훈-(2026-12-17)
package com.eumjal.service;

import java.sql.SQLException;

import org.mindrot.jbcrypt.BCrypt;

import com.eumjal.util.ApiException;
import com.eumjal.dao.UserDAO;
import com.eumjal.model.User;

/** 회원가입과 로그인 규칙. */
public class AuthService {

    private static final int START_SKILL = 1000;

    private final UserDAO users = new UserDAO();

    public User signup(SignupForm input) throws SQLException {
        SignupForm form = input.check();
        String hash = BCrypt.hashpw(form.password(), BCrypt.gensalt());
        long id = users.insert(form.loginId(), hash, form.nickname(), form.characterCode())
                .orElseThrow(() -> new ApiException(409, "loginId", "이미 있는 아이디예요"));
        return new User(id, form.loginId(), form.nickname(), form.characterCode(), User.Role.USER, START_SKILL);
    }

    public boolean isAvailable(String loginId) throws SQLException {
        return loginId != null && users.findByLoginId(loginId).isEmpty();
    }

    public User login(String loginId, String password) throws SQLException {
        if (loginId == null || password == null) {
            throw wrongLogin();
        }
        UserDAO.Credential found = users.findByLoginId(loginId).orElseThrow(AuthService::wrongLogin);
        if (!BCrypt.checkpw(password, found.passwordHash())) {
            throw wrongLogin();
        }
        if (found.suspended()) {
            throw new ApiException(403, null, "이용이 정지된 계정이에요");
        }
        users.touchLastLogin(found.user().id());
        return found.user();
    }

    private static ApiException wrongLogin() {
        return new ApiException(401, "password", "아이디나 비밀번호가 달라요");
    }
}
