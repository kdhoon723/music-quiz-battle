//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

/** DB 에 있는 곡. */
public record Song(long id, long trackId, String title, String displayTitle, String artist, String displayArtist,
        long artistId, String album, String genre, Category category, Integer releaseYear, String previewUrl,
        String artworkUrl, String storeUrl, boolean active) {

    /** 봇 취향에 쓰는 분류. */
    public enum Category {
        BALLAD, IDOL, ETC
    }

    /** 1초 정답률로 정하는 난이도. */
    public enum Difficulty {
        EASY, NORMAL, HARD
    }
}
