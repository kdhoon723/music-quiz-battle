//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;

import com.eumjal.util.Database;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** 서버와 DB 가 살아 있는지 알려 준다. */
@WebServlet("/api/health")
public class HealthServlet extends ApiServlet {

    private static final long serialVersionUID = 1L;

    private enum DbState {
        UP, DOWN, NOT_CONFIGURED
    }

    private record Health(String server, DbState db, long serverTime) {
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        send(response, 200, new Health("UP", checkDatabase(), System.currentTimeMillis()));
    }

    private DbState checkDatabase() {
        if (!Database.isConfigured()) {
            return DbState.NOT_CONFIGURED;
        }
        try (Connection connection = Database.getConnection()) {
            return DbState.UP;
        } catch (SQLException e) {
            log("DB 연결 실패", e);
            return DbState.DOWN;
        }
    }
}
