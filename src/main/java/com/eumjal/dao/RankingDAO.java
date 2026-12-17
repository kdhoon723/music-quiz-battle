//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.eumjal.model.Ranking;
import com.eumjal.util.Database;

/** 세트별 혼자 연습 순위. 회원마다 가장 높은 점수 하나로 겨룬다. */
public class RankingDAO {

    private static final int TOP = 10;

    /** 같은 곡 수로 한 판끼리만 견준다. userId 가 null 이면 내 순위는 없다. */
    public Ranking solo(long setId, int songCount, Long userId) throws SQLException {
        String sql = "WITH best AS (SELECT p.user_id, MAX(p.total_score) AS score FROM game g"
                + " JOIN game_player p ON p.game_id = g.id JOIN users u ON u.id = p.user_id"
                + " WHERE g.set_id = ? AND g.room_id IS NULL AND g.song_count = ? AND p.total_score > 0"
                + " AND u.status = 'ACTIVE' GROUP BY p.user_id),"
                + " ranked AS (SELECT user_id, score, RANK() OVER (ORDER BY score DESC) AS place FROM best)"
                + " SELECT r.user_id, r.score, r.place, u.nickname, u.character_code FROM ranked r"
                + " JOIN users u ON u.id = r.user_id WHERE r.place <= ? OR r.user_id = ? ORDER BY r.place, r.user_id";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, setId);
            statement.setInt(2, songCount);
            statement.setInt(3, TOP);
            statement.setObject(4, userId);
            List<Ranking.Row> top = new ArrayList<>();
            Ranking.Row mine = null;
            try (ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    boolean me = userId != null && row.getLong("user_id") == userId;
                    Ranking.Row found = new Ranking.Row(row.getInt("place"), row.getString("nickname"),
                            row.getString("character_code"), row.getInt("score"), me);
                    if (me) {
                        mine = found;
                    }
                    if (top.size() < TOP) {
                        top.add(found);
                    }
                }
            }
            return new Ranking(songCount, top, mine);
        }
    }
}
