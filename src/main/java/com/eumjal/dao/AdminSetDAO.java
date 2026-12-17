//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

import com.eumjal.model.ReportReason;
import com.eumjal.util.Database;

/** 관리자 화면의 세트와 신고. 숨기고 되돌리는 일은 신고 상태와 함께 바뀐다. */
public class AdminSetDAO {

    public record SetRow(long id, String code, String title, long ownerId, String owner, int songs, int plays,
            int likes, boolean isPublic, String status, int openReports, List<String> covers) {
    }

    public record ReportRow(long setId, String code, String title, String owner, List<String> covers, String reason,
            String detail, String reporter, Timestamp createdAt, String status, String setStatus, String handledBy) {
    }

    /** status 는 ACTIVE, HIDDEN 이고 비어 있으면 둘 다. ownerId 가 null 이면 모든 사람의 세트다. */
    public List<SetRow> sets(String query, String status, Long ownerId, int limit, int offset) throws SQLException {
        List<Object> values = new ArrayList<>();
        String where = where(query, status, ownerId, values);
        values.add(limit);
        values.add(offset);
        try (Connection connection = Database.getConnection()) {
            return Sql.list("SELECT q.*, u.nickname,"
                    + " (SELECT COUNT(*) FROM quiz_set_item i WHERE i.set_id = q.id) AS songs,"
                    + " (SELECT COUNT(*) FROM report r WHERE r.set_id = q.id AND r.status = 'OPEN') AS reports"
                    + " FROM quiz_set q JOIN users u ON u.id = q.owner_id" + where + " ORDER BY q.id DESC LIMIT ? OFFSET ?",
                    row -> new SetRow(row.getLong("id"), row.getString("share_code"), row.getString("title"),
                            row.getLong("owner_id"), row.getString("nickname"), row.getInt("songs"),
                            row.getInt("play_count"), row.getInt("like_count"), row.getBoolean("is_public"),
                            row.getString("status"), row.getInt("reports"),
                            SetDAO.loadCovers(connection, row.getLong("id"))),
                    values.toArray());
        }
    }

    public int countSets(String query, String status, Long ownerId) throws SQLException {
        List<Object> values = new ArrayList<>();
        String where = where(query, status, ownerId, values);
        return Sql.number("SELECT COUNT(*) FROM quiz_set q JOIN users u ON u.id = q.owner_id" + where,
                values.toArray());
    }

    private static String where(String query, String status, Long ownerId, List<Object> values) {
        StringBuilder sql = new StringBuilder(" WHERE q.status <> 'DELETED'");
        if (query != null && !query.isBlank()) {
            String like = "%" + query.strip().replaceAll("([\\\\%_])", "\\\\$1") + "%";
            sql.append(" AND (q.title LIKE ? OR u.nickname LIKE ? OR u.login_id LIKE ?)");
            values.addAll(List.of(like, like, like));
        }
        if (status != null && !status.isEmpty()) {
            sql.append(" AND q.status = ?");
            values.add(status);
        }
        if (ownerId != null) {
            sql.append(" AND q.owner_id = ?");
            values.add(ownerId);
        }
        return sql.toString();
    }

    public int countOpenReports() throws SQLException {
        return Sql.number("SELECT COUNT(*) FROM report WHERE status = 'OPEN'");
    }

    public int countReports(boolean open) throws SQLException {
        return Sql.number("SELECT COUNT(*) FROM report WHERE (status = 'OPEN') = ?", open);
    }

    /** 새 신고는 오래 기다린 것부터, 처리한 신고는 방금 처리한 것부터. */
    public List<ReportRow> reports(boolean open, int limit, int offset) throws SQLException {
        try (Connection connection = Database.getConnection()) {
            return Sql.list("SELECT r.*, q.share_code, q.title, q.status AS set_status, u.nickname AS owner,"
                    + " w.nickname AS reporter, h.nickname AS handler FROM report r JOIN quiz_set q ON q.id = r.set_id"
                    + " JOIN users u ON u.id = q.owner_id JOIN users w ON w.id = r.reporter_id"
                    + " LEFT JOIN users h ON h.id = r.handled_by WHERE (r.status = 'OPEN') = ? ORDER BY "
                    + (open ? "r.created_at" : "r.handled_at DESC") + ", r.id LIMIT ? OFFSET ?",
                    row -> new ReportRow(row.getLong("set_id"), row.getString("share_code"), row.getString("title"),
                            row.getString("owner"), SetDAO.loadCovers(connection, row.getLong("set_id")),
                            ReportReason.valueOf(row.getString("reason")).getLabel(), row.getString("detail"),
                            row.getString("reporter"), row.getTimestamp("created_at"), row.getString("status"),
                            row.getString("set_status"), row.getString("handler")),
                    open, limit, offset);
        }
    }

    /** 목록과 검색, 링크에서 모두 사라진다. 이 세트의 새 신고는 한꺼번에 처리된다. */
    public void hide(long setId, long adminId) throws SQLException {
        SetDAO.inTransaction(connection -> {
            Sql.update(connection, "UPDATE quiz_set SET status = 'HIDDEN', updated_at = updated_at"
                    + " WHERE id = ? AND status = 'ACTIVE'", setId);
            close(connection, setId, adminId, "HIDDEN", "OPEN");
        });
    }

    public void restore(long setId, long adminId) throws SQLException {
        SetDAO.inTransaction(connection -> {
            Sql.update(connection, "UPDATE quiz_set SET status = 'ACTIVE', updated_at = updated_at"
                    + " WHERE id = ? AND status = 'HIDDEN'", setId);
            close(connection, setId, adminId, "REJECTED", "HIDDEN");
        });
    }

    /** 문제 없음. 세트는 그대로 둔다. */
    public void reject(long setId, long adminId) throws SQLException {
        try (Connection connection = Database.getConnection()) {
            close(connection, setId, adminId, "REJECTED", "OPEN");
        }
    }

    private static void close(Connection connection, long setId, long adminId, String next, String from)
            throws SQLException {
        Sql.update(connection, "UPDATE report SET status = ?, handled_by = ?, handled_at = NOW()"
                + " WHERE set_id = ? AND status = ?", next, adminId, setId, from);
    }
}
