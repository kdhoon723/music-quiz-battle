//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

import java.util.List;

/** 목록에 보이는 세트 한 장. */
public record SetCard(String code, String title, String ownerNickname, String ownerCharacter, boolean isPublic,
        int songCount, int playCount, int likeCount, List<String> covers) {
}
