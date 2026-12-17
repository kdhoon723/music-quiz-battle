//20241476-김도훈-(2026-12-17)
package com.eumjal.solo;

import java.util.List;

/**
 * 혼자 연습의 지금 모습. 무엇을 하든 이 하나로 답하므로 새로고침해도 이어서 할 수 있다.
 * 정답은 공개할 때(reveal)만 담는다.
 */
public record SoloView(String id, String setCode, String setTitle, SoloGame.Phase phase, int round, int total,
        int score, String previewUrl, int startMs, String blurCover, Integer stage, Long elapsedMs, int triesLeft,
        List<Wrong> wrong, Reveal reveal, Result result) {

    /** near 는 정답과 아주 비슷하다는 뜻이다. */
    public record Wrong(String text, boolean near) {
    }

    /** stage 가 null 이면 못 맞힌 것이다. */
    public record Reveal(String title, String originalTitle, String artist, Integer releaseYear, String artworkUrl,
            String storeUrl, Integer stage, int score) {
    }

    public record SongResult(String title, String artist, String artworkUrl, String previewUrl, int startMs,
            Integer stage, int score) {
    }

    /** saved 가 거짓이면 저장하지 못한 것이다. rank 와 best 는 회원만 있다. */
    public record Result(boolean saved, boolean member, Integer rank, boolean best, int correctCount,
            int firstStageCount, int skillDelta, List<SongResult> songs) {
    }
}
