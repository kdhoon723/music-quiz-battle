//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.Duration;
import java.util.List;
import java.util.Map;

import org.apache.tomcat.dbcp.dbcp2.BasicDataSource;

/** MySQL 연결 풀. 접속 정보가 없어도 서버는 켜지고, DB 를 쓰는 요청만 503 이 된다. */
public final class Database {

    private static volatile BasicDataSource pool;

    private Database() {
    }

    public static void open() throws IOException {
        Map<String, String> config = loadConfig();
        String url = config.getOrDefault("DB_URL", "");
        if (url.isEmpty()) {
            return;
        }
        BasicDataSource source = new BasicDataSource();
        source.setDriverClassName("com.mysql.cj.jdbc.Driver");
        // 풀은 Tomcat 쪽, 드라이버는 WEB-INF/lib 에 있어 클래스로더를 알려 줘야 찾는다
        source.setDriverClassLoader(Database.class.getClassLoader());
        source.setUrl(url);
        source.setUsername(config.getOrDefault("DB_USER", ""));
        source.setPassword(config.getOrDefault("DB_PASSWORD", ""));
        // MySQL 이 다른 시간대로 깔린 컴퓨터에서도 NOW() 가 화면과 같은 한국 시간이 되게 한다
        source.setConnectionInitSqls(List.of("SET time_zone = '+09:00'"));
        source.setMaxTotal(10);
        source.setMaxWait(Duration.ofSeconds(5));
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
            throw new SQLException("DB 접속 정보(eumjal.env)가 없습니다");
        }
        return source.getConnection();
    }

    private static Map<String, String> loadConfig() throws IOException {
        String path = System.getenv("EUMJAL_ENV");
        try (InputStream in = path != null && !path.isBlank()
                ? Files.newInputStream(Path.of(path))
                : Database.class.getResourceAsStream("/eumjal.env")) {
            return in == null ? Map.of() : EnvFile.parse(new String(in.readAllBytes(), StandardCharsets.UTF_8));
        }
    }
}
