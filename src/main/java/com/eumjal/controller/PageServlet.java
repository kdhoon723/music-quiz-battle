//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.model.SetCard;
import com.eumjal.room.Room;
import com.eumjal.service.SetService;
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
@WebServlet({ "", "/r/*", "/rooms/new", "/sets/*", "/solo/*", "/login", "/signup", "/me" })
public class PageServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final transient SetService sets = new SetService();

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
        if ("/sets".equals(request.getServletPath()) && request.getPathInfo() != null) {
            try {
                SetCard set = sets.detail(request.getPathInfo().substring(1), null).card();
                request.setAttribute("ogTitle", set.title());
                request.setAttribute("ogDescription",
                        set.ownerNickname() + "님이 만든 세트 · " + set.songCount() + "곡 · 1초 듣고 맞혀 봐");
                request.setAttribute("ogImage", set.covers().isEmpty() ? null : set.covers().get(0));
            } catch (ApiException e) {
                // 없는 세트이거나 고치는 화면이다
            } catch (SQLException e) {
                log("세트 미리보기를 만들지 못함", e);
            }
        }
        request.setAttribute("ogUrl", publicUrl(request));
        response.setHeader("Cache-Control", "no-cache");
        request.setAttribute("version", getServletContext().getResource("/app/app.js").openConnection().getLastModified());
        request.getRequestDispatcher("/WEB-INF/views/app.jsp").forward(request, response);
    }

    /** 밖에서 보이는 이 페이지 주소. 운영에서는 터널이 https 를 풀어 http 로 넘기므로 터널이 알려 준 값을 쓴다. */
    private static String publicUrl(HttpServletRequest request) {
        String url = request.getRequestURL().toString();
        return "https".equalsIgnoreCase(request.getHeader("X-Forwarded-Proto")) ? url.replaceFirst("^http:", "https:") : url;
    }
}
