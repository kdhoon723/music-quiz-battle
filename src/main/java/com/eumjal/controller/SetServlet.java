//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.service.SetForm;
import com.eumjal.service.SetService;
import com.eumjal.util.ApiException;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * 세트와 곡 찾기.
 * GET /api/songs?q= , GET·POST /api/sets , GET·PUT·DELETE /api/sets/{코드} , GET /api/sets/{코드}/edit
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
        if (path(request).length != 0 || !"/api/sets".equals(request.getServletPath())) {
            throw notFound();
        }
        var user = requireUser(request);
        SetForm form = readBody(request, SetForm.class);
        try {
            send(response, 201, service.create(form, user));
        } catch (SQLException e) {
            throw databaseError(e);
        } catch (IOException e) {
            throw itunesError(e);
        }
    }

    @Override
    protected void doPut(HttpServletRequest request, HttpServletResponse response) throws IOException {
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

    private static int page(HttpServletRequest request) {
        String page = request.getParameter("page");
        return page != null && page.matches("\\d{1,4}") ? Integer.parseInt(page) : 0;
    }
}
