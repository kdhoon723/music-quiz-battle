//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

import java.util.List;
import java.util.Map;

/** 봇 한 명의 성격. 확률은 모두 0~100 이다. */
public record BotProfile(long id, String name, String persona, String characterCode, int skill1s, int skill2s,
        int skill4s, Song.Category favCategory, int favBonus, int wrongRate, int speedMinMs, int speedMaxMs,
        int chattiness, Map<Trigger, List<String>> lines) {

    /** 대사를 말하는 상황. bot_line.trigger_type 과 같다. */
    public enum Trigger {
        JOIN, GREET, ROUND_START, KNOW, LOST, OFF_GENRE, WRONG, CORRECT_FAST, CORRECT_LATE, OTHER_FIRST, PRAISE,
        NOBODY, GAME_WIN, GAME_LAST, CALLED, LAUGH
    }
}
