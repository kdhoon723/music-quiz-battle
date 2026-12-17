//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

import java.io.IOException;
import java.sql.SQLException;

import com.mysql.cj.jdbc.AbandonedConnectionCleanupThread;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/** 서버가 켜질 때 연결 풀을 열고, 꺼질 때 닫는다. */
@WebListener
public class AppListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent event) {
        try {
            Database.open();
        } catch (IOException e) {
            throw new IllegalStateException("DB 접속 정보 파일을 읽지 못했습니다", e);
        }
        if (!Database.isConfigured()) {
            event.getServletContext().log("db.properties 가 없어 DB 없이 켭니다");
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent event) {
        try {
            Database.close();
        } catch (SQLException e) {
            event.getServletContext().log("연결 풀을 닫지 못했습니다", e);
        }
        // 이 스레드가 남으면 다시 배포할 때마다 메모리가 샌다
        AbandonedConnectionCleanupThread.checkedShutdown();
    }
}
