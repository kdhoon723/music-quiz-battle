//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.model.User;
import com.eumjal.service.SetForm;
import com.eumjal.service.SetService;
import com.eumjal.util.ApiException;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * 세트와 곡 찾기.
 * GET /api/songs?q= , GET·POST /api/sets , GET·PUT·DELETE /api/sets/{코드} , GET /api/sets/{코드}/edit·ranking ,
 * PUT·DELETE /api/sets/{코드}/like , POST /api/sets/{코드}/copy·report
 */
@WebServlet({ "/api/songs", "/api/sets", "/api/sets/*" })
public class SetServlet extends ApiServlet {

    private static final long serialVersionUID = 1L;

    private final transient SetService service = new SetService();

    private record Songs(Object songs) {
    }

    private record Sets(Object sets) {
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            if ("/api/songs".equals(request.getServletPath())) {
                requireUser(request);
                send(response, 200, new Songs(service.searchSongs(request.getParameter("q"))));
                return;
            }
            String[] path = path(request);
            if (path.length == 0) {
                send(response, 200, new Sets(service.list(request.getParameter("tab"), request.getParameter("q"),
                        page(request), currentUser(request))));
            } else if (path.length == 1) {
                send(response, 200, service.detail(path[0], currentUser(request)));
            } else if (path.length == 2 && "edit".equals(path[1])) {
                send(response, 200, service.draft(path[0], requireUser(request)));
            } else if (path.length == 2 && "ranking".equals(path[1])) {
                send(response, 200, service.ranking(path[0], currentUser(request)));
            } else {
                throw notFound();
            }
        } catch (SQLException e) {
            throw databaseError(e);
        } catch (IOException e) {
            throw itunesError(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!"/api/sets".equals(request.getServletPath())) {
            throw notFound();
        }
        String[] path = path(request);
        var user = requireUser(request);
        if (path.length != 0) {
            actOnSet(path, user, request, response);
            return;
        }
        SetForm form = readBody(request, SetForm.class);
        try {
            send(response, 201, service.create(form, user));
        } catch (SQLException e) {
            throw databaseError(e);
        } catch (IOException e) {
            throw itunesError(e);
        }
    }

    private void actOnSet(String[] path, User user, HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            switch (path.length == 2 ? path[1] : "") {
                case "copy" -> send(response, 201, service.copy(path[0], user));
                case "report" -> {
                    service.report(path[0], readBody(request, SetService.ReportForm.class), user);
                    response.setStatus(204);
                }
                default -> throw notFound();
            }
        } catch (SQLException e) {
            throw databaseError(e);
        }
    }

    /** 좋아요 요청이면 처리하고 참을 돌려준다. */
    private boolean like(HttpServletRequest request, HttpServletResponse response, boolean liked) throws IOException {
        String[] path = path(request);
        if (path.length != 2 || !"like".equals(path[1])) {
            return false;
        }
        try {
            send(response, 200, service.like(path[0], liked, requireUser(request)));
        } catch (SQLException e) {
            throw databaseError(e);
        }
        return true;
    }

    @Override
    protected void doPut(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (like(request, response, true)) {
            return;
        }
        String code = onlyCode(request);
        var user = requireUser(request);
        SetForm form = readBody(request, SetForm.class);
        try {
            send(response, 200, service.save(code, form, user));
        } catch (SQLException e) {
            throw databaseError(e);
        } catch (IOException e) {
            throw itunesError(e);
        }
    }

    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (like(request, response, false)) {
            return;
        }
        String code = onlyCode(request);
        try {
            service.delete(code, requireUser(request));
            response.setStatus(204);
        } catch (SQLException e) {
            throw databaseError(e);
        }
    }

    private static String onlyCode(HttpServletRequest request) {
        String[] path = path(request);
        if (path.length != 1) {
            throw notFound();
        }
        return path[0];
    }
}
