//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import java.util.List;

import com.eumjal.game.Stage;
import com.eumjal.util.ApiException;

/** 방 설정. 방장이 대기실에서만 바꾼다. */
public record RoomSettings(int songCount, StageMode stageMode, AnswerMode answerMode, boolean showWrong,
        BotLevel botLevel) {

    public static final RoomSettings DEFAULT = new RoomSettings(10, StageMode.FULL, AnswerMode.TEXT, true,
            BotLevel.NORMAL);
    private static final List<Integer> SONG_COUNTS = List.of(5, 10, 20, 30);

    public enum StageMode {
        ONE(List.of(Stage.ONE)), FULL(List.of(Stage.values()));

        private final List<Stage> stages;

        StageMode(List<Stage> stages) {
            this.stages = stages;
        }

        public List<Stage> stages() {
            return stages;
        }
    }

    public enum AnswerMode {
        TEXT(3), CHOICE(1);

        private final int tries;

        AnswerMode(int tries) {
            this.tries = tries;
        }

        /** 한 단계에서 답할 수 있는 횟수. */
        public int tries() {
            return tries;
        }
    }

    public enum BotLevel {
        EASY(0.6), NORMAL(1), HARD(1.35);

        private final double factor;

        BotLevel(double factor) {
            this.factor = factor;
        }

        public double factor() {
            return factor;
        }
    }

    public RoomSettings check() {
        if (!SONG_COUNTS.contains(songCount)) {
            throw new ApiException(400, "songCount", "곡 수는 5, 10, 20, 30 중에 골라 주세요");
        }
        if (stageMode == null || answerMode == null || botLevel == null) {
            throw new ApiException(400, "settings", "방 설정이 빠졌어요");
        }
        return this;
    }
}
