//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.sql.SQLException;

import com.eumjal.dao.AdminSongDAO;
import com.eumjal.dao.DashboardDAO;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;

/** A2 현황 */
@WebServlet("/admin")
public class AdminHomeServlet extends AdminServlet {

    private static final long serialVersionUID = 1L;
    private static final int MIN_PLAYS = 5;
    private static final int ROWS = 5;

    private final transient DashboardDAO dashboard = new DashboardDAO();
    private final transient AdminSongDAO songs = new AdminSongDAO();

    @Override
    protected String show(HttpServletRequest request) throws SQLException {
        request.setAttribute("numbers", dashboard.numbers());
        request.setAttribute("minPlays", MIN_PLAYS);
        request.setAttribute("hardest", songs.extremes(true, MIN_PLAYS, ROWS));
        request.setAttribute("easiest", songs.extremes(false, MIN_PLAYS, ROWS));
        return "home";
    }
}
