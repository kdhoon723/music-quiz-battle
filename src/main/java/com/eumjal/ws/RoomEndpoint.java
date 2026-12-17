//20241476-김도훈-(2026-12-17)
package com.eumjal.ws;

import java.io.IOException;

import com.eumjal.game.RoomCode;
import com.google.gson.Gson;
import com.google.gson.JsonParseException;

import jakarta.websocket.CloseReason;
import jakarta.websocket.OnMessage;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.PathParam;
import jakarta.websocket.server.ServerEndpoint;

/**
 * 방 실시간 연결. 지금은 서버 시각 맞추기(TIME)만 답한다.
 * 브라우저는 이 값으로 시계 차이를 재고, 모두 같은 순간에 노래를 튼다.
 */
@ServerEndpoint("/ws/room/{code}")
public class RoomEndpoint {

    private static final Gson GSON = new Gson();

    private record Incoming(String type, long clientTime) {
    }

    private record TimeReply(String type, long clientTime, long serverTime) {
    }

    private record ErrorReply(String type, String message) {
    }

    @OnOpen
    public void open(Session session, @PathParam("code") String code) throws IOException {
        if (!RoomCode.isValid(code)) {
            session.close(new CloseReason(CloseReason.CloseCodes.CANNOT_ACCEPT, "방 코드가 잘못됐어요"));
        }
    }

    @OnMessage(maxMessageSize = 4096)
    public String message(String text) {
        long serverTime = System.currentTimeMillis();
        Incoming message;
        try {
            message = GSON.fromJson(text, Incoming.class);
        } catch (JsonParseException e) {
            message = null;
        }
        if (message != null && "TIME".equals(message.type())) {
            return GSON.toJson(new TimeReply("TIME", message.clientTime(), serverTime));
        }
        return GSON.toJson(new ErrorReply("ERROR", "모르는 메시지예요"));
    }
}
