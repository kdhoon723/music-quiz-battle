//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import java.util.List;
import java.util.Locale;

import com.eumjal.util.Json;
import com.google.gson.JsonObject;

/** 서버가 보내는 메시지. JSON 의 type 은 record 이름을 대문자로 쓴 것이다. */
sealed interface ServerMessage {

    default String toJson() {
        JsonObject json = Json.GSON.toJsonTree(this).getAsJsonObject();
        json.addProperty("type", getClass().getSimpleName().toUpperCase(Locale.ROOT));
        return Json.GSON.toJson(json);
    }

    record SetInfo(String code, String title, int songCount, List<String> covers) {
    }

    record PlayerInfo(int id, String nickname, String characterCode, GameRecord.PlayerType playerType, Long botId,
            String persona, boolean ready, boolean connected, boolean playing, boolean solved, int score) {
    }

    /** 방 전체 모습. 들어오고 나가거나 설정이 바뀔 때마다 통째로 보낸다. */
    record State(String code, Room.Phase phase, int hostId, SetInfo set, RoomSettings settings,
            List<PlayerInfo> players) implements ServerMessage {
    }

    /** token 은 다시 연결할 때 같은 자리로 돌아오는 열쇠. 본인에게만 보낸다. */
    record Joined(int playerId, String token, int triesLeft, boolean solved) implements ServerMessage {
    }

    record Prepare(int round, int total, String previewUrl, int startMs, String blurCover, List<String> choices)
            implements ServerMessage {
    }

    /** 시각은 모두 서버 시계다. 브라우저는 TIME 으로 잰 차이만큼 고쳐서 튼다. */
    record Play(int round, int stage, long startAt, int durationMs, long answerUntil, int tries)
            implements ServerMessage {
    }

    /** text 가 null 이면 볼 수 없는 답이다. near 는 본인에게만 알린다. */
    record Wrong(int playerId, String text, boolean near, Integer triesLeft) implements ServerMessage {
    }

    record Correct(int playerId, int stage, int score, int total, int elapsedMs) implements ServerMessage {
    }

    /** hidden 이면 정답이 들어 있어 아직 못 맞힌 사람에게는 가지 않은 채팅이다. */
    record Chat(int playerId, String text, boolean hidden) implements ServerMessage {
    }

    record Reaction(int playerId, String text) implements ServerMessage {
    }

    record RoundResult(int playerId, Integer stage, int elapsedMs, int score, int total) {
    }

    record Reveal(int round, int total, String title, String originalTitle, String artist, Integer releaseYear, String artworkUrl,
            String storeUrl, List<RoundResult> results, long nextAt) implements ServerMessage {
    }

    record Ranking(int playerId, String nickname, String characterCode, GameRecord.PlayerType playerType, int rank,
            int score, int correctCount, int firstStageCount, int averageMs, int skillDelta) {
    }

    record BestMoment(int playerId, String nickname, String title, int stage, int elapsedMs) {
    }

    /** solvedBy 는 이 곡을 맞힌 사람들의 자리 번호다. */
    record PlayedSong(String title, String artist, String artworkUrl, String storeUrl, List<Integer> solvedBy) {
    }

    record Finished(List<Ranking> ranking, Integer championId, BestMoment bestMoment, List<PlayedSong> songs)
            implements ServerMessage {
    }

    record Saved(String shareCode) implements ServerMessage {
    }

    record Error(String message, String field) implements ServerMessage {
    }

    record Closed(String message) implements ServerMessage {
    }
}
