//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import com.eumjal.model.Song;

/** 실력 점수 규칙. 대결과 혼자 연습이 같이 쓴다. */
public final class Skill {

    private Skill() {
    }

    /** 곡 하나로 바뀌는 점수. 어려운 곡을 맞힐수록 많이 오르고, 못 맞히면 조금 내린다. */
    public static int change(Song.Difficulty difficulty, boolean solved) {
        if (!solved) {
            return -3;
        }
        return switch (difficulty) {
            case EASY -> 5;
            case NORMAL -> 10;
            case HARD -> 20;
        };
    }
}
