//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import com.eumjal.model.ReportReason;
import com.eumjal.util.Database;

/** 세트 신고. */
public class ReportDAO {

    /** 한 사람은 세트마다 한 번만 신고된다. 처리하기 전에 다시 신고하면 이유만 바뀐다. */
    public void save(long setId, long reporterId, ReportReason reason, String detail) throws SQLException {
        String sql = "INSERT INTO report (set_id, reporter_id, reason, detail) VALUES (?, ?, ?, ?) AS sent"
                + " ON DUPLICATE KEY UPDATE reason = IF(report.status = 'OPEN', sent.reason, report.reason),"
                + " detail = IF(report.status = 'OPEN', sent.detail, report.detail)";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, setId);
            statement.setLong(2, reporterId);
            statement.setString(3, reason.name());
            statement.setString(4, detail);
            statement.executeUpdate();
        }
    }
}
