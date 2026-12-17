//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import com.eumjal.model.MyStats;
import com.eumjal.model.PastGame;
import com.eumjal.util.Database;

/** 회원 한 명의 지난 기록을 읽는다. */
public class HistoryDAO {

    private static final int RECENT = 10;

    public MyStats stats(long userId) throws SQLException {
        try (Connection connection = Database.getConnection()) {
            int games;
            int wins;
            int correct;
            int songs;
            try (PreparedStatement statement = connection.prepareStatement("SELECT COUNT(*),"
                    + " SUM(g.room_id IS NOT NULL AND p.rank_no = 1 AND p.total_score > 0), SUM(p.correct_count),"
                    + " SUM(g.song_count) FROM game_player p JOIN game g ON g.id = p.game_id WHERE p.user_id = ?")) {
                statement.setLong(1, userId);
                try (ResultSet row = statement.executeQuery()) {
                    row.next();
                    games = row.getInt(1);
                    wins = row.getInt(2);
                    correct = row.getInt(3);
                    songs = row.getInt(4);
                }
            }
            Map<Integer, Integer> stages = new TreeMap<>();
            Integer fastest = null;
            try (PreparedStatement statement = connection.prepareStatement("SELECT a.stage_sec, COUNT(*),"
                    + " MIN(a.elapsed_ms) FROM answer_log a JOIN game_player p ON p.id = a.player_id"
                    + " WHERE p.user_id = ? AND a.is_correct GROUP BY a.stage_sec ORDER BY a.stage_sec")) {
                statement.setLong(1, userId);
                try (ResultSet row = statement.executeQuery()) {
                    while (row.next()) {
                        stages.put(row.getInt(1), row.getInt(2));
                        if (fastest == null) {
                            fastest = row.getInt(3);
                        }
                    }
                }
            }
            List<Integer> deltas = new ArrayList<>();
            try (PreparedStatement statement = connection.prepareStatement(
                    "SELECT skill_delta FROM game_player WHERE user_id = ? ORDER BY game_id DESC LIMIT " + RECENT)) {
                statement.setLong(1, userId);
                try (ResultSet row = statement.executeQuery()) {
                    while (row.next()) {
                        deltas.add(row.getInt(1));
                    }
                }
            }
            return new MyStats(games, wins, correct, songs, fastest, stages, deltas);
        }
    }

    public List<PastGame> games(long userId, int limit, int offset) throws SQLException {
        String sql = "SELECT g.id, g.room_id, g.song_count, g.ended_at, p.id AS player_id, p.rank_no, p.total_score,"
                + " p.correct_count, q.id AS set_id, q.title, IF(q.status = 'ACTIVE', q.share_code, NULL) AS set_code"
                + " FROM game_player p JOIN game g ON g.id = p.game_id JOIN quiz_set q ON q.id = g.set_id"
                + " WHERE p.user_id = ? ORDER BY p.game_id DESC LIMIT ? OFFSET ?";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, userId);
            statement.setInt(2, limit);
            statement.setInt(3, offset);
            List<PastGame> games = new ArrayList<>();
            try (ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    games.add(new PastGame(row.getString("set_code"), row.getString("title"),
                            SetDAO.loadCovers(connection, row.getLong("set_id")),
                            row.getTimestamp("ended_at").getTime(), row.getObject("room_id") == null,
                            row.getInt("rank_no"), row.getInt("total_score"), row.getInt("correct_count"),
                            row.getInt("song_count"), others(connection, row.getLong("id"), row.getLong("player_id"))));
                }
            }
            return games;
        }
    }

    private static List<String> others(Connection connection, long gameId, long playerId) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(
                "SELECT nickname FROM game_player WHERE game_id = ? AND id <> ? ORDER BY player_type, rank_no")) {
            statement.setLong(1, gameId);
            statement.setLong(2, playerId);
            List<String> names = new ArrayList<>();
            try (ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    names.add(row.getString(1));
                }
            }
            return names;
        }
    }
}
