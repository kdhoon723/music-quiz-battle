//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.net.InetAddress;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;

import com.eumjal.model.User;
import com.eumjal.service.AuthService;
import com.eumjal.util.ApiException;
import com.eumjal.util.Json;
import com.eumjal.util.RateLimiter;
import com.google.gson.JsonParseException;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/** JSON API 의 공통 부분. 본문 읽기, 응답 쓰기, 오류를 한 모양으로 바꾸는 일을 맡는다. */
public abstract class ApiServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final int MAX_BODY = 64 * 1024;

    private final transient AuthService auth = new AuthService();

    private record ErrorBody(String message, String field) {
    }

    @Override
    protected void service(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setHeader("Cache-Control", "no-store");
        try {
            super.service(request, response);
        } catch (ApiException e) {
            send(response, e.getStatus(), new ErrorBody(e.getMessage(), e.getField()));
        }
    }

    protected final void send(HttpServletResponse response, int status, Object body) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json");
        response.getWriter().write(Json.GSON.toJson(body));
    }

    protected final <T> T readBody(HttpServletRequest request, Class<T> type) throws IOException {
        String contentType = request.getContentType();
        if (contentType == null || !contentType.startsWith("application/json")) {
            throw new ApiException(415, null, "JSON 으로 보내 주세요");
        }
        byte[] bytes = request.getInputStream().readNBytes(MAX_BODY + 1);
        if (bytes.length > MAX_BODY) {
            throw new ApiException(413, null, "보낸 내용이 너무 큽니다");
        }
        try {
            T body = Json.GSON.fromJson(new String(bytes, StandardCharsets.UTF_8), type);
            if (body != null) {
                return body;
            }
        } catch (JsonParseException e) {
            log("JSON 을 읽지 못함: " + e.getMessage());
        }
        throw new ApiException(400, null, "보낸 내용을 읽을 수 없습니다");
    }

    protected static User currentUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        return session == null ? null : (User) session.getAttribute(AuthServlet.LOGIN_USER);
    }

    /** 로그인한 회원. 로그인한 뒤에 정지된 계정도 바로 막히도록 DB 에서 다시 읽는다. */
    protected final User requireUser(HttpServletRequest request) {
        User user = currentUser(request);
        if (user == null) {
            throw new ApiException(401, null, "로그인해 주세요");
        }
        try {
            return auth.reload(user).orElseThrow(() -> {
                request.getSession().invalidate();
                return new ApiException(403, null, "이용이 정지된 계정이에요");
            });
        } catch (SQLException e) {
            throw databaseError(e);
        }
    }

    /** 한 주소에서 너무 자주 하면 막는다. 내 컴퓨터에서 개발하고 확인할 때는 세지 않는다. */
    protected static void checkLimit(HttpServletRequest request, RateLimiter limiter, String message)
            throws IOException {
        String address = request.getRemoteAddr();
        if (!InetAddress.getByName(address).isLoopbackAddress() && !limiter.allow(address, System.currentTimeMillis())) {
            throw new ApiException(429, null, message);
        }
    }

    /** 서블릿 주소 뒤에 붙은 부분을 나눈다. 없으면 빈 배열이다. */
    protected static String[] path(HttpServletRequest request) {
        String info = request.getPathInfo();
        return info == null || "/".equals(info) ? new String[0] : info.substring(1).split("/", -1);
    }

    /** 목록의 쪽 번호. 없거나 이상하면 첫 쪽이다. */
    protected static int page(HttpServletRequest request) {
        String page = request.getParameter("page");
        return page != null && page.matches("\\d{1,4}") ? Integer.parseInt(page) : 0;
    }

    protected static ApiException notFound() {
        return new ApiException(404, null, "없는 주소예요");
    }

    protected final ApiException itunesError(IOException e) {
        log("iTunes 오류", e);
        return new ApiException(502, null, "지금은 노래를 찾을 수 없어요. 잠시 뒤 다시 해 주세요");
    }

    protected final ApiException databaseError(SQLException e) {
        log("DB 오류", e);
        return new ApiException(503, null, "지금은 저장된 정보를 불러올 수 없어요. 잠시 뒤 다시 해 주세요");
    }
}
