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
        JOIN("방에 들어옴"), GREET("새 사람이 옴"), ROUND_START("문제 시작"), KNOW("알 것 같음"), LOST("모르겠음"),
        OFF_GENRE("약한 분류"), WRONG("틀림"), CORRECT_FAST("빨리 맞힘"), CORRECT_LATE("늦게 맞힘"),
        OTHER_FIRST("남이 먼저 맞힘"), PRAISE("남을 칭찬"), NOBODY("아무도 못 맞힘"), GAME_WIN("1등으로 끝남"),
        GAME_LAST("꼴등으로 끝남"), CALLED("이름을 불림"), LAUGH("따라 웃음");

        private final String label;

        Trigger(String label) {
            this.label = label;
        }

        public String getLabel() {
            return label;
        }
    }
}
