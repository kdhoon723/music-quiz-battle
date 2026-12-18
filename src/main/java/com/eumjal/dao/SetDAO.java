//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Collection;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import com.eumjal.game.AnswerNormalizer;
import com.eumjal.model.SetCard;
import com.eumjal.model.Song;
import com.eumjal.music.ItunesSong;
import com.eumjal.service.SetForm;
import com.eumjal.util.Codes;
import com.eumjal.util.Database;

/** quiz_set 과 딸린 테이블을 읽고 쓴다. */
public class SetDAO {

    public static final int MIN_SONGS = 5;
    /** 기본 세트를 가진 계정. 이 계정의 공개 세트가 관리자 공식 세트다. */
    public static final String OFFICIAL_OWNER = "eumjal";

    /** 세트 자체의 값. 곡은 loadItems 로 따로 읽는다. */
    public record SetRow(long id, String code, long ownerId, String title, String description, boolean isPublic,
            List<String> tags) {
    }

    /** 담긴 곡 하나와 정답. */
    public record ItemRow(Song song, Song.Difficulty difficulty, int startMs, List<String> commonAliases,
            List<String> aliases) {
    }

    public enum Tab {
        POPULAR("q.play_count DESC, q.id DESC"), RECENT("q.id DESC"), OFFICIAL("q.id"), MINE("q.updated_at DESC, q.id DESC"), LIKED(
                "(SELECT l.created_at FROM quiz_set_like l WHERE l.set_id = q.id AND l.user_id = ?) DESC, q.id DESC");

        private final String order;

        Tab(String order) {
            this.order = order;
        }
    }

    public String create(long ownerId, SetForm form, Collection<ItunesSong> newSongs) throws SQLException {
        String code = Codes.share();
        inTransaction(connection -> {
            String sql = "INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement statement = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                statement.setString(1, code);
                statement.setLong(2, ownerId);
                statement.setString(3, form.title());
                statement.setString(4, form.description());
                statement.setBoolean(5, form.isPublic());
                statement.executeUpdate();
                writeContents(connection, generatedKey(statement), form, newSongs);
            }
        });
        return code;
    }

    /** 세트 전체를 보낸 모양으로 바꾼다. 중간에 실패하면 바꾸기 전 그대로 남는다. */
    public void replace(long setId, SetForm form, Collection<ItunesSong> newSongs) throws SQLException {
        inTransaction(connection -> {
            // 이 줄을 먼저 잠가 같은 세트를 두 화면에서 동시에 저장해도 곡이 섞이지 않는다
            String sql = "UPDATE quiz_set SET title = ?, description = ?, is_public = ?, updated_at = NOW() WHERE id = ?";
            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                statement.setString(1, form.title());
                statement.setString(2, form.description());
                statement.setBoolean(3, form.isPublic());
                statement.setLong(4, setId);
                statement.executeUpdate();
            }
            for (String table : List.of("quiz_set_item", "quiz_set_tag")) {
                try (PreparedStatement statement = connection
                        .prepareStatement("DELETE FROM " + table + " WHERE set_id = ?")) {
                    statement.setLong(1, setId);
                    statement.executeUpdate();
                }
            }
            writeContents(connection, setId, form, newSongs);
        });
    }

    /** 지난 판 기록이 남아 있어 줄은 지우지 않고 감춘다. */
    public void delete(long setId) throws SQLException {
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection
                        .prepareStatement("UPDATE quiz_set SET status = 'DELETED' WHERE id = ?")) {
            statement.setLong(1, setId);
            statement.executeUpdate();
        }
    }

    /** 담긴 곡, 시작 지점, 정답, 태그까지 그대로 옮긴다. 쉬는 곡은 뺀다. */
    public String copy(long setId, long ownerId, String title) throws SQLException {
        String code = Codes.share();
        inTransaction(connection -> {
            long copyId;
            try (PreparedStatement statement = connection.prepareStatement("INSERT INTO quiz_set (share_code, owner_id,"
                    + " title, description, forked_from) SELECT ?, ?, ?, description, id FROM quiz_set WHERE id = ?",
                    Statement.RETURN_GENERATED_KEYS)) {
                statement.setString(1, code);
                statement.setLong(2, ownerId);
                statement.setString(3, title);
                statement.setLong(4, setId);
                statement.executeUpdate();
                copyId = generatedKey(statement);
            }
            for (String sql : List.of("INSERT INTO quiz_set_tag (set_id, tag) SELECT ?, tag FROM quiz_set_tag WHERE set_id = ?",
                    "INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) SELECT ?, i.song_id, i.order_no,"
                            + " i.start_ms FROM quiz_set_item i JOIN song s ON s.id = i.song_id"
                            + " WHERE i.set_id = ? AND s.is_active",
                    "INSERT INTO quiz_set_item_alias (item_id, normalized, alias, order_no)"
                            + " SELECT mine.id, a.normalized, a.alias, a.order_no FROM quiz_set_item_alias a"
                            + " JOIN quiz_set_item i ON i.id = a.item_id"
                            + " JOIN quiz_set_item mine ON mine.song_id = i.song_id AND mine.set_id = ?"
                            + " WHERE i.set_id = ?")) {
                try (PreparedStatement statement = connection.prepareStatement(sql)) {
                    statement.setLong(1, copyId);
                    statement.setLong(2, setId);
                    statement.executeUpdate();
                }
            }
        });
        return code;
    }

    public Optional<SetRow> find(String code) throws SQLException {
        String sql = "SELECT id, share_code, owner_id, title, description, is_public FROM quiz_set"
                + " WHERE share_code = ? AND status = 'ACTIVE'";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, code);
            try (ResultSet row = statement.executeQuery()) {
                if (!row.next()) {
                    return Optional.empty();
                }
                long id = row.getLong("id");
                return Optional.of(new SetRow(id, row.getString("share_code"), row.getLong("owner_id"),
                        row.getString("title"), row.getString("description"), row.getBoolean("is_public"),
                        loadTags(connection, id)));
            }
        }
    }

    public SetCard card(long setId) throws SQLException {
        return cards("q.id = ?", "q.id", List.of(setId), 1, 0).get(0);
    }

    /** userId 는 내 세트와 좋아요 탭에서만 쓴다. */
    public List<SetCard> list(Tab tab, Long userId, String query, int limit, int offset) throws SQLException {
        StringBuilder where = new StringBuilder("q.status = 'ACTIVE'");
        List<Object> values = new ArrayList<>();
        if (tab == Tab.MINE) {
            where.append(" AND q.owner_id = ?");
            values.add(userId);
        } else if (tab == Tab.LIKED) {
            where.append(" AND EXISTS (SELECT 1 FROM quiz_set_like l WHERE l.set_id = q.id AND l.user_id = ?)");
            values.add(userId);
        } else {
            where.append(" AND q.is_public AND (SELECT COUNT(*) FROM quiz_set_item i JOIN song s ON s.id = i.song_id"
                    + " WHERE i.set_id = q.id AND s.is_active) >= " + MIN_SONGS);
            if (tab == Tab.OFFICIAL) {
                where.append(" AND q.owner_id = (SELECT id FROM users WHERE login_id = ?)");
                values.add(OFFICIAL_OWNER);
            }
        }
        if (!query.isEmpty()) {
            String like = "%" + query.replaceAll("([\\\\%_])", "\\\\$1") + "%";
            where.append(" AND (q.title LIKE ? OR EXISTS"
                    + " (SELECT 1 FROM quiz_set_tag t WHERE t.set_id = q.id AND t.tag LIKE ?))");
            values.add(like);
            values.add(like);
        }
        if (tab == Tab.LIKED) {
            values.add(userId);
        }
        return cards(where.toString(), tab.order, values, limit, offset);
    }

    private List<SetCard> cards(String where, String order, List<?> values, int limit, int offset)
            throws SQLException {
        String sql = "SELECT q.id, q.share_code, q.title, q.is_public, q.play_count, q.like_count, u.nickname,"
                + " u.character_code FROM quiz_set q JOIN users u ON u.id = q.owner_id WHERE " + where + " ORDER BY "
                + order + " LIMIT ? OFFSET ?";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            int index = 1;
            for (Object value : values) {
                statement.setObject(index++, value);
            }
            statement.setInt(index++, limit);
            statement.setInt(index, offset);
            List<SetCard> cards = new ArrayList<>();
            try (ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    List<String> covers = loadCovers(connection, row.getLong("id"));
                    cards.add(new SetCard(row.getString("share_code"), row.getString("title"),
                            row.getString("nickname"), row.getString("character_code"), row.getBoolean("is_public"),
                            countSongs(connection, row.getLong("id")), row.getInt("play_count"),
                            row.getInt("like_count"), covers));
                }
            }
            return cards;
        }
    }

    public List<ItemRow> loadItems(long setId) throws SQLException {
        String sql = "SELECT i.id AS item_id, i.start_ms, COALESCE(t.difficulty, 'NORMAL') AS difficulty, "
                + SongDAO.COLUMNS + " FROM quiz_set_item i JOIN song s ON s.id = i.song_id"
                + " LEFT JOIN song_stat t ON t.song_id = s.id WHERE i.set_id = ? ORDER BY i.order_no";
        try (Connection connection = Database.getConnection()) {
            Map<Long, List<String>> common = aliases(connection, "SELECT a.song_id, a.alias FROM song_alias a"
                    + " JOIN quiz_set_item i ON i.song_id = a.song_id WHERE i.set_id = ? ORDER BY a.id", setId);
            Map<Long, List<String>> own = aliases(connection, "SELECT a.item_id, a.alias FROM quiz_set_item_alias a"
                    + " JOIN quiz_set_item i ON i.id = a.item_id WHERE i.set_id = ? ORDER BY a.order_no", setId);
            List<ItemRow> items = new ArrayList<>();
            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                statement.setLong(1, setId);
                try (ResultSet row = statement.executeQuery()) {
                    while (row.next()) {
                        Song song = SongDAO.read(row);
                        items.add(new ItemRow(song, Song.Difficulty.valueOf(row.getString("difficulty")),
                                row.getInt("start_ms"), common.getOrDefault(song.id(), List.of()),
                                own.getOrDefault(row.getLong("item_id"), List.of())));
                    }
                }
            }
            return items;
        }
    }

    public Map<Song.Difficulty, Integer> countDifficulty(long setId) throws SQLException {
        Map<Song.Difficulty, Integer> counts = new EnumMap<>(Song.Difficulty.class);
        for (Song.Difficulty difficulty : Song.Difficulty.values()) {
            counts.put(difficulty, 0);
        }
        String sql = "SELECT COALESCE(t.difficulty, 'NORMAL') AS d, COUNT(*) AS n FROM quiz_set_item i"
                + " JOIN song s ON s.id = i.song_id LEFT JOIN song_stat t ON t.song_id = s.id"
                + " WHERE i.set_id = ? AND s.is_active GROUP BY d";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, setId);
            try (ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    counts.put(Song.Difficulty.valueOf(row.getString("d")), row.getInt("n"));
                }
            }
        }
        return counts;
    }

    private static void writeContents(Connection connection, long setId, SetForm form, Collection<ItunesSong> newSongs)
            throws SQLException {
        for (ItunesSong song : newSongs) {
            SongDAO.insertIfAbsent(connection, song);
        }
        try (PreparedStatement statement = connection
                .prepareStatement("INSERT INTO quiz_set_tag (set_id, tag) VALUES (?, ?)")) {
            for (String tag : form.tags()) {
                statement.setLong(1, setId);
                statement.setString(2, tag);
                statement.addBatch();
            }
            statement.executeBatch();
        }
        String itemSql = "INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms)"
                + " SELECT ?, id, ?, ? FROM song WHERE itunes_track_id = ?";
        String aliasSql = "INSERT INTO quiz_set_item_alias (item_id, normalized, alias, order_no) VALUES (?, ?, ?, ?)";
        try (PreparedStatement item = connection.prepareStatement(itemSql, Statement.RETURN_GENERATED_KEYS);
                PreparedStatement alias = connection.prepareStatement(aliasSql)) {
            for (int i = 0; i < form.items().size(); i++) {
                SetForm.Item input = form.items().get(i);
                item.setLong(1, setId);
                item.setInt(2, i);
                item.setInt(3, input.startMs());
                item.setLong(4, input.trackId());
                item.executeUpdate();
                long itemId = generatedKey(item);
                for (int j = 0; j < input.aliases().size(); j++) {
                    alias.setLong(1, itemId);
                    alias.setString(2, AnswerNormalizer.normalize(input.aliases().get(j)));
                    alias.setString(3, input.aliases().get(j));
                    alias.setInt(4, j);
                    alias.addBatch();
                }
            }
            alias.executeBatch();
        }
    }

    private static Map<Long, List<String>> aliases(Connection connection, String sql, long setId)
            throws SQLException {
        Map<Long, List<String>> found = new HashMap<>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, setId);
            try (ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    found.computeIfAbsent(row.getLong(1), key -> new ArrayList<>()).add(row.getString(2));
                }
            }
        }
        return found;
    }

    private static List<String> loadTags(Connection connection, long setId) throws SQLException {
        return strings(connection, "SELECT tag FROM quiz_set_tag WHERE set_id = ? ORDER BY tag", setId);
    }

    static List<String> loadCovers(Connection connection, long setId) throws SQLException {
        return strings(connection, "SELECT s.artwork_url FROM quiz_set_item i JOIN song s ON s.id = i.song_id"
                + " WHERE i.set_id = ? ORDER BY i.order_no LIMIT 4", setId).stream()
                .map(url -> ItunesSong.artworkSize(url, 300)).toList();
    }

    private static int countSongs(Connection connection, long setId) throws SQLException {
        return Integer.parseInt(strings(connection, "SELECT COUNT(*) FROM quiz_set_item i JOIN song s"
                + " ON s.id = i.song_id WHERE i.set_id = ? AND s.is_active", setId).get(0));
    }

    private static List<String> strings(Connection connection, String sql, long setId) throws SQLException {
        List<String> found = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, setId);
            try (ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    found.add(row.getString(1));
                }
            }
        }
        return found;
    }

    private static long generatedKey(PreparedStatement statement) throws SQLException {
        try (ResultSet keys = statement.getGeneratedKeys()) {
            if (!keys.next()) {
                throw new SQLException("저장한 줄의 번호를 받지 못했습니다");
            }
            return keys.getLong(1);
        }
    }

    interface Work {
        void run(Connection connection) throws SQLException;
    }

    static void inTransaction(Work work) throws SQLException {
        try (Connection connection = Database.getConnection()) {
            connection.setAutoCommit(false);
            try {
                work.run(connection);
                connection.commit();
            } catch (SQLException | RuntimeException e) {
                connection.rollback();
                throw e;
            }
        }
    }
}
