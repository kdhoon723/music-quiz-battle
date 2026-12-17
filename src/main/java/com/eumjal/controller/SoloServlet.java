//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.solo.SoloService;
import com.eumjal.util.AppListener;
import com.eumjal.util.RateLimiter;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * 혼자 연습. 손님도 할 수 있다. 시작할 때 받은 번호를 아는 사람만 이어서 할 수 있다.
 * POST /api/solo , GET /api/solo/{번호} , POST /api/solo/{번호}/{listen·answer·reveal·next}
 */
@WebServlet({ "/api/solo", "/api/solo/*" })
public class SoloServlet extends ApiServlet {

    private static final long serialVersionUID = 1L;

    private final transient RateLimiter limiter = new RateLimiter(40, 10 * 60_000L);

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String[] path = path(request);
        if (path.length != 1) {
            throw notFound();
        }
        send(response, 200, AppListener.solo().look(path[0]));
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String[] path = path(request);
        if (path.length == 2) {
            send(response, 200,
                    AppListener.solo().act(path[0], path[1], readBody(request, SoloService.Action.class)));
            return;
        }
        if (path.length != 0) {
            throw notFound();
        }
        checkLimit(request, limiter, "연습을 너무 많이 시작했어요. 10분 뒤에 다시 해 주세요");
        try {
            send(response, 201,
                    AppListener.solo().start(readBody(request, SoloService.SoloForm.class), currentUser(request)));
        } catch (SQLException e) {
            throw databaseError(e);
        }
    }
}
