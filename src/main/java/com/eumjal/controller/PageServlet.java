//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;

import com.eumjal.room.Room;
import com.eumjal.util.ApiException;
import com.eumjal.util.AppListener;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * React 시작 페이지를 내준다. 카톡은 JavaScript 를 실행하지 않으므로
 * 방 링크의 미리보기(og 태그)는 JSP 가 채워야 한다.
 */
@WebServlet({ "", "/r/*", "/rooms/new" })
public class PageServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if ("/r".equals(request.getServletPath()) && request.getPathInfo() != null) {
            try {
                Room.Preview room = AppListener.rooms().find(request.getPathInfo().substring(1)).preview();
                request.setAttribute("ogTitle", room.hostNickname() + "님이 같이 하재요");
                request.setAttribute("ogDescription", room.setTitle() + " · " + room.songCount() + "곡 · 1초 듣고 맞혀 봐");
                request.setAttribute("ogImage", room.covers().get(0));
            } catch (ApiException e) {
                // 끝난 방이다. 기본 미리보기를 쓰고, 안내는 React 화면이 한다
            }
        }
        response.setHeader("Cache-Control", "no-cache");
        request.setAttribute("version", getServletContext().getResource("/app/app.js").openConnection().getLastModified());
        request.getRequestDispatcher("/WEB-INF/views/app.jsp").forward(request, response);
    }
}
