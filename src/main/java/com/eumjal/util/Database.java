//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Properties;

import org.apache.tomcat.dbcp.dbcp2.BasicDataSource;

/** MySQL 연결 풀. 접속 정보가 없어도 서버는 켜지고, DB 를 쓰는 요청만 503 이 된다. */
public final class Database {

    private static volatile BasicDataSource pool;

    private Database() {
    }

    public static void open() throws IOException {
        Properties config = loadConfig();
        String url = config.getProperty("url", "").trim();
        if (url.isEmpty()) {
            return;
        }
        BasicDataSource source = new BasicDataSource();
        source.setDriverClassName("com.mysql.cj.jdbc.Driver");
        // 풀은 Tomcat 쪽, 드라이버는 WEB-INF/lib 에 있어 클래스로더를 알려 줘야 찾는다
        source.setDriverClassLoader(Database.class.getClassLoader());
        source.setUrl(url);
        source.setUsername(config.getProperty("user", ""));
        source.setPassword(config.getProperty("password", ""));
        source.setMaxTotal(10);
        source.setMaxWait(java.time.Duration.ofSeconds(5));
        source.setValidationQuery("SELECT 1");
        source.setTestOnBorrow(true);
        pool = source;
    }

    public static void close() throws SQLException {
        BasicDataSource source = pool;
        pool = null;
        if (source != null) {
            source.close();
        }
    }

    public static boolean isConfigured() {
        return pool != null;
    }

    public static Connection getConnection() throws SQLException {
        BasicDataSource source = pool;
        if (source == null) {
            throw new SQLException("DB 접속 정보(db.properties)가 없습니다");
        }
        return source.getConnection();
    }

    private static Properties loadConfig() throws IOException {
        Properties config = new Properties();
        String path = System.getenv("EUMJAL_DB_CONFIG");
        try (InputStream in = path != null && !path.isBlank()
                ? Files.newInputStream(Path.of(path))
                : Database.class.getResourceAsStream("/db.properties")) {
            if (in != null) {
                config.load(in);
            }
        }
        return config;
    }
}
