//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.eumjal.game.AnswerNormalizer;
import com.eumjal.game.TitleAliases;
import com.eumjal.model.Song;
import com.eumjal.music.ItunesSong;
import com.eumjal.util.Database;

/** song, song_alias 테이블을 읽고 쓴다. */
public class SongDAO {

    static final String COLUMNS = "s.id, s.itunes_track_id, s.title, s.display_title, s.artist, s.display_artist,"
            + " s.artist_id, s.album, s.genre, s.category, s.release_year, s.preview_url, s.artwork_url, s.store_url,"
            + " s.is_active";

    static Song read(ResultSet row) throws SQLException {
        int year = row.getInt("release_year");
        Integer releaseYear = row.wasNull() ? null : year;
        return new Song(row.getLong("id"), row.getLong("itunes_track_id"), row.getString("title"),
                row.getString("display_title"), row.getString("artist"), row.getString("display_artist"),
                row.getLong("artist_id"), row.getString("album"), row.getString("genre"),
                Song.Category.valueOf(row.getString("category")), releaseYear, row.getString("preview_url"),
                row.getString("artwork_url"), row.getString("store_url"), row.getBoolean("is_active"));
    }

    public Map<Long, Song> findByTrackIds(Collection<Long> trackIds) throws SQLException {
        Map<Long, Song> found = new HashMap<>();
        if (trackIds.isEmpty()) {
            return found;
        }
        String sql = "SELECT " + COLUMNS + " FROM song s WHERE s.itunes_track_id IN ("
                + String.join(",", Collections.nCopies(trackIds.size(), "?")) + ")";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            int index = 1;
            for (Long trackId : trackIds) {
                statement.setLong(index++, trackId);
            }
            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) {
                    Song song = read(rows);
                    found.put(song.trackId(), song);
                }
            }
        }
        return found;
    }

    /** 이미 가진 곡을 제목, 정답, 가수로 찾는다. 한글 제목은 여기서만 찾을 수 있다. */
    public List<Song> search(String query, int limit) throws SQLException {
        String normalized = AnswerNormalizer.normalize(query);
        if (normalized.isEmpty()) {
            return List.of();
        }
        String sql = "SELECT " + COLUMNS + " FROM song s WHERE s.is_active AND (s.title_norm LIKE ?"
                + " OR s.artist LIKE ? OR s.display_artist LIKE ?"
                + " OR EXISTS (SELECT 1 FROM song_alias a WHERE a.song_id = s.id AND a.normalized LIKE ?))"
                + " ORDER BY s.title_norm = ? DESC, s.id LIMIT ?";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            String byArtist = "%" + query.strip().replaceAll("([\\\\%_])", "\\\\$1") + "%";
            statement.setString(1, normalized + "%");
            statement.setString(2, byArtist);
            statement.setString(3, byArtist);
            statement.setString(4, normalized + "%");
            statement.setString(5, normalized);
            statement.setInt(6, limit);
            List<Song> found = new ArrayList<>();
            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) {
                    found.add(read(rows));
                }
            }
            return found;
        }
    }

    /** 틀린 답 후보로 쓸 곡. 많으면 무작위로 일부만 읽는다. */
    public List<Song> sample(int limit) throws SQLException {
        String sql = "SELECT " + COLUMNS + " FROM song s WHERE s.is_active ORDER BY RAND() LIMIT ?";
        try (Connection connection = Database.getConnection();
                PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, limit);
            List<Song> found = new ArrayList<>();
            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) {
                    found.add(read(rows));
                }
            }
            return found;
        }
    }

    /** 처음 보는 곡과 기본 정답을 넣는다. 다른 사람이 먼저 넣었으면 그 곡을 그대로 쓴다. */
    static void insertIfAbsent(Connection connection, ItunesSong song) throws SQLException {
        List<String> aliases = TitleAliases.from(song.title());
        String sql = "INSERT IGNORE INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist,"
                + " artist_id, album, genre, release_year, preview_url, artwork_url, store_url, country)"
                + " VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setLong(1, song.trackId());
            statement.setString(2, song.title());
            statement.setString(3, aliases.isEmpty() ? song.title() : aliases.get(0));
            statement.setString(4, AnswerNormalizer.normalize(aliases.isEmpty() ? song.title() : aliases.get(0)));
            statement.setString(5, song.artist());
            statement.setString(6, song.artist());
            statement.setLong(7, song.artistId());
            statement.setString(8, song.album());
            statement.setString(9, song.genre() == null ? "" : song.genre());
            if (song.releaseYear() == null) {
                statement.setNull(10, Types.SMALLINT);
            } else {
                statement.setInt(10, song.releaseYear());
            }
            statement.setString(11, song.previewUrl());
            statement.setString(12, song.artworkUrl());
            statement.setString(13, song.storeUrl() == null ? "" : song.storeUrl());
            statement.setString(14, song.country());
            if (statement.executeUpdate() == 0) {
                return;
            }
        }
        String aliasSql = "INSERT INTO song_alias (song_id, alias, normalized)"
                + " SELECT id, ?, ? FROM song WHERE itunes_track_id = ?";
        try (PreparedStatement statement = connection.prepareStatement(aliasSql)) {
            for (String alias : aliases) {
                statement.setString(1, alias);
                statement.setString(2, AnswerNormalizer.normalize(alias));
                statement.setLong(3, song.trackId());
                statement.addBatch();
            }
            statement.executeBatch();
        }
        try (PreparedStatement statement = connection
                .prepareStatement("INSERT INTO song_stat (song_id) SELECT id FROM song WHERE itunes_track_id = ?")) {
            statement.setLong(1, song.trackId());
            statement.executeUpdate();
        }
    }
}
