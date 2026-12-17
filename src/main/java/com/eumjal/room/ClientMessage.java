//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

/** 브라우저가 보내는 메시지. type 에 따라 쓰는 칸이 다르고, 나머지는 null 이다. */
public record ClientMessage(String type, Long clientTime, String token, String nickname, String characterCode,
        Boolean ready, Boolean force, Integer round, String text, Long botId, String setCode, RoomSettings settings) {
}
