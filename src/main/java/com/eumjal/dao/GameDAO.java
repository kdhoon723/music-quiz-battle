//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeMap;
import java.util.stream.IntStream;

import com.eumjal.game.Stage;
import com.eumjal.room.GameRecord;
import com.eumjal.room.RoomSettings.AnswerMode;
import com.eumjal.util.Database;

/** 끝난 판을 한 트랜잭션으로 저장하고, 곡 난이도와 실력 점수를 함께 고친다. */
public class GameDAO {

    private static final int MIN_PLAYS = 5;

    public long save(GameRecord record) throws SQLException {
        try (Connection connection = Database.getConnection()) {
            connection.setAutoCommit(false);
            try {
                // 외래 키가 있는 줄을 넣으면 MySQL 이 세트와 회원 줄을 읽기로 잠근다. 두 판이 그 상태에서 같은 줄을 고치려 하면
                // 서로를 기다리다 실패하므로, 고칠 줄을 먼저 고쳐 잠그고 나서 기록을 넣는다
                try (PreparedStatement statement = connection
                        .prepareStatement("UPDATE quiz_set SET play_count = play_count + 1,"
                                + " updated_at = updated_at WHERE id = ?")) {
                    statement.setLong(1, record.setId());
                    statement.executeUpdate();
                }
                updateSkill(connection, record);
                long gameId = insertGame(connection, record);
                List<Long> players = insertPlayers(connection, gameId, record);
                List<Long> rounds = insertRounds(connection, gameId, record);
                insertAnswers(connection, rounds, players, record);
                insertChats(connection, gameId, players, record);
                if (record.settings().answerMode() == AnswerMode.TEXT) {
                    updateStats(connection, record);
                }
                if (record.roomId() != null) {
                    try (PreparedStatement statement = connection.prepareStatement(
                            "UPDATE room SET status = 'WAITING' WHERE id = ? AND status = 'PLAYING'")) {
                        statement.setLong(1, record.roomId());
                        statement.executeUpdate();
                    }
                }
                connection.commit();
                return gameId;
            } catch (SQLException | RuntimeException e) {
                connection.rollback();
                throw e;
            }
        }
    }

    private static long insertGame(Connection connection, GameRecord record) throws SQLException {
        String sql = "INSERT INTO game (room_id, set_id, rematch_of, song_count, stage_mode, answer_mode, share_code,"
                + " started_at, ended_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            statement.setObject(1, record.roomId());
            statement.setLong(2, record.setId());
            statement.setObject(3, record.rematchOf());
            statement.setInt(4, record.rounds().size());
            statement.setString(5, record.settings().stageMode().name());
            statement.setString(6, record.settings().answerMode().name());
            statement.setString(7, record.shareCode());
            statement.setTimestamp(8, new Timestamp(record.startedAt()));
            statement.setTimestamp(9, new Timestamp(record.endedAt()));
            statement.executeUpdate();
            return keys(statement).get(0);
        }
    }

    private static List<Long> insertPlayers(Connection connection, long gameId, GameRecord record)
            throws SQLException {
        String sql = "INSERT INTO game_player (game_id, player_type, user_id, bot_id, nickname, character_code,"
                + " total_score, correct_count, rank_no, skill_delta) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        List<Long> ids = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            for (GameRecord.Player player : record.players()) {
                statement.setLong(1, gameId);
                statement.setString(2, player.type().name());
                statement.setObject(3, player.userId());
                statement.setObject(4, player.botId());
                statement.setString(5, player.nickname());
                statement.setString(6, player.characterCode());
                statement.setInt(7, player.score());
                statement.setInt(8, player.correctCount());
                statement.setInt(9, player.rank());
                statement.setInt(10, player.skillDelta());
                statement.executeUpdate();
                ids.addAll(keys(statement));
            }
        }
        return ids;
    }

    private static List<Long> insertRounds(Connection connection, long gameId, GameRecord record)
            throws SQLException {
        List<Long> ids = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(
                "INSERT INTO game_round (game_id, round_no, song_id, start_ms) VALUES (?, ?, ?, ?)",
                Statement.RETURN_GENERATED_KEYS)) {
            for (int i = 0; i < record.rounds().size(); i++) {
                statement.setLong(1, gameId);
                statement.setInt(2, i + 1);
                statement.setLong(3, record.rounds().get(i).songId());
                statement.setInt(4, record.rounds().get(i).startMs());
                statement.executeUpdate();
                ids.addAll(keys(statement));
            }
        }
        return ids;
    }

    private static void insertAnswers(Connection connection, List<Long> rounds, List<Long> players,
            GameRecord record) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement("INSERT INTO answer_log (round_id, player_id,"
                + " stage_sec, input_text, is_correct, elapsed_ms, score) VALUES (?, ?, ?, ?, ?, ?, ?)")) {
            for (GameRecord.Answer answer : record.answers()) {
                statement.setLong(1, rounds.get(answer.round()));
                statement.setLong(2, players.get(answer.player()));
                statement.setInt(3, answer.stage().getSeconds());
                statement.setString(4, answer.text());
                statement.setBoolean(5, answer.correct());
                statement.setInt(6, answer.elapsedMs());
                statement.setInt(7, answer.score());
                statement.addBatch();
            }
            statement.executeBatch();
        }
    }

    private static void insertChats(Connection connection, long gameId, List<Long> players, GameRecord record)
            throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement("INSERT INTO chat_message (game_id, player_id,"
                + " round_no, kind, content, sent_at) VALUES (?, ?, ?, ?, ?, ?)")) {
            for (GameRecord.Chat chat : record.chats()) {
                statement.setLong(1, gameId);
                statement.setLong(2, players.get(chat.player()));
                statement.setInt(3, chat.round());
                statement.setString(4, chat.kind().name());
                statement.setString(5, chat.content());
                statement.setTimestamp(6, new Timestamp(chat.sentAt()));
                statement.addBatch();
            }
            statement.executeBatch();
        }
    }

    private static void updateSkill(Connection connection, GameRecord record) throws SQLException {
        try (PreparedStatement statement = connection
                .prepareStatement("UPDATE users SET skill_score = GREATEST(0, skill_score + ?) WHERE id = ?")) {
            for (GameRecord.Player player : record.players().stream()
                    .filter(player -> player.userId() != null && player.skillDelta() != 0)
                    .sorted((a, b) -> Long.compare(a.userId(), b.userId())).toList()) {
                statement.setInt(1, player.skillDelta());
                statement.setLong(2, player.userId());
                statement.executeUpdate();
            }
        }
    }

    /** 봇의 답은 빼고 센다. 들은 사람이 5명이 될 때까지는 보통으로 둔다. */
    private static void updateStats(Connection connection, GameRecord record) throws SQLException {
        // MySQL 은 SET 을 왼쪽부터 계산하므로 difficulty 는 방금 더한 값을 본다
        String sql = "UPDATE song_stat SET plays = plays + ?, correct_1s = correct_1s + ?, correct_2s = correct_2s + ?,"
                + " correct_4s = correct_4s + ?, difficulty = CASE WHEN plays < " + MIN_PLAYS + " THEN 'NORMAL'"
                + " WHEN correct_1s >= plays * 0.7 THEN 'EASY' WHEN correct_1s < plays * 0.3 THEN 'HARD'"
                + " ELSE 'NORMAL' END WHERE song_id = ?";
        // 여러 방이 동시에 저장해도 서로를 기다리다 멈추지 않게 곡 번호 순서로 고친다
        TreeMap<Long, Integer> order = new TreeMap<>();
        IntStream.range(0, record.rounds().size()).forEach(i -> order.put(record.rounds().get(i).songId(), i));
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            for (int round : order.values()) {
                statement.setInt(1, Math.max(record.rounds().get(round).people(), countPeople(record, round, null)));
                statement.setInt(2, countPeople(record, round, Stage.ONE));
                statement.setInt(3, countPeople(record, round, Stage.TWO));
                statement.setInt(4, countPeople(record, round, Stage.FOUR));
                statement.setLong(5, record.rounds().get(round).songId());
                statement.executeUpdate();
            }
        }
    }

    /** 그 문제를 맞힌 사람 수. stage 가 null 이면 단계를 가리지 않는다. */
    private static int countPeople(GameRecord record, int round, Stage stage) {
        return (int) record.answers().stream()
                .filter(answer -> answer.round() == round && answer.correct()
                        && (stage == null || answer.stage() == stage)
                        && record.players().get(answer.player()).type() != GameRecord.PlayerType.BOT)
                .count();
    }

    private static List<Long> keys(PreparedStatement statement) throws SQLException {
        List<Long> ids = new ArrayList<>();
        try (ResultSet keys = statement.getGeneratedKeys()) {
            while (keys.next()) {
                ids.add(keys.getLong(1));
            }
        }
        return ids;
    }
}
