//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

/** 들려주는 길이와 점수. 점수 규칙은 여기 한 곳에만 둔다. */
public enum Stage {
    ONE(1, 1000),
    TWO(2, 600),
    FOUR(4, 300);

    public static final int ANSWER_TIME_MS = 10_000;
    private static final int MAX_SPEED_BONUS = 200;

    private final int seconds;
    private final int baseScore;

    Stage(int seconds, int baseScore) {
        this.seconds = seconds;
        this.baseScore = baseScore;
    }

    public int getSeconds() {
        return seconds;
    }

    /** 맞혔을 때 점수. elapsedMs 는 이 단계의 재생이 시작된 뒤 걸린 시간이다. */
    public int score(long elapsedMs) {
        long left = Math.max(0, Math.min(ANSWER_TIME_MS, ANSWER_TIME_MS - elapsedMs));
        return baseScore + (int) (MAX_SPEED_BONUS * left / ANSWER_TIME_MS);
    }
}
