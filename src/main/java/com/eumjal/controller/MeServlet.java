//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import com.eumjal.dao.HistoryDAO;
import com.eumjal.model.MyStats;
import com.eumjal.model.PastGame;
import com.eumjal.model.User;
import com.eumjal.service.AuthService;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** 내 정보. GET /api/me , GET /api/me/games?page= , PUT /api/me/profile , PUT /api/me/password */
@WebServlet({ "/api/me", "/api/me/*" })
public class MeServlet extends ApiServlet {

    private static final long serialVersionUID = 1L;
    private static final int PAGE_SIZE = 20;

    private final transient HistoryDAO history = new HistoryDAO();
    private final transient AuthService auth = new AuthService();

    private record MyPage(User user, MyStats stats) {
    }

    private record Games(List<PastGame> games) {
    }

    private record ProfileForm(String nickname, String characterCode) {
    }

    private record PasswordForm(String current, String next) {
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        User user = requireUser(request);
        try {
            switch (request.getPathInfo() == null ? "" : request.getPathInfo()) {
                case "" -> send(response, 200, new MyPage(user, history.stats(user.id())));
                case "/games" -> send(response, 200,
                        new Games(history.games(user.id(), PAGE_SIZE, page(request) * PAGE_SIZE)));
                default -> throw notFound();
            }
        } catch (SQLException e) {
            throw databaseError(e);
        }
    }

    @Override
    protected void doPut(HttpServletRequest request, HttpServletResponse response) throws IOException {
        User user = requireUser(request);
        try {
            switch (request.getPathInfo() == null ? "" : request.getPathInfo()) {
                case "/profile" -> {
                    ProfileForm form = readBody(request, ProfileForm.class);
                    User changed = auth.changeProfile(user, form.nickname(), form.characterCode());
                    request.getSession().setAttribute(AuthServlet.LOGIN_USER, changed);
                    send(response, 200, changed);
                }
                case "/password" -> {
                    PasswordForm form = readBody(request, PasswordForm.class);
                    auth.changePassword(user, form.current(), form.next());
                    response.setStatus(204);
                }
                default -> throw notFound();
            }
        } catch (SQLException e) {
            throw databaseError(e);
        }
    }
}
