//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Statement;
import java.util.Optional;

import com.eumjal.model.User;
import com.eumjal.util.Database;

/** users 테이블을 읽고 쓴다. */
public class UserDAO {

    /** 로그인 확인에만 쓰는 한 줄. */
    public record Credential(User user, String passwordHash, boolean suspended) {
    }

    /** 아이디가 이미 있으면 빈 값을 돌려준다. 동시에 가입해도 UNIQUE 키가 하나만 통과시킨다. */
    public Optional<Long> insert(String loginId, String passwordHash, String nickname, String characterCode)
            throws SQLException {
        String sql = "INSERT INTO users (login_id, password_hash, nickname, character_code) VALUES (?, ?, ?, ?)";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            statement.setString(1, loginId);
            statement.setString(2, passwordHash);
            statement.setString(3, nickname);
            statement.setString(4, characterCode);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                keys.next();
                return Optional.of(keys.getLong(1));
            }
        } catch (SQLIntegrityConstraintViolationException e) {
            return Optional.empty();
        }
    }

    public Optional<Credential> findByLoginId(String loginId) throws SQLException {
        String sql = "SELECT id, login_id, password_hash, nickname, character_code, role, status, skill_score"
                + " FROM users WHERE login_id = ?";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, loginId);
            try (ResultSet row = statement.executeQuery()) {
                if (!row.next()) {
                    return Optional.empty();
                }
                User user = new User(row.getLong("id"), row.getString("login_id"), row.getString("nickname"),
                        row.getString("character_code"), User.Role.valueOf(row.getString("role")),
                        row.getInt("skill_score"));
                return Optional.of(new Credential(user, row.getString("password_hash"),
                        "SUSPENDED".equals(row.getString("status"))));
            }
        }
    }

    public void updateProfile(long userId, String nickname, String characterCode) throws SQLException {
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection
                        .prepareStatement("UPDATE users SET nickname = ?, character_code = ? WHERE id = ?")) {
            statement.setString(1, nickname);
            statement.setString(2, characterCode);
            statement.setLong(3, userId);
            statement.executeUpdate();
        }
    }

    public void updatePassword(long userId, String passwordHash) throws SQLException {
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection
                        .prepareStatement("UPDATE users SET password_hash = ? WHERE id = ?")) {
            statement.setString(1, passwordHash);
            statement.setLong(2, userId);
            statement.executeUpdate();
        }
    }

    public void touchLastLogin(long userId) throws SQLException {
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection
                        .prepareStatement("UPDATE users SET last_login_at = NOW() WHERE id = ?")) {
            statement.setLong(1, userId);
            statement.executeUpdate();
        }
    }
}
