//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.dao.AdminSetDAO;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;

/** A7 신고(/admin/reports)와 세트 목록(/admin/sets). 숨기고 되돌리는 일이 같아 함께 둔다. */
@WebServlet({ "/admin/reports", "/admin/sets" })
public class AdminSetServlet extends AdminServlet {

    private static final long serialVersionUID = 1L;

    private final transient AdminSetDAO sets = new AdminSetDAO();

    @Override
    protected String show(HttpServletRequest request) throws SQLException {
        if ("/admin/reports".equals(request.getServletPath())) {
            boolean open = !"done".equals(request.getParameter("tab"));
            int page = page(request, sets.countReports(open));
            request.setAttribute("open", open);
            request.setAttribute("reports", sets.reports(open, PAGE_SIZE, page * PAGE_SIZE));
            return "reports";
        }
        String query = request.getParameter("q");
        String status = request.getParameter("status");
        int page = page(request, sets.countSets(query, status, null));
        request.setAttribute("sets", sets.sets(query, status, null, PAGE_SIZE, page * PAGE_SIZE));
        return "sets";
    }

    @Override
    protected String act(String action, HttpServletRequest request) throws SQLException, IOException {
        long adminId = admin(request).id();
        switch (action) {
            case "hide" -> {
                sets.hide(number(request, "setId"), adminId);
                return "세트를 숨겼습니다. 목록과 링크에서 모두 보이지 않습니다";
            }
            case "restore" -> {
                sets.restore(number(request, "setId"), adminId);
                return "세트를 되돌렸습니다";
            }
            case "reject" -> {
                sets.reject(number(request, "setId"), adminId);
                return "문제 없음으로 처리했습니다";
            }
            default -> {
                return super.act(action, request);
            }
        }
    }
}
