//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import java.util.List;

import com.eumjal.game.Decoy;
import com.eumjal.game.Question;

/** 방에서 쓸 세트. 문제와 틀린 답 후보까지 미리 읽어 둔다. */
public record RoomSet(long id, String code, String title, List<String> covers, List<String> tags, List<Question> questions,
        List<Decoy> decoys) {
}
