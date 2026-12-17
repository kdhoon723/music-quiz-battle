//20241476-김도훈-(2026-12-17)
package com.eumjal.ws;

import com.eumjal.controller.AuthServlet;

import jakarta.servlet.http.HttpSession;
import jakarta.websocket.HandshakeResponse;
import jakarta.websocket.server.HandshakeRequest;
import jakarta.websocket.server.ServerEndpointConfig;

/** 로그인한 회원 정보를 웹소켓으로 넘긴다. 연결이 시작될 때만 쿠키를 볼 수 있다. */
public class LoginConfigurator extends ServerEndpointConfig.Configurator {

    @Override
    public void modifyHandshake(ServerEndpointConfig config, HandshakeRequest request, HandshakeResponse response) {
        Object user = request.getHttpSession() instanceof HttpSession session
                ? session.getAttribute(AuthServlet.LOGIN_USER)
                : null;
        if (user != null) {
            config.getUserProperties().put(AuthServlet.LOGIN_USER, user);
        }
    }
}
