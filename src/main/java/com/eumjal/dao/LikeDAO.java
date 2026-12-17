//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import com.eumjal.util.Database;

/** 세트 좋아요. */
public class LikeDAO {

    public boolean isLiked(long setId, long userId) throws SQLException {
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection
                        .prepareStatement("SELECT 1 FROM quiz_set_like WHERE set_id = ? AND user_id = ?")) {
            statement.setLong(1, setId);
            statement.setLong(2, userId);
            try (ResultSet row = statement.executeQuery()) {
                return row.next();
            }
        }
    }

    /** 좋아요를 켜거나 끄고 지금 개수를 돌려준다. 같은 요청이 두 번 와도 한 번만 센다. */
    public int set(long setId, long userId, boolean liked) throws SQLException {
        String change = liked ? "INSERT IGNORE INTO quiz_set_like (set_id, user_id) VALUES (?, ?)"
                : "DELETE FROM quiz_set_like WHERE set_id = ? AND user_id = ?";
        try (Connection connection = Database.getConnection()) {
            connection.setAutoCommit(false);
            // 줄을 먼저 잠가, 여럿이 같이 눌러도 서로를 기다리다 실패하지 않게 한다
            try (PreparedStatement lock = connection.prepareStatement("SELECT id FROM quiz_set WHERE id = ? FOR UPDATE");
                    PreparedStatement statement = connection.prepareStatement(change);
                    // 좋아요는 세트를 고친 것이 아니므로 고친 시각은 그대로 둔다
                    PreparedStatement count = connection.prepareStatement("UPDATE quiz_set SET like_count ="
                            + " like_count + ?, updated_at = updated_at WHERE id = ?");
                    PreparedStatement read = connection
                            .prepareStatement("SELECT like_count FROM quiz_set WHERE id = ?")) {
                lock.setLong(1, setId);
                lock.executeQuery().close();
                statement.setLong(1, setId);
                statement.setLong(2, userId);
                int changed = statement.executeUpdate();
                count.setInt(1, liked ? changed : -changed);
                count.setLong(2, setId);
                count.executeUpdate();
                read.setLong(1, setId);
                int likes;
                try (ResultSet row = read.executeQuery()) {
                    row.next();
                    likes = row.getInt(1);
                }
                connection.commit();
                return likes;
            } catch (SQLException e) {
                connection.rollback();
                throw e;
            }
        }
    }
}
