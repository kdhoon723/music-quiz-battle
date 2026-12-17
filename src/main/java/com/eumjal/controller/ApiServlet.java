//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.util.ApiException;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonParseException;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/** JSON API 의 공통 부분. 본문 읽기, 응답 쓰기, 오류를 한 모양으로 바꾸는 일을 맡는다. */
public abstract class ApiServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final int MAX_BODY = 64 * 1024;
    private static final Gson GSON = new GsonBuilder().serializeNulls().create();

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
        response.getWriter().write(GSON.toJson(body));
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
            T body = GSON.fromJson(new String(bytes, java.nio.charset.StandardCharsets.UTF_8), type);
            if (body != null) {
                return body;
            }
        } catch (JsonParseException e) {
            log("JSON 을 읽지 못함: " + e.getMessage());
        }
        throw new ApiException(400, null, "보낸 내용을 읽을 수 없습니다");
    }

    protected final ApiException databaseError(SQLException e) {
        log("DB 오류", e);
        return new ApiException(503, null, "지금은 저장된 정보를 불러올 수 없어요. 잠시 뒤 다시 해 주세요");
    }
}
