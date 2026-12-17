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

/** bot_profile, bot_line 테이블을 읽고 쓴다. 고친 것은 다음에 만드는 방부터 쓰인다. */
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

    public record Line(long id, String content) {
    }

    /** 한 상황의 대사를 고칠 수 있게 번호와 함께 읽는다. */
    public List<Line> lines(long botId, Trigger trigger) throws SQLException {
        return Sql.list("SELECT id, content FROM bot_line WHERE bot_id = ? AND trigger_type = ? ORDER BY id",
                row -> new Line(row.getLong("id"), row.getString("content")), botId, trigger.name());
    }

    /** 이름, 소개, 캐릭터, 대사는 빼고 실력과 성격만 저장한다. */
    public void update(BotProfile bot) throws SQLException {
        Sql.update("UPDATE bot_profile SET skill_1s = ?, skill_2s = ?, skill_4s = ?, fav_category = ?, fav_bonus = ?,"
                + " wrong_rate = ?, speed_min_ms = ?, speed_max_ms = ?, chattiness = ? WHERE id = ?", bot.skill1s(),
                bot.skill2s(), bot.skill4s(), bot.favCategory() == null ? null : bot.favCategory().name(),
                bot.favBonus(), bot.wrongRate(), bot.speedMinMs(), bot.speedMaxMs(), bot.chattiness(), bot.id());
    }

    public void addLine(long botId, Trigger trigger, String content) throws SQLException {
        Sql.update("INSERT INTO bot_line (bot_id, trigger_type, content) VALUES (?, ?, ?)", botId, trigger.name(),
                content);
    }

    public void updateLine(long botId, long lineId, String content) throws SQLException {
        Sql.update("UPDATE bot_line SET content = ? WHERE id = ? AND bot_id = ?", content, lineId, botId);
    }

    public void deleteLine(long botId, long lineId) throws SQLException {
        Sql.update("DELETE FROM bot_line WHERE id = ? AND bot_id = ?", lineId, botId);
    }
}
