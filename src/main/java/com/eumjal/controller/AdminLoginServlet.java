//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.model.User;
import com.eumjal.service.AuthService;
import com.eumjal.util.ApiException;
import com.eumjal.util.RateLimiter;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** A1 관리자 로그인과 로그아웃. 회원과 같은 users 표를 쓰고 역할이 ADMIN 인 계정만 통과한다. */
@WebServlet({ "/admin/login", "/admin/logout" })
public class AdminLoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final transient AuthService auth = new AuthService();
    private final transient RateLimiter limiter = new RateLimiter(10, 10 * 60_000L);

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/admin/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if ("/admin/logout".equals(request.getServletPath())) {
            request.getSession().invalidate();
            response.sendRedirect(request.getContextPath() + "/admin/login");
            return;
        }
        try {
            ApiServlet.checkLimit(request, limiter, "너무 많이 시도했습니다. 10분 뒤에 다시 해 주세요");
            User user = auth.login(request.getParameter("loginId"), request.getParameter("password"));
            if (user.role() != User.Role.ADMIN) {
                throw new ApiException(403, null, "관리자 권한이 없는 계정입니다");
            }
            AuthServlet.startSession(request, user);
            response.sendRedirect(request.getContextPath() + "/admin");
            return;
        } catch (ApiException e) {
            response.setStatus(e.getStatus());
            request.setAttribute("failed", e.getMessage());
        } catch (SQLException e) {
            log("DB 오류", e);
            response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
            request.setAttribute("failed", "지금은 DB 에 연결할 수 없습니다");
        }
        doGet(request, response);
    }
}
