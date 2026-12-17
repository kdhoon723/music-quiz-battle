//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

import java.util.List;
import java.util.Map;

/** 세트 상세. 시작하기 전에 정답을 알게 되므로 담긴 곡의 제목은 넣지 않는다. */
public record SetDetail(SetCard card, String description, List<String> tags, boolean mine, boolean liked, boolean playable,
        Map<Song.Difficulty, Integer> difficulty) {
}
