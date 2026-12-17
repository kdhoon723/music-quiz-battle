//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

import java.io.IOException;
import java.sql.SQLException;

import com.eumjal.service.RoomService;
import com.eumjal.solo.SoloService;
import com.mysql.cj.jdbc.AbandonedConnectionCleanupThread;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/** 서버가 켜질 때 연결 풀을 열고, 꺼질 때 닫는다. */
@WebListener
public class AppListener implements ServletContextListener {

    private static volatile RoomService rooms;
    private static volatile SoloService solo;

    /** 서블릿과 웹소켓이 같은 방 목록을 본다. 컨테이너가 객체를 만들기 때문에 여기서 꺼내 쓴다. */
    public static RoomService rooms() {
        return rooms;
    }

    public static SoloService solo() {
        return solo;
    }

    @Override
    public void contextInitialized(ServletContextEvent event) {
        // web.xml 에 쓰면 이클립스가 태그를 몰라 프로젝트를 펼칠 때 오류 창을 띄운다
        event.getServletContext().setRequestCharacterEncoding("UTF-8");
        event.getServletContext().setResponseCharacterEncoding("UTF-8");
        try {
            Database.open();
        } catch (IOException e) {
            throw new IllegalStateException("DB 접속 정보 파일을 읽지 못했습니다", e);
        }
        if (!Database.isConfigured()) {
            event.getServletContext().log("eumjal.env 가 없어 DB 없이 켭니다");
        }
        rooms = new RoomService();
        rooms.open();
        solo = new SoloService(rooms);
    }

    @Override
    public void contextDestroyed(ServletContextEvent event) {
        rooms.shutdown();
        try {
            Database.close();
        } catch (SQLException e) {
            event.getServletContext().log("연결 풀을 닫지 못했습니다", e);
        }
        // 이 스레드가 남으면 다시 배포할 때마다 메모리가 샌다
        AbandonedConnectionCleanupThread.checkedShutdown();
    }
}
