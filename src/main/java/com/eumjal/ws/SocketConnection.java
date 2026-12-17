//20241476-김도훈-(2026-12-17)
package com.eumjal.ws;

import java.io.IOException;
import java.util.ArrayDeque;
import java.util.Deque;

import com.eumjal.room.Connection;

import jakarta.websocket.CloseReason;
import jakarta.websocket.SendResult;
import jakarta.websocket.Session;

/**
 * 웹소켓 하나에 차례대로 보낸다. 앞 메시지가 나가기 전에 또 보내면 Tomcat 이 오류를 내고,
 * 기다리면 느린 휴대폰 한 대가 방 전체를 멈춘다. 그래서 줄을 세워 두고 하나씩 보낸다.
 */
final class SocketConnection implements Connection {

    private static final int MAX_WAITING = 300;

    private final Session session;
    private final Deque<String> waiting = new ArrayDeque<>();
    private boolean sending;
    private String closeReason;

    SocketConnection(Session session) {
        this.session = session;
    }

    @Override
    public void send(String json) {
        synchronized (waiting) {
            if (closeReason != null) {
                return;
            }
            waiting.add(json);
            if (waiting.size() > MAX_WAITING) {
                waiting.clear();
                closeReason = "연결이 너무 느려요";
            }
            if (sending) {
                return;
            }
            sending = true;
        }
        sendNext();
    }

    /** 남은 메시지를 다 보낸 뒤 닫는다. */
    @Override
    public void close(String reason) {
        synchronized (waiting) {
            if (closeReason == null) {
                closeReason = reason;
            }
            if (sending) {
                return;
            }
            sending = true;
        }
        sendNext();
    }

    private void sendNext() {
        String next;
        synchronized (waiting) {
            next = waiting.poll();
            if (next == null && closeReason == null) {
                sending = false;
                return;
            }
        }
        if (next == null) {
            closeNow(closeReason);
            return;
        }
        try {
            session.getAsyncRemote().sendText(next, this::sent);
        } catch (IllegalStateException | IllegalArgumentException e) {
            closeNow("보내지 못함");
        }
    }

    private void sent(SendResult result) {
        if (result.isOK()) {
            sendNext();
        } else {
            closeNow("보내지 못함");
        }
    }

    private void closeNow(String reason) {
        try {
            session.close(new CloseReason(CloseReason.CloseCodes.NORMAL_CLOSURE, reason));
        } catch (IOException | IllegalStateException e) {
            // 상대가 먼저 끊은 경우다. 자리는 @OnClose 가 정리한다
        }
    }
}
