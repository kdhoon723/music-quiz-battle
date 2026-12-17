//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import com.eumjal.model.Song;

/** 틀린 답이나 4지선다 보기로 쓸 수 있는 다른 곡. */
public record Decoy(long songId, long artistId, String title, String artist, Integer releaseYear,
        Song.Category category) {
}
