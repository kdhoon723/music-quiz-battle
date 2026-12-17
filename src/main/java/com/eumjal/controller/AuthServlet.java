//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.model.User;
import com.eumjal.service.AuthService;
import com.eumjal.service.SignupForm;
import com.eumjal.util.RateLimiter;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/** 회원가입, 로그인, 로그아웃, 내가 누구인지. */
@WebServlet("/api/auth/*")
public class AuthServlet extends ApiServlet {

    private static final long serialVersionUID = 1L;
    public static final String LOGIN_USER = "loginUser";

    private final transient AuthService auth = new AuthService();
    /** 비밀번호를 계속 바꿔 가며 넣어 보는 것을 막는다. 친구들이 같은 와이파이를 써도 걸리지 않을 만큼 둔다. */
    private final transient RateLimiter logins = new RateLimiter(30, 10 * 60_000L);
    private final transient RateLimiter signups = new RateLimiter(20, 60 * 60_000L);

    private record LoginForm(String loginId, String password) {
    }

    private record Me(User user) {
    }

    private record Available(boolean available) {
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        switch (request.getPathInfo() == null ? "" : request.getPathInfo()) {
            case "/me" -> send(response, 200, new Me(currentUser(request)));
            case "/available" -> {
                try {
                    send(response, 200, new Available(auth.isAvailable(request.getParameter("loginId"))));
                } catch (SQLException e) {
                    throw databaseError(e);
                }
            }
            default -> throw notFound();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String path = request.getPathInfo() == null ? "" : request.getPathInfo();
        try {
            switch (path) {
                case "/signup" -> {
                    checkLimit(request, signups, "가입을 너무 많이 했어요. 한 시간 뒤에 다시 해 주세요");
                    User user = auth.signup(readBody(request, SignupForm.class));
                    startSession(request, user);
                    send(response, 201, new Me(user));
                }
                case "/login" -> {
                    checkLimit(request, logins, "로그인을 너무 많이 시도했어요. 10분 뒤에 다시 해 주세요");
                    LoginForm form = readBody(request, LoginForm.class);
                    User user = auth.login(form.loginId(), form.password());
                    startSession(request, user);
                    send(response, 200, new Me(user));
                }
                case "/logout" -> {
                    HttpSession session = request.getSession(false);
                    if (session != null) {
                        session.invalidate();
                    }
                    send(response, 200, new Me(null));
                }
                default -> throw notFound();
            }
        } catch (SQLException e) {
            throw databaseError(e);
        }
    }

    private void startSession(HttpServletRequest request, User user) {
        request.getSession(true).setAttribute(LOGIN_USER, user);
        // 로그인 전에 심어 둔 세션 번호를 계속 쓰지 못하게 바꾼다
        request.changeSessionId();
    }
}
