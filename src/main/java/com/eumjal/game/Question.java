//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import java.util.List;

import com.eumjal.model.Song;

/** 문제 한 개. title 은 화면에 보일 제목, answers 는 정답으로 인정할 제목들이다. */
public record Question(long songId, long artistId, String title, String originalTitle, String artist,
        String originalArtist, Integer releaseYear, Song.Category category, Song.Difficulty difficulty,
        String previewUrl, int startMs, String artworkUrl, String storeUrl, List<String> answers) {

    public AnswerJudge judge() {
        return new AnswerJudge(answers, List.of(artist, originalArtist));
    }
}
