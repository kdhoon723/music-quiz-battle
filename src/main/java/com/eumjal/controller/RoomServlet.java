//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import com.eumjal.model.BotProfile;
import com.eumjal.service.RoomService;
import com.eumjal.util.AppListener;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** 방 만들기(POST /api/rooms), 방 소개(GET /api/rooms/{코드}), 봇 목록(GET /api/bots). 손님도 쓸 수 있다. */
@WebServlet({ "/api/rooms", "/api/rooms/*", "/api/bots" })
public class RoomServlet extends ApiServlet {

    private static final long serialVersionUID = 1L;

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
        RoomService.RoomForm form = readBody(request, RoomService.RoomForm.class);
        try {
            send(response, 201, AppListener.rooms().create(form, currentUser(request)));
        } catch (SQLException e) {
            throw databaseError(e);
        }
    }
}
