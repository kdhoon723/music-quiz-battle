//20241476-김도훈-(2026-12-17)
package com.eumjal.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.eumjal.model.BotProfile;
import com.eumjal.model.BotProfile.Trigger;
import com.eumjal.model.Song;
import com.eumjal.util.Database;

/** bot_profile, bot_line 테이블을 읽는다. */
public class BotDAO {

    public List<BotProfile> findAll() throws SQLException {
        try (Connection connection = Database.getConnection()) {
            Map<Long, Map<Trigger, List<String>>> lines = new HashMap<>();
            try (PreparedStatement statement = connection
                    .prepareStatement("SELECT bot_id, trigger_type, content FROM bot_line ORDER BY id");
                    ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    lines.computeIfAbsent(row.getLong("bot_id"), key -> new EnumMap<>(Trigger.class))
                            .computeIfAbsent(Trigger.valueOf(row.getString("trigger_type")), key -> new ArrayList<>())
                            .add(row.getString("content"));
                }
            }
            List<BotProfile> bots = new ArrayList<>();
            try (PreparedStatement statement = connection.prepareStatement("SELECT * FROM bot_profile WHERE is_active ORDER BY id");
                    ResultSet row = statement.executeQuery()) {
                while (row.next()) {
                    String category = row.getString("fav_category");
                    bots.add(new BotProfile(row.getLong("id"), row.getString("name"), row.getString("persona"),
                            row.getString("character_code"), row.getInt("skill_1s"), row.getInt("skill_2s"),
                            row.getInt("skill_4s"), category == null ? null : Song.Category.valueOf(category),
                            row.getInt("fav_bonus"), row.getInt("wrong_rate"), row.getInt("speed_min_ms"),
                            row.getInt("speed_max_ms"), row.getInt("chattiness"),
                            lines.getOrDefault(row.getLong("id"), Map.of())));
                }
            }
            return bots;
        }
    }
}
