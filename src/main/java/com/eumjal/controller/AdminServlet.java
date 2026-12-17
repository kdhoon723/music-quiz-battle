//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.model.User;
import com.eumjal.util.ApiException;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * 관리자 화면 서블릿의 공통 부분. GET 은 값을 담아 JSP 로 넘기고, POST 는 일을 한 뒤 보던 주소로 돌려보낸다.
 * 돌려보내므로 새로고침해도 같은 일을 두 번 하지 않는다.
 */
abstract class AdminServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    protected static final int PAGE_SIZE = 20;

    /** 화면에 쓸 값을 담고 JSP 이름을 돌려준다. */
    protected abstract String show(HttpServletRequest request) throws SQLException, IOException;

    /** action 버튼이 한 일을 하고, 화면 위에 보여 줄 말을 돌려준다. */
    protected String act(String action, HttpServletRequest request) throws SQLException, IOException {
        throw new ApiException(400, null, "할 수 없는 일입니다");
    }

    @Override
    protected final void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 앞의 POST 가 남긴 말은 한 번만 보여 준다
        for (String name : new String[] { "done", "failed" }) {
            request.setAttribute(name, request.getSession().getAttribute(name));
            request.getSession().removeAttribute(name);
        }
        String view;
        try {
            view = show(request);
        } catch (ApiException e) {
            response.setStatus(e.getStatus());
            request.setAttribute("message", e.getMessage());
            view = "error";
        } catch (SQLException e) {
            log("DB 오류", e);
            response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
            request.setAttribute("message", "지금은 DB 에 연결할 수 없습니다");
            view = "error";
        }
        request.getRequestDispatcher("/WEB-INF/views/admin/" + view + ".jsp").forward(request, response);
    }

    @Override
    protected final void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String action = request.getParameter("action");
        try {
            request.getSession().setAttribute("done", act(action == null ? "" : action, request));
        } catch (ApiException e) {
            request.getSession().setAttribute("failed", e.getMessage());
        } catch (SQLException e) {
            log("DB 오류", e);
            request.getSession().setAttribute("failed", "저장하지 못했습니다. 잠시 뒤 다시 해 주세요");
        }
        String query = request.getQueryString();
        response.sendRedirect(request.getRequestURI() + (query == null ? "" : "?" + query));
    }

    protected static User admin(HttpServletRequest request) {
        return (User) request.getAttribute("admin");
    }

    /** 주소 뒤의 번호. 없거나 숫자가 아니면 없는 화면이다. */
    protected static long id(HttpServletRequest request) {
        String info = request.getPathInfo();
        if (info == null || !info.matches("/\\d{1,18}")) {
            throw new ApiException(404, null, "없는 화면입니다");
        }
        return Long.parseLong(info.substring(1));
    }

    protected static long number(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        if (value == null || !value.matches("\\d{1,18}")) {
            throw new ApiException(400, name, "보낸 값이 올바르지 않습니다");
        }
        return Long.parseLong(value);
    }

    protected static String text(HttpServletRequest request, String name, int max, String label) {
        String value = request.getParameter(name) == null ? "" : request.getParameter(name).strip();
        if (value.isEmpty() || value.length() > max) {
            throw new ApiException(400, name, label + " 1~" + max + "자로 써 주세요");
        }
        return value;
    }

    /** 쪽 번호(0부터)를 정하고 JSP 의 쪽 번호 줄에 쓸 값을 담는다. */
    protected static int page(HttpServletRequest request, int total) {
        int pages = Math.max(1, (total + PAGE_SIZE - 1) / PAGE_SIZE);
        int page = Math.min(ApiServlet.page(request), pages - 1);
        request.setAttribute("pageNumber", page);
        request.setAttribute("pages", pages);
        request.setAttribute("total", total);
        return page;
    }
}
