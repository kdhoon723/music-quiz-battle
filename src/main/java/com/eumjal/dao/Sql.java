//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.eumjal.util.Database;

/** 관리자 화면의 짧은 SQL 을 한 줄로 부르게 해 준다. 값은 언제나 ? 로 넘긴다. */
final class Sql {

    interface Reader<T> {
        T read(ResultSet row) throws SQLException;
    }

    private Sql() {
    }

    static <T> List<T> list(String sql, Reader<T> reader, Object... values) throws SQLException {
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = prepare(connection, sql, values);
                ResultSet row = statement.executeQuery()) {
            List<T> found = new ArrayList<>();
            while (row.next()) {
                found.add(reader.read(row));
            }
            return found;
        }
    }

    static int number(String sql, Object... values) throws SQLException {
        return list(sql, row -> row.getInt(1), values).get(0);
    }

    static int update(String sql, Object... values) throws SQLException {
        try (Connection connection = Database.getConnection()) {
            return update(connection, sql, values);
        }
    }

    static int update(Connection connection, String sql, Object... values) throws SQLException {
        try (PreparedStatement statement = prepare(connection, sql, values)) {
            return statement.executeUpdate();
        }
    }

    private static PreparedStatement prepare(Connection connection, String sql, Object... values)
            throws SQLException {
        PreparedStatement statement = connection.prepareStatement(sql);
        for (int i = 0; i < values.length; i++) {
            statement.setObject(i + 1, values[i]);
        }
        return statement;
    }
}
