//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import java.util.ArrayList;
import java.util.List;

import com.eumjal.game.Stage;

/** 방의 자리 하나. 사람이면 token 과 connection 이, 봇이면 brain 이 있다. 방의 잠금 안에서만 만진다. */
final class Seat {

    final int id;
    final String token;
    final Long userId;
    final BotBrain brain;
    String nickname;
    String characterCode;

    Connection connection;
    long disconnectedAt;
    boolean ready;

    /** 이번 판에 참가 중인가. 도중에 들어온 사람은 다음 곡부터 참가한다. */
    boolean playing;
    int score;
    int correctCount;
    int skillDelta;

    boolean loaded;
    int triesLeft;
    Stage solvedStage;
    int roundScore;
    int solvedMs;
    final List<String> triedChoices = new ArrayList<>();

    /** 봇이 답을 치고 있는 시간. 이 사이에는 채팅하지 않는다. */
    long typingFrom;
    long typingUntil;
    int pendingGuesses;

    private long windowStart;
    private int actions;
    private long chatWindowStart;
    private int chats;

    Seat(int id, String token, Long userId, BotBrain brain, String nickname, String characterCode) {
        this.id = id;
        this.token = token;
        this.userId = userId;
        this.brain = brain;
        this.nickname = nickname;
        this.characterCode = characterCode;
    }

    boolean isBot() {
        return brain != null;
    }

    boolean isConnected() {
        return isBot() || connection != null;
    }

    boolean isActiveHuman() {
        return !isBot() && connection != null && playing;
    }

    boolean hasSolved() {
        return solvedStage != null;
    }

    GameRecord.PlayerType type() {
        return isBot() ? GameRecord.PlayerType.BOT
                : userId != null ? GameRecord.PlayerType.USER : GameRecord.PlayerType.GUEST;
    }

    void resetRound() {
        loaded = false;
        triesLeft = 0;
        solvedStage = null;
        roundScore = 0;
        solvedMs = 0;
        pendingGuesses = 0;
        typingFrom = 0;
        typingUntil = 0;
        triedChoices.clear();
    }

    /** 도배를 막는다. 10초에 40번까지. */
    boolean allowAction(long now) {
        if (now - windowStart > 10_000) {
            windowStart = now;
            actions = 0;
        }
        return ++actions <= 40;
    }

    /** 채팅과 반응은 5초에 8번까지. */
    boolean allowChat(long now) {
        if (now - chatWindowStart > 5_000) {
            chatWindowStart = now;
            chats = 0;
        }
        return ++chats <= 8;
    }
}
