//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Statement;
import java.util.OptionalLong;

import com.eumjal.room.RoomSettings;
import com.eumjal.util.Database;

/** room 테이블을 읽고 쓴다. */
public class RoomDAO {

    /** 열린 방끼리 코드가 겹치면 빈 값을 돌려준다. */
    public OptionalLong insert(String code, Long hostUserId, String hostNickname, long setId, RoomSettings settings)
            throws SQLException {
        String sql = "INSERT INTO room (code, host_user_id, host_nickname, set_id, song_count, stage_mode, answer_mode,"
                + " bot_level, show_wrong) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            statement.setString(1, code);
            statement.setObject(2, hostUserId);
            statement.setString(3, hostNickname);
            bindSettings(statement, 4, setId, settings);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                keys.next();
                return OptionalLong.of(keys.getLong(1));
            }
        } catch (SQLIntegrityConstraintViolationException e) {
            if (e.getMessage().contains("uk_room_active_code")) {
                return OptionalLong.empty();
            }
            throw e;
        }
    }

    public void markPlaying(long roomId, long setId, RoomSettings settings) throws SQLException {
        String sql = "UPDATE room SET set_id = ?, song_count = ?, stage_mode = ?, answer_mode = ?, bot_level = ?,"
                + " show_wrong = ?, status = 'PLAYING' WHERE id = ? AND status <> 'CLOSED'";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            bindSettings(statement, 1, setId, settings);
            statement.setLong(7, roomId);
            statement.executeUpdate();
        }
    }

    public void markClosed(long roomId) throws SQLException {
        close("id = " + roomId);
    }

    /** 방은 서버 메모리에 있으므로 서버가 다시 켜지면 남아 있던 방은 모두 닫힌 것이다. */
    public void closeAll() throws SQLException {
        close("TRUE");
    }

    private static void close(String where) throws SQLException {
        try (Connection connection = Database.getConnection();
                Statement statement = connection.createStatement()) {
            statement.executeUpdate(
                    "UPDATE room SET status = 'CLOSED', closed_at = NOW() WHERE status <> 'CLOSED' AND " + where);
        }
    }

    private static void bindSettings(PreparedStatement statement, int from, long setId, RoomSettings settings)
            throws SQLException {
        statement.setLong(from, setId);
        statement.setInt(from + 1, settings.songCount());
        statement.setString(from + 2, settings.stageMode().name());
        statement.setString(from + 3, settings.answerMode().name());
        statement.setString(from + 4, settings.botLevel().name());
        statement.setBoolean(from + 5, settings.showWrong());
    }
}
