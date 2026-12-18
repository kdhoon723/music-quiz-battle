//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/** 관리자 화면의 회원. */
public class AdminUserDAO {

    private static final String ROW = "SELECT u.*, (SELECT COUNT(*) FROM game_player p WHERE p.user_id = u.id) AS games,"
            + " (SELECT COUNT(*) FROM quiz_set q WHERE q.owner_id = u.id AND q.status <> 'DELETED') AS sets"
            + " FROM users u";

    public record UserRow(long id, String loginId, String nickname, String characterCode, boolean admin,
            boolean suspended, int skillScore, int games, int sets, Timestamp createdAt, Timestamp lastLoginAt) {

        /** 기본 세트를 가진 계정은 아무도 로그인하지 못하게 정지해 두었으므로 건드리지 않는다. */
        public boolean locked() {
            return admin || SetDAO.OFFICIAL_OWNER.equals(loginId);
        }
    }

    public List<UserRow> list(String query, String status, int limit, int offset) throws SQLException {
        List<Object> values = new ArrayList<>();
        String where = where(query, status, values);
        values.add(limit);
        values.add(offset);
        return Sql.list(ROW + where + " ORDER BY u.id DESC LIMIT ? OFFSET ?", AdminUserDAO::row, values.toArray());
    }

    public int count(String query, String status) throws SQLException {
        List<Object> values = new ArrayList<>();
        String where = where(query, status, values);
        return Sql.number("SELECT COUNT(*) FROM users u" + where, values.toArray());
    }

    private static String where(String query, String status, List<Object> values) {
        StringBuilder sql = new StringBuilder(" WHERE TRUE");
        if (query != null && !query.isBlank()) {
            String like = "%" + query.strip().replaceAll("([\\\\%_])", "\\\\$1") + "%";
            sql.append(" AND (u.nickname LIKE ? OR u.login_id LIKE ?)");
            values.addAll(List.of(like, like));
        }
        if (status != null && !status.isEmpty()) {
            sql.append(" AND u.status = ?");
            values.add(status);
        }
        return sql.toString();
    }

    public Optional<UserRow> find(long userId) throws SQLException {
        return Sql.list(ROW + " WHERE u.id = ?", AdminUserDAO::row, userId).stream().findFirst();
    }

    private static UserRow row(ResultSet row) throws SQLException {
        return new UserRow(row.getLong("id"), row.getString("login_id"), row.getString("nickname"),
                row.getString("character_code"), "ADMIN".equals(row.getString("role")),
                "SUSPENDED".equals(row.getString("status")), row.getInt("skill_score"), row.getInt("games"),
                row.getInt("sets"), row.getTimestamp("created_at"), row.getTimestamp("last_login_at"));
    }

    public void setSuspended(long userId, boolean suspended) throws SQLException {
        Sql.update("UPDATE users SET status = ? WHERE id = ?", suspended ? "SUSPENDED" : "ACTIVE", userId);
    }
}
