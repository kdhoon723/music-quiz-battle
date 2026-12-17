//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

import java.util.List;

/** 만든 사람만 보는 고치기용 세트. */
public record SetDraft(String code, String title, String description, boolean isPublic, List<String> tags,
        boolean playable, List<Item> items) {

    /**
     * commonAliases 는 모든 세트에서 쓰는 정답, aliases 는 이 세트에만 넣은 정답이다.
     * needsKorean 이면 한글로 쓴 답이 오답이 된다.
     */
    public record Item(long trackId, String title, String originalTitle, String artist, Integer releaseYear,
            String artworkUrl, String previewUrl, boolean active, int startMs, List<String> commonAliases,
            List<String> aliases, boolean needsKorean) {
    }
}
