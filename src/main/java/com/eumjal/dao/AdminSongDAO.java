//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import com.eumjal.game.AnswerNormalizer;
import com.eumjal.model.Song;
import com.eumjal.music.ItunesSong;
import com.eumjal.util.Database;

/** 관리자 화면의 곡 목록과 고치기. */
public class AdminSongDAO {

    private static final String HAS_KOREAN = "EXISTS (SELECT 1 FROM song_alias k WHERE k.song_id = s.id"
            + " AND k.alias REGEXP '[가-힣]')";
    private static final String ROW = "SELECT " + SongDAO.COLUMNS + ", t.plays, t.correct_1s, t.difficulty,"
            + " (SELECT COUNT(*) FROM song_alias a WHERE a.song_id = s.id) AS aliases, " + HAS_KOREAN + " AS korean"
            + " FROM song s JOIN song_stat t ON t.song_id = s.id";

    /** 목록 한 줄. percent 는 1초 정답률이고, 아무도 안 들었으면 null 이다. */
    public record Row(Song song, int aliases, boolean korean, int plays, Integer percent, Song.Difficulty difficulty) {
    }

    /** 빈 값이나 null 이면 거르지 않는다. */
    public record Filter(String query, String state, String difficulty) {
    }

    public record Alias(long id, String text, String normalized) {
    }

    public record WrongInput(String text, int count) {
    }

    private record Where(String sql, List<Object> values) {
    }

    private static Where where(Filter filter) {
        StringBuilder sql = new StringBuilder(" WHERE TRUE");
        List<Object> values = new ArrayList<>();
        String query = filter.query() == null ? "" : filter.query().strip();
        if (!query.isEmpty()) {
            String like = "%" + query.replaceAll("([\\\\%_])", "\\\\$1") + "%";
            sql.append(" AND (s.title LIKE ? OR s.display_title LIKE ? OR s.artist LIKE ? OR s.display_artist LIKE ?"
                    + " OR EXISTS (SELECT 1 FROM song_alias a WHERE a.song_id = s.id AND a.alias LIKE ?))");
            for (int i = 0; i < 5; i++) {
                values.add(like);
            }
        }
        switch (filter.state() == null ? "" : filter.state()) {
            case "on" -> sql.append(" AND s.is_active");
            case "off" -> sql.append(" AND NOT s.is_active");
            case "nokorean" -> sql.append(" AND NOT ").append(HAS_KOREAN);
            default -> { }
        }
        if (filter.difficulty() != null && !filter.difficulty().isEmpty()) {
            sql.append(" AND t.difficulty = ?");
            values.add(filter.difficulty());
        }
        return new Where(sql.toString(), values);
    }

    public int count(Filter filter) throws SQLException {
        Where where = where(filter);
        return Sql.number("SELECT COUNT(*) FROM song s JOIN song_stat t ON t.song_id = s.id" + where.sql(),
                where.values().toArray());
    }

    public List<Row> list(Filter filter, int limit, int offset) throws SQLException {
        Where where = where(filter);
        List<Object> values = new ArrayList<>(where.values());
        values.add(limit);
        values.add(offset);
        return Sql.list(ROW + where.sql() + " ORDER BY s.id DESC LIMIT ? OFFSET ?", AdminSongDAO::row,
                values.toArray());
    }

    /** 1초 정답률이 50%보다 낮거나 70% 이상인 곡을 심한 것부터. 몇 명만 들은 곡은 우연일 수 있어 뺀다. */
    public List<Row> extremes(boolean hardest, int minPlays, int limit) throws SQLException {
        return Sql.list(ROW + " WHERE s.is_active AND t.plays >= ? AND t.correct_1s / t.plays "
                + (hardest ? "< 0.5 ORDER BY t.correct_1s / t.plays" : ">= 0.7 ORDER BY t.correct_1s / t.plays DESC")
                + ", t.plays DESC LIMIT ?", AdminSongDAO::row, minPlays, limit);
    }

    public Optional<Row> find(long songId) throws SQLException {
        return Sql.list(ROW + " WHERE s.id = ?", AdminSongDAO::row, songId).stream().findFirst();
    }

    private static Row row(ResultSet row) throws SQLException {
        int plays = row.getInt("plays");
        return new Row(SongDAO.read(row), row.getInt("aliases"), row.getBoolean("korean"), plays,
                plays == 0 ? null : Math.round(100f * row.getInt("correct_1s") / plays),
                Song.Difficulty.valueOf(row.getString("difficulty")));
    }

    public List<Alias> aliases(long songId) throws SQLException {
        return Sql.list("SELECT id, alias, normalized FROM song_alias WHERE song_id = ? ORDER BY id",
                row -> new Alias(row.getLong("id"), row.getString("alias"), row.getString("normalized")), songId);
    }

    /** 사람들이 이 곡에 쓴 틀린 답을 많은 것부터. 봇이 쓴 것은 뺀다. */
    public List<WrongInput> wrongInputs(long songId, int limit) throws SQLException {
        return Sql.list("SELECT a.input_text, COUNT(*) AS n FROM answer_log a"
                + " JOIN game_round r ON r.id = a.round_id JOIN game_player p ON p.id = a.player_id"
                + " JOIN game g ON g.id = r.game_id WHERE r.song_id = ? AND NOT a.is_correct"
                + " AND p.player_type <> 'BOT' AND g.answer_mode = 'TEXT'"
                + " GROUP BY a.input_text ORDER BY n DESC, a.input_text LIMIT ?",
                row -> new WrongInput(row.getString("input_text"), row.getInt("n")), songId, limit);
    }

    public boolean isOtherTitle(long songId, String normalized) throws SQLException {
        return Sql.number("SELECT COUNT(*) FROM song_alias WHERE normalized = ? AND song_id <> ?", normalized,
                songId) > 0;
    }

    /** 화면에 보일 제목은 정답이기도 하므로 정답 목록에도 넣는다. */
    public void update(long songId, String title, String artist, Song.Category category) throws SQLException {
        SetDAO.inTransaction(connection -> {
            Sql.update(connection, "UPDATE song SET display_title = ?, title_norm = ?, display_artist = ?,"
                    + " category = ? WHERE id = ?", title, AnswerNormalizer.normalize(title), artist, category.name(),
                    songId);
            addAlias(connection, songId, title);
        });
    }

    public void setActive(long songId, boolean active) throws SQLException {
        Sql.update("UPDATE song SET is_active = ? WHERE id = ?", active, songId);
    }

    /** 이미 같은 정답이 있으면 거짓을 돌려준다. */
    public boolean addAlias(long songId, String alias) throws SQLException {
        try (Connection connection = Database.getConnection()) {
            return addAlias(connection, songId, alias);
        }
    }

    private static boolean addAlias(Connection connection, long songId, String alias) throws SQLException {
        return Sql.update(connection, "INSERT IGNORE INTO song_alias (song_id, alias, normalized) VALUES (?, ?, ?)",
                songId, alias, AnswerNormalizer.normalize(alias)) > 0;
    }

    public void deleteAlias(long songId, long aliasId) throws SQLException {
        Sql.update("DELETE FROM song_alias WHERE id = ? AND song_id = ?", aliasId, songId);
    }

    /** 고른 곡과 한글 제목을 한 번에 넣는다. 한글 제목이 없으면 원래 제목만 쓴다. */
    public void importSongs(Map<ItunesSong, String> songs) throws SQLException {
        SetDAO.inTransaction(connection -> {
            for (Map.Entry<ItunesSong, String> entry : songs.entrySet()) {
                SongDAO.insertIfAbsent(connection, entry.getKey());
                String korean = entry.getValue();
                if (korean.isEmpty()) {
                    continue;
                }
                long songId;
                try (PreparedStatement statement = connection
                        .prepareStatement("SELECT id FROM song WHERE itunes_track_id = ?")) {
                    statement.setLong(1, entry.getKey().trackId());
                    try (ResultSet row = statement.executeQuery()) {
                        row.next();
                        songId = row.getLong(1);
                    }
                }
                Sql.update(connection, "UPDATE song SET display_title = ?, title_norm = ? WHERE id = ?", korean,
                        AnswerNormalizer.normalize(korean), songId);
                addAlias(connection, songId, korean);
            }
        });
    }
}
