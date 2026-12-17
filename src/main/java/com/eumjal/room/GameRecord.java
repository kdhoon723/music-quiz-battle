//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import java.util.List;

import com.eumjal.game.Stage;

/** 끝난 판 하나. 끝난 뒤 한 번에 저장한다. 혼자 연습이면 roomId 가 null 이다. player 와 round 는 목록에서의 순서(0부터)다. */
public record GameRecord(String shareCode, Long roomId, long setId, Long rematchOf, RoomSettings settings,
        long startedAt, long endedAt, List<Player> players, List<Round> rounds, List<Answer> answers,
        List<Chat> chats) {

    public enum PlayerType {
        USER, GUEST, BOT
    }

    public enum ChatKind {
        CHAT, REACTION
    }

    public record Player(PlayerType type, Long userId, Long botId, String nickname, String characterCode, int score,
            int correctCount, int rank, int skillDelta) {
    }

    /** people 은 이 문제를 끝까지 함께한 사람 수(봇 제외). 곡 난이도 계산에 쓴다. */
    public record Round(long songId, int startMs, int people) {
    }

    public record Answer(int round, int player, Stage stage, String text, boolean correct, int elapsedMs, int score) {
    }

    public record Chat(int round, int player, ChatKind kind, String content, long sentAt) {
    }
}
