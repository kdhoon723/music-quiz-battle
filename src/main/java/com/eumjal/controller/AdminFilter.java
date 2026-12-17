//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.dao.AdminSetDAO;
import com.eumjal.model.User;
import com.eumjal.service.AuthService;
import com.eumjal.util.Codes;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * 관리자 화면 문지기. 요청마다 DB 에서 역할을 다시 확인하므로 권한을 빼면 바로 막힌다.
 * 다른 사이트가 관리자의 브라우저로 몰래 보내는 요청은 화면마다 심은 표(csrf)가 없어 걸러진다.
 */
@WebFilter("/admin/*")
public class AdminFilter extends HttpFilter {

    private static final long serialVersionUID = 1L;
    private static final String CSRF = "csrf";

    private final transient AuthService auth = new AuthService();
    private final transient AdminSetDAO sets = new AdminSetDAO();

    /** 새 버전을 올리면 브라우저가 관리자 CSS 와 JS 를 다시 받게 주소에 붙인다. */
    @Override
    public void init() {
        getServletContext().setAttribute("assetVersion", System.currentTimeMillis());
    }

    @Override
    protected void doFilter(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Frame-Options", "DENY");
        if (request.getRequestURI().equals(request.getContextPath() + "/admin/login")) {
            chain.doFilter(request, response);
            return;
        }
        try {
            User admin = findAdmin(request);
            if (admin == null) {
                response.sendRedirect(request.getContextPath() + "/admin/login");
                return;
            }
            HttpSession session = request.getSession();
            if (session.getAttribute(CSRF) == null) {
                session.setAttribute(CSRF, Codes.random(32));
            }
            if ("POST".equals(request.getMethod())
                    && !session.getAttribute(CSRF).equals(request.getParameter(CSRF))) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
            request.setAttribute("admin", admin);
            request.setAttribute("openReports", sets.countOpenReports());
        } catch (SQLException e) {
            getServletContext().log("관리자 확인 실패", e);
            response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
            return;
        }
        chain.doFilter(request, response);
    }

    private User findAdmin(HttpServletRequest request) throws SQLException {
        User user = ApiServlet.currentUser(request);
        return user == null ? null
                : auth.reload(user).filter(fresh -> fresh.role() == User.Role.ADMIN).orElse(null);
    }
}
