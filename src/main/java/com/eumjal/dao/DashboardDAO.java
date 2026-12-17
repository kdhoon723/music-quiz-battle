//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.SQLException;

/** 관리자 첫 화면의 숫자들. */
public class DashboardDAO {

    /** oldestReportDays 는 가장 오래 기다린 신고가 며칠 전 것인지. 새 신고가 없으면 null 이다. */
    public record Numbers(int roomsToday, int roomsYesterday, int gamesToday, int soloToday, int openReports,
            Integer oldestReportDays, int songsWithoutKorean, int songs) {
    }

    public Numbers numbers() throws SQLException {
        String sql = "SELECT (SELECT COUNT(*) FROM room WHERE created_at >= CURDATE()) AS rooms_today,"
                + " (SELECT COUNT(*) FROM room WHERE created_at >= CURDATE() - INTERVAL 1 DAY"
                + " AND created_at < CURDATE()) AS rooms_yesterday,"
                + " (SELECT COUNT(*) FROM game WHERE ended_at >= CURDATE()) AS games_today,"
                + " (SELECT COUNT(*) FROM game WHERE ended_at >= CURDATE() AND room_id IS NULL) AS solo_today,"
                + " (SELECT COUNT(*) FROM report WHERE status = 'OPEN') AS open_reports,"
                + " (SELECT DATEDIFF(CURDATE(), MIN(created_at)) FROM report WHERE status = 'OPEN') AS oldest,"
                + " (SELECT COUNT(*) FROM song) AS songs,"
                + " (SELECT COUNT(*) FROM song s WHERE NOT EXISTS (SELECT 1 FROM song_alias a WHERE a.song_id = s.id"
                + " AND a.alias REGEXP '[가-힣]')) AS without_korean";
        return Sql.list(sql, row -> {
            int days = row.getInt("oldest");
            Integer oldest = row.wasNull() ? null : days;
            return new Numbers(row.getInt("rooms_today"), row.getInt("rooms_yesterday"), row.getInt("games_today"),
                    row.getInt("solo_today"), row.getInt("open_reports"), oldest,
                    row.getInt("without_korean"), row.getInt("songs"));
        }).get(0);
    }
}
