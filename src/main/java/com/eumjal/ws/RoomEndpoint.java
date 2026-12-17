//20241476-김도훈-(2026-12-17)
package com.eumjal.ws;

import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.eumjal.controller.AuthServlet;
import com.eumjal.model.User;
import com.eumjal.room.ClientMessage;
import com.eumjal.room.Room;
import com.eumjal.service.RoomService;
import com.eumjal.util.ApiException;
import com.eumjal.util.AppListener;
import com.eumjal.util.Json;
import com.google.gson.JsonParseException;

import jakarta.websocket.CloseReason;
import jakarta.websocket.OnClose;
import jakarta.websocket.OnError;
import jakarta.websocket.OnMessage;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.PathParam;
import jakarta.websocket.server.ServerEndpoint;

/**
 * 방 실시간 연결. 메시지를 읽어 Room 에 넘기는 일만 한다. 연결마다 이 객체가 하나씩 생긴다.
 * 브라우저는 20초마다 TIME 을 보내 시계를 맞추고 연결을 살려 둔다.
 */
@ServerEndpoint(value = "/ws/room/{code}", configurator = LoginConfigurator.class)
public class RoomEndpoint {

    private static final Logger LOG = Logger.getLogger(RoomEndpoint.class.getName());
    private static final long IDLE_MS = 90_000;
    private static final long SEND_TIMEOUT_MS = 10_000;

    private record TimeReply(String type, Long clientTime, long serverTime) {
    }

    private record ErrorReply(String type, String message, String field) {
    }

    private SocketConnection connection;
    private RoomService service;
    private String code;
    private User user;
    private Room room;
    private int seatId;

    @OnOpen
    public void open(Session session, @PathParam("code") String roomCode) {
        session.setMaxIdleTimeout(IDLE_MS);
        session.getAsyncRemote().setSendTimeout(SEND_TIMEOUT_MS);
        connection = new SocketConnection(session);
        service = AppListener.rooms();
        code = roomCode;
        user = (User) session.getUserProperties().get(AuthServlet.LOGIN_USER);
    }

    @OnMessage(maxMessageSize = 4096)
    public void message(String text) {
        long serverTime = System.currentTimeMillis();
        try {
            ClientMessage message = Json.GSON.fromJson(text, ClientMessage.class);
            if (message == null || message.type() == null) {
                throw new ApiException(400, null, "보낸 내용을 읽을 수 없어요");
            }
            if ("TIME".equals(message.type())) {
                reply(new TimeReply("TIME", message.clientTime(), serverTime));
            } else if ("JOIN".equals(message.type())) {
                join(message);
            } else if (room == null) {
                throw new ApiException(409, null, "먼저 방에 들어와 주세요");
            } else {
                dispatch(message);
            }
        } catch (JsonParseException e) {
            reply(new ErrorReply("ERROR", "보낸 내용을 읽을 수 없어요", null));
        } catch (ApiException e) {
            reply(new ErrorReply("ERROR", e.getMessage(), e.getField()));
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "DB 오류", e);
            reply(new ErrorReply("ERROR", "지금은 저장된 정보를 불러올 수 없어요", null));
        }
    }

    private void join(ClientMessage message) {
        if (room != null) {
            throw new ApiException(409, null, "이미 들어와 있어요");
        }
        Room found = service.find(code);
        seatId = found.join(connection, message.token(), message.nickname(), message.characterCode(), user);
        room = found;
    }

    /** 세트와 봇은 DB 에서 먼저 읽고 방에 넘긴다. 방은 DB 를 기다리지 않는다. */
    private void dispatch(ClientMessage message) throws SQLException {
        switch (message.type()) {
            case "SET" -> room.changeSet(seatId, service.loadSet(message.setCode()));
            case "BOT_ADD" -> room.addBot(seatId, service.findBot(message.botId()));
            default -> room.handle(seatId, message);
        }
    }

    private void reply(Object message) {
        connection.send(Json.GSON.toJson(message));
    }

    @OnClose
    public void close(CloseReason reason) {
        if (room != null) {
            // 방이 메시지를 보내던 중에 끊기면 같은 스레드에서 불린다. 방 처리 중간에 끼어들지 않게 따로 넘긴다
            service.run(() -> room.disconnect(seatId, connection));
        }
    }

    /** 휴대폰이 갑자기 끊기면 여기로 온다. 뒤이어 @OnClose 가 불린다. */
    @OnError
    public void error(Throwable error) {
        LOG.log(Level.FINE, "연결 오류", error);
    }
}
