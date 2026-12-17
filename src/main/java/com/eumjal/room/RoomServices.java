//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import java.util.function.Consumer;

/** 방이 바깥에 맡기는 일. 모두 방의 잠금 밖에서 천천히 처리한다. */
public interface RoomServices {

    /** 흐린 표지로 쓸 아주 작은 그림(data URI). 아직 받지 못했으면 null. */
    String blurCover(String artworkUrl);

    void gameStarted(Room room);

    /** 저장이 끝나면 판 번호를, 실패하면 null 을 넘긴다. */
    void gameFinished(GameRecord record, Consumer<Long> done);

    void closed(Room room);
}
