//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.net.InetAddress;
import java.sql.SQLException;
import java.util.List;

import com.eumjal.model.BotProfile;
import com.eumjal.service.RoomService;
import com.eumjal.util.ApiException;
import com.eumjal.util.AppListener;
import com.eumjal.util.RateLimiter;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** 방 만들기(POST /api/rooms), 방 소개(GET /api/rooms/{코드}), 봇 목록(GET /api/bots). 손님도 쓸 수 있다. */
@WebServlet({ "/api/rooms", "/api/rooms/*", "/api/bots" })
public class RoomServlet extends ApiServlet {

    private static final long serialVersionUID = 1L;

    /** 한 주소에서 10분에 방 10개까지. 같은 와이파이의 친구들이 한 주소로 보이는 것을 생각해 넉넉히 둔다. */
    private final transient RateLimiter limiter = new RateLimiter(10, 10 * 60_000L);

    /** 실력과 대사는 보내지 않는다. */
    private record BotCard(long id, String name, String persona, String characterCode) {
        static BotCard of(BotProfile bot) {
            return new BotCard(bot.id(), bot.name(), bot.persona(), bot.characterCode());
        }
    }

    private record Bots(List<BotCard> bots) {
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if ("/api/bots".equals(request.getServletPath())) {
            try {
                send(response, 200, new Bots(AppListener.rooms().bots().stream().map(BotCard::of).toList()));
            } catch (SQLException e) {
                throw databaseError(e);
            }
            return;
        }
        String[] path = path(request);
        if (path.length != 1) {
            throw notFound();
        }
        send(response, 200, AppListener.rooms().find(path[0]).preview());
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!"/api/rooms".equals(request.getServletPath()) || path(request).length != 0) {
            throw notFound();
        }
        String address = request.getRemoteAddr();
        // 내 컴퓨터에서 개발하고 확인할 때는 세지 않는다
        if (!InetAddress.getByName(address).isLoopbackAddress() && !limiter.allow(address, System.currentTimeMillis())) {
            throw new ApiException(429, null, "방을 너무 많이 만들었어요. 10분 뒤에 다시 해 주세요");
        }
        RoomService.RoomForm form = readBody(request, RoomService.RoomForm.class);
        try {
            send(response, 201, AppListener.rooms().create(form, currentUser(request)));
        } catch (SQLException e) {
            throw databaseError(e);
        }
    }
}
