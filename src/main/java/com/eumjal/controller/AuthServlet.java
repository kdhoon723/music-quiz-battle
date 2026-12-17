//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.model.User;
import com.eumjal.service.AuthService;
import com.eumjal.service.SignupForm;
import com.eumjal.util.ApiException;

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

    private record LoginForm(String loginId, String password) {
    }

    private record Me(User user) {
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!"/me".equals(request.getPathInfo())) {
            throw new ApiException(404, null, "없는 주소예요");
        }
        HttpSession session = request.getSession(false);
        send(response, 200, new Me(session == null ? null : (User) session.getAttribute(LOGIN_USER)));
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String path = request.getPathInfo() == null ? "" : request.getPathInfo();
        try {
            switch (path) {
                case "/signup" -> {
                    User user = auth.signup(readBody(request, SignupForm.class));
                    startSession(request, user);
                    send(response, 201, new Me(user));
                }
                case "/login" -> {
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
                default -> throw new ApiException(404, null, "없는 주소예요");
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
