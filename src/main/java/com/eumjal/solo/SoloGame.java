//20241476-김도훈-(2026-12-17)
package com.eumjal.solo;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Random;

import com.eumjal.game.AnswerJudge;
import com.eumjal.game.Question;
import com.eumjal.game.Skill;
import com.eumjal.game.Stage;
import com.eumjal.model.User;
import com.eumjal.music.ItunesSong;
import com.eumjal.room.GameRecord;
import com.eumjal.room.RoomSet;
import com.eumjal.room.RoomSettings;
import com.eumjal.util.ApiException;
import com.eumjal.util.Codes;

/**
 * 혼자 연습 한 판. 곡마다 준비 → 듣기 → 정답 공개를 되풀이한다. 시간이 지나도 저절로 넘어가지 않는다.
 *
 * 요청에는 몇 번째 곡인지가 붙어 온다. 버튼을 두 번 누르거나 늦게 온 요청은 지난 곡의 것이라 아무 일도 하지 않는다.
 * 여러 요청이 겹치지 않게 부르는 쪽(SoloService)이 이 객체를 잠근다.
 */
public final class SoloGame {

    public enum Phase {
        READY, LISTENING, REVEAL, FINISHED
    }

    /** 순위는 같은 곡 수끼리 겨뤄야 하므로 고르지 않고 정해 둔다. 세트가 더 작으면 모든 곡을 낸다. */
    public static final int SONG_COUNT = 10;
    /** 듣기를 누르고 소리가 나기까지. 대답이 오가는 시간 때문에 첫 소리가 잘리지 않게 한다. */
    static final int LEAD_MS = 500;
    private static final int TRIES = RoomSettings.AnswerMode.TEXT.tries();
    private static final int MAX_TEXT = 100;

    private final String id = Codes.random(24);
    private final RoomSet set;
    private final User user;
    private final String nickname;
    private final String characterCode;
    private final List<Question> questions;
    private final long startedAt;

    private Phase phase = Phase.READY;
    private int round;
    private AnswerJudge judge;
    private Stage stage;
    private long startAt;
    private int triesLeft;
    private final List<SoloView.Wrong> wrong = new ArrayList<>();

    private final List<GameRecord.Answer> answers = new ArrayList<>();
    /** 끝난 곡마다 맞힌 답. 못 맞혔으면 null 이다. */
    private final List<GameRecord.Answer> solved = new ArrayList<>();

    /** user 가 null 이면 손님이다. */
    public SoloGame(RoomSet set, User user, String nickname, String characterCode, long now, Random random) {
        this.set = set;
        this.user = user;
        this.nickname = nickname;
        this.characterCode = characterCode;
        this.startedAt = now;
        List<Question> shuffled = new ArrayList<>(set.questions());
        Collections.shuffle(shuffled, random);
        this.questions = List.copyOf(shuffled.subList(0, songCount(shuffled.size())));
        this.judge = question().judge();
    }

    /** 이 크기의 세트로 할 때 나오는 곡 수. */
    public static int songCount(int setSize) {
        return Math.min(SONG_COUNT, setSize);
    }

    /** 노래를 들려주기 시작한다. 처음은 1초이고, 듣는 중이면 바로 다음 단계만 된다. */
    public void listen(int requestRound, int seconds, long now) {
        if (isStale(requestRound) || phase != Phase.READY && phase != Phase.LISTENING) {
            return;
        }
        int next = phase == Phase.READY ? 0 : stage.ordinal() + 1;
        if (next >= Stage.values().length || Stage.values()[next].getSeconds() != seconds) {
            return;
        }
        phase = Phase.LISTENING;
        stage = Stage.values()[next];
        startAt = now + LEAD_MS;
        triesLeft = TRIES;
    }

    public void answer(int requestRound, String input, long now) {
        if (isStale(requestRound) || phase != Phase.LISTENING) {
            return;
        }
        String text = input == null ? "" : input.strip();
        if (text.isEmpty() || text.length() > MAX_TEXT) {
            throw new ApiException(400, "text", "1~" + MAX_TEXT + "자로 써 주세요");
        }
        if (triesLeft == 0) {
            throw new ApiException(409, "text", "이 단계에서 쓸 수 있는 답을 다 썼어요");
        }
        int elapsed = (int) Math.min(Integer.MAX_VALUE, Math.max(0, now - startAt));
        AnswerJudge.Verdict verdict = judge.judge(text);
        boolean correct = verdict == AnswerJudge.Verdict.CORRECT;
        GameRecord.Answer answer = new GameRecord.Answer(round, 0, stage, text, correct, elapsed,
                correct ? stage.score(elapsed) : 0);
        answers.add(answer);
        if (correct) {
            reveal(answer);
            return;
        }
        triesLeft--;
        wrong.add(new SoloView.Wrong(text, verdict == AnswerJudge.Verdict.NEAR));
        if (triesLeft == 0 && stage == Stage.FOUR) {
            reveal(null);
        }
    }

    /** 모르겠어, 정답 보기. */
    public void giveUp(int requestRound) {
        if (!isStale(requestRound) && (phase == Phase.READY || phase == Phase.LISTENING)) {
            reveal(null);
        }
    }

    private void reveal(GameRecord.Answer answer) {
        phase = Phase.REVEAL;
        solved.add(answer);
    }

    /** 다음 곡으로 간다. 방금 마지막 곡이 끝났으면 참을 돌려준다. */
    public boolean next(int requestRound) {
        if (isStale(requestRound) || phase != Phase.REVEAL) {
            return false;
        }
        if (round + 1 == questions.size()) {
            phase = Phase.FINISHED;
            return true;
        }
        round++;
        phase = Phase.READY;
        stage = null;
        triesLeft = 0;
        wrong.clear();
        judge = question().judge();
        return false;
    }

    private boolean isStale(int requestRound) {
        return requestRound != round + 1;
    }

    private Question question() {
        return questions.get(round);
    }

    public String getId() {
        return id;
    }

    public long getSetId() {
        return set.id();
    }

    public Long getUserId() {
        return user == null ? null : user.id();
    }

    public int getTotal() {
        return questions.size();
    }

    private int score() {
        return solved.stream().mapToInt(answer -> answer == null ? 0 : answer.score()).sum();
    }

    private int correctCount() {
        return (int) solved.stream().filter(answer -> answer != null).count();
    }

    private int skillDelta() {
        if (user == null) {
            return 0;
        }
        int sum = 0;
        for (int i = 0; i < solved.size(); i++) {
            sum += Skill.change(questions.get(i).difficulty(), solved.get(i) != null);
        }
        return sum;
    }

    /** 끝난 판을 저장할 모양으로 바꾼다. 방이 없으므로 방 번호는 비운다. */
    public GameRecord record(long now) {
        GameRecord.Player player = new GameRecord.Player(
                user == null ? GameRecord.PlayerType.GUEST : GameRecord.PlayerType.USER, getUserId(), null, nickname,
                characterCode, score(), correctCount(), 1, skillDelta());
        return new GameRecord(Codes.share(), null, set.id(), null, RoomSettings.DEFAULT, startedAt, now,
                List.of(player),
                questions.stream().map(song -> new GameRecord.Round(song.songId(), song.startMs(), 1)).toList(),
                List.copyOf(answers), List.of());
    }

    public SoloView.Result result(boolean saved, Integer rank, boolean best) {
        List<SoloView.SongResult> songs = new ArrayList<>();
        for (int i = 0; i < questions.size(); i++) {
            Question song = questions.get(i);
            GameRecord.Answer answer = solved.get(i);
            songs.add(new SoloView.SongResult(song.title(), song.artist(),
                    ItunesSong.artworkSize(song.artworkUrl(), 300), song.previewUrl(), song.startMs(),
                    answer == null ? null : answer.stage().getSeconds(), answer == null ? 0 : answer.score()));
        }
        return new SoloView.Result(saved, user != null, rank, best, correctCount(),
                (int) solved.stream().filter(answer -> answer != null && answer.stage() == Stage.ONE).count(),
                skillDelta(), songs);
    }

    public SoloView view(long now, String blurCover, SoloView.Result result) {
        Question song = question();
        SoloView.Reveal reveal = null;
        if (phase == Phase.REVEAL) {
            GameRecord.Answer answer = solved.get(round);
            reveal = new SoloView.Reveal(song.title(), song.originalTitle(), song.artist(), song.releaseYear(),
                    ItunesSong.artworkSize(song.artworkUrl(), 600), song.storeUrl(),
                    answer == null ? null : answer.stage().getSeconds(), answer == null ? 0 : answer.score());
        }
        return new SoloView(id, set.code(), set.title(), phase, round + 1, questions.size(), score(),
                song.previewUrl(), song.startMs(), blurCover, stage == null ? null : stage.getSeconds(),
                stage == null ? null : now - startAt, triesLeft, List.copyOf(wrong), reveal, result);
    }

    String currentCover() {
        return question().artworkUrl();
    }
}
