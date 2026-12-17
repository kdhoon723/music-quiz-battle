//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

/** DB 에 있는 곡. */
public record Song(long id, long trackId, String title, String displayTitle, String artist, String displayArtist,
        long artistId, String album, String genre, Category category, Integer releaseYear, String previewUrl,
        String artworkUrl, String storeUrl, boolean active) {

    /** 봇 취향에 쓰는 분류. */
    public enum Category {
        BALLAD("발라드"), IDOL("아이돌"), ETC("기타");

        private final String label;

        Category(String label) {
            this.label = label;
        }

        public String getLabel() {
            return label;
        }
    }

    /** 1초 정답률로 정하는 난이도. */
    public enum Difficulty {
        EASY("쉬움"), NORMAL("보통"), HARD("어려움");

        private final String label;

        Difficulty(String label) {
            this.label = label;
        }

        public String getLabel() {
            return label;
        }
    }
}
