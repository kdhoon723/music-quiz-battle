//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Random;
import java.util.Set;

import org.junit.jupiter.api.Test;

import com.eumjal.game.AnswerJudge;
import com.eumjal.game.DecoyPicker;
import com.eumjal.game.Question;
import com.eumjal.game.Stage;
import com.eumjal.model.BotProfile;
import com.eumjal.model.BotProfile.Trigger;
import com.eumjal.model.Song;

/** 봇은 무작위라서 한 번이 아니라 여러 곡을 시켜 보고 전체 모습을 확인한다. */
class BotBrainTest {

    private static final int SONGS = 4_000;
    private static final RoomSettings SETTINGS = RoomSettings.DEFAULT;

    private record Solved(Stage stage, long delayMs) {
    }

    private final DecoyPicker decoys = new DecoyPicker(Fixtures.set().decoys(), Set.of());
    private final List<BotBrain.Guess> wrong = new ArrayList<>();

    private List<Solved> play(BotProfile profile, Song.Category category) {
        Random random = new Random(11);
        List<Solved> solved = new ArrayList<>();
        for (int i = 0; i < SONGS; i++) {
            BotBrain brain = new BotBrain(profile, random);
            brain.newGame();
            Question question = Fixtures.question(i % Fixtures.TITLES.size(), category);
            brain.newRound(question, SETTINGS, decoys, Set.of());
            AnswerJudge judge = question.judge();
            boolean done = false;
            for (Stage stage : Stage.values()) {
                long before = 0;
                int tries = 0;
                for (BotBrain.Guess guess : done ? List.<BotBrain.Guess>of()
                        : brain.planStage(stage, List.of(), stage == Stage.FOUR).guesses()) {
                    assertTrue(guess.delayMs() > before && guess.delayMs() < Stage.ANSWER_TIME_MS, "차례대로, 시간 안에");
                    assertTrue(++tries <= 3);
                    before = guess.delayMs();
                    if (judge.judge(guess.text()) == AnswerJudge.Verdict.CORRECT) {
                        solved.add(new Solved(stage, guess.delayMs()));
                        done = true;
                    } else {
                        wrong.add(guess);
                    }
                }
            }
        }
        return solved;
    }

    private static double rate(List<Solved> solved, Stage upTo) {
        return solved.stream().filter(s -> s.stage().compareTo(upTo) <= 0).count() / (double) SONGS;
    }

    @Test
    void 많이_들을수록_더_맞히고_봇_실력을_따른다() {
        List<Solved> solved = play(Fixtures.bot(1, 20, 50, 80, 30, 50), Song.Category.ETC);
        assertTrue(rate(solved, Stage.ONE) < rate(solved, Stage.TWO));
        assertEquals(0.80 * 0.85, rate(solved, Stage.FOUR), 0.04, "난이도 보통이면 실력의 85%");
    }

    @Test
    void 답하는_시간은_들쭉날쭉하고_대개_빠른_쪽에_몰린다() {
        List<Long> times = play(Fixtures.bot(1, 90, 90, 90, 30, 50), Song.Category.ETC).stream()
                .filter(s -> s.stage() == Stage.ONE).map(Solved::delayMs).sorted().toList();
        long median = times.get(times.size() / 2);
        double mean = times.stream().mapToLong(Long::longValue).average().orElseThrow();
        assertTrue(times.get(0) > 1_000, "듣고 쓰기까지 1초는 걸린다: " + times.get(0));
        assertTrue(mean > median, "오래 걸리는 쪽으로 꼬리가 길다");
        assertTrue(times.get(times.size() * 9 / 10) - times.get(times.size() / 10) > 2_000, "매번 다르다");
    }

    @Test
    void 좋아하는_분류에서_훨씬_강하다() {
        BotProfile base = Fixtures.bot(3, 15, 30, 45, 30, 50);
        BotProfile fan = new BotProfile(3, base.name(), "", "lp", 15, 30, 45, Song.Category.BALLAD, 25, 30, 900, 4_500,
                50, base.lines());
        assertTrue(rate(play(fan, Song.Category.BALLAD), Stage.ONE) > 2 * rate(play(fan, Song.Category.ETC), Stage.ONE));
    }

    @Test
    void 오답은_다른_노래이거나_자판_오타다() {
        play(Fixtures.bot(1, 20, 40, 60, 70, 50), Song.Category.ETC);
        Set<String> titles = new HashSet<>(Fixtures.TITLES.stream().map(title -> title.replace(" ", "")).toList());
        long songs = wrong.stream().filter(guess -> titles.contains(guess.text().replace(" ", ""))).count();
        assertTrue(songs > wrong.size() * 0.8, songs + "/" + wrong.size());
        assertTrue(songs < wrong.size(), "가끔은 오타도 낸다");
    }

    @Test
    void 준비된_말을_다_쓰기_전에는_같은_말을_하지_않는다() {
        BotBrain brain = new BotBrain(Fixtures.bot(1, 50, 50, 50, 50, 100), new Random(3));
        Set<String> said = new HashSet<>();
        for (int i = 0; i < 3; i++) {
            said.add(brain.react(Trigger.CALLED, 1, "친구", "", null).orElseThrow().text());
        }
        assertEquals(3, said.size());
    }

    @Test
    void 이_방에서_정답을_들은_곡은_사람처럼_기억한다() {
        int first = 0;
        int second = 0;
        for (int i = 0; i < 500; i++) {
            BotBrain brain = new BotBrain(Fixtures.bot(1, 20, 20, 20, 0, 0), new Random(i));
            Question question = Fixtures.question(0, Song.Category.ETC);
            brain.newRound(question, SETTINGS, decoys, Set.of());
            first += brain.knowsSomeday() ? 1 : 0;
            brain.newRound(question, SETTINGS, decoys, Set.of());
            second += brain.knowsSomeday() ? 1 : 0;
        }
        assertNotEquals(first, second);
        assertTrue(second > first * 3, first + " → " + second);
    }
}
