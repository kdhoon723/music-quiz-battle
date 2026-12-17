//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.dao.AdminSetDAO;
import com.eumjal.dao.AdminUserDAO;
import com.eumjal.dao.HistoryDAO;
import com.eumjal.service.AuthService;
import com.eumjal.util.ApiException;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;

/** A8 회원 목록(/admin/users)과 회원 한 명(/admin/users/{번호}) */
@WebServlet("/admin/users/*")
public class AdminUserServlet extends AdminServlet {

    private static final long serialVersionUID = 1L;
    private static final int ROWS = 10;

    private final transient AdminUserDAO users = new AdminUserDAO();
    private final transient AdminSetDAO sets = new AdminSetDAO();
    private final transient HistoryDAO history = new HistoryDAO();
    private final transient AuthService auth = new AuthService();

    @Override
    protected String show(HttpServletRequest request) throws SQLException {
        if (request.getPathInfo() == null || "/".equals(request.getPathInfo())) {
            String query = request.getParameter("q");
            String status = request.getParameter("status");
            int page = page(request, users.count(query, status));
            request.setAttribute("users", users.list(query, status, PAGE_SIZE, page * PAGE_SIZE));
            return "users";
        }
        AdminUserDAO.UserRow user = find(id(request));
        request.setAttribute("user", user);
        request.setAttribute("stats", history.stats(user.id()));
        request.setAttribute("games", history.games(user.id(), ROWS, 0));
        request.setAttribute("sets", sets.sets(null, null, user.id(), ROWS, 0));
        return "user";
    }

    private AdminUserDAO.UserRow find(long userId) throws SQLException {
        return users.find(userId).orElseThrow(() -> new ApiException(404, null, "없는 회원입니다"));
    }

    @Override
    protected String act(String action, HttpServletRequest request) throws SQLException, IOException {
        AdminUserDAO.UserRow user = find(request.getPathInfo() == null ? number(request, "userId") : id(request));
        if (user.locked()) {
            throw new ApiException(400, null, "이 계정은 여기서 바꿀 수 없습니다");
        }
        switch (action) {
            case "suspend" -> {
                users.setSuspended(user.id(), true);
                return user.nickname() + " 계정을 정지했습니다. 지난 기록은 그대로 남습니다";
            }
            case "resume" -> {
                users.setSuspended(user.id(), false);
                return user.nickname() + " 계정의 정지를 풀었습니다";
            }
            case "password" -> {
                auth.resetPassword(user.id(), request.getParameter("password"));
                return "새 비밀번호를 정했습니다. 본인에게 알려 주고, 내 정보의 설정에서 바꾸라고 해 주세요";
            }
            default -> {
                return super.act(action, request);
            }
        }
    }
}
