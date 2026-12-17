//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import java.util.ArrayList;
import java.util.Collections;
import java.util.EnumMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Random;
import java.util.Set;

import com.eumjal.game.AnswerJudge;
import com.eumjal.game.Decoy;
import com.eumjal.game.DecoyPicker;
import com.eumjal.game.HangulKeys;
import com.eumjal.game.Question;
import com.eumjal.game.Stage;
import com.eumjal.game.TitleAliases;
import com.eumjal.model.BotProfile;
import com.eumjal.model.BotProfile.Trigger;

/**
 * 봇 한 명의 머리. 방이나 통신을 모르고, "언제 무엇을 할지"만 정한다.
 *
 * 사람처럼 보이게 하는 규칙
 * - 곡마다 아는 정도를 한 번만 정한다. 그래서 1초에 모르던 곡이 2초에 떠오르고, 말과 결과가 어긋나지 않는다.
 * - 답하는 시간 = 떠올리는 시간(대개 빠르고 가끔 아주 늦음) + 글자 수만큼의 타자 시간.
 * - 답을 치는 동안에는 채팅하지 않는다.
 * - 모를 때만 틀린 답을 치고, 그 답은 정답과 헷갈릴 만한 곡이다.
 * - 한 번 한 말은 준비된 말을 다 쓸 때까지 다시 하지 않는다.
 */
final class BotBrain {

    /** 단계가 시작되고 delayMs 뒤에 할 일. artist 는 틀린 답일 때 그 곡의 가수다. */
    record Guess(long delayMs, String text, String artist) {
    }

    record Say(long delayMs, String text) {
    }

    record StagePlan(List<Guess> guesses, Optional<Say> say) {
    }

    private static final int LAST_ANSWER_MS = Stage.ANSWER_TIME_MS - 400;
    /** 들은 소리가 무엇인지 알아차리는 데 사람이 최소한 쓰는 시간. */
    private static final int MIN_LISTEN_MS = 600;
    private static final double TYPO_RATE = 0.07;

    private final BotProfile profile;
    private final Random random;
    private final Map<Trigger, List<String>> unused = new EnumMap<>(Trigger.class);
    private final Set<Long> heard = new HashSet<>();

    private double form = 1;
    private Question question;
    private AnswerJudge judge;
    private List<Decoy> wrongIdeas = List.of();
    private Stage knowsAt;
    /** 앞 단계에서 떠올랐지만 시간 안에 못 친 상태. 다음 단계가 시작되자마자 친다. */
    private boolean onTongue;

    BotBrain(BotProfile profile, Random random) {
        this.profile = profile;
        this.random = random;
    }

    BotProfile profile() {
        return profile;
    }

    /** 사람처럼 판마다 컨디션이 조금 다르다. */
    void newGame() {
        form = clamp(1 + random.nextGaussian() * 0.1, 0.75, 1.25);
    }

    void newRound(Question next, RoomSettings settings, DecoyPicker decoys, Set<Long> playedSongs) {
        question = next;
        judge = next.judge();
        onTongue = false;
        double luck = random.nextDouble();
        knowsAt = settings.stageMode().stages().stream()
                .filter(stage -> luck < chance(stage, settings.botLevel())).findFirst().orElse(null);
        wrongIdeas = new ArrayList<>(decoys.pick(next, playedSongs, 3, random));
        heard.add(next.songId());
    }

    boolean knowsSomeday() {
        return knowsAt != null;
    }

    private double chance(Stage stage, RoomSettings.BotLevel level) {
        double skill = switch (stage) {
            case ONE -> profile.skill1s();
            case TWO -> profile.skill2s();
            case FOUR -> profile.skill4s();
        };
        if (profile.favCategory() != null && profile.favCategory() == question.category()) {
            skill += profile.favBonus();
        }
        double byDifficulty = switch (question.difficulty()) {
            case EASY -> 1;
            case NORMAL -> 0.85;
            case HARD -> 0.6;
        };
        double chance = skill / 100 * byDifficulty * level.factor() * form;
        // 이 방에서 정답을 들은 곡은 사람도 거의 기억한다
        return clamp(heard.contains(question.songId()) ? Math.max(chance, 0.85) : chance, 0, 0.97);
    }

    /** choices 는 4지선다에서 아직 고를 수 있는 보기. 직접 쓰기면 빈 목록이다. */
    StagePlan planStage(Stage stage, List<String> choices, boolean lastStage) {
        List<Guess> guesses = new ArrayList<>();
        if (onTongue || stage == knowsAt) {
            planCorrect(guesses, choices, lastStage);
        } else if (chance(profile.wrongRate() * eagerness(stage))) {
            planWrong(guesses, choices, between(1_800, 7_500));
            if (choices.isEmpty() && chance(25)) {
                planWrong(guesses, choices, guesses.isEmpty() ? 5_000 : guesses.get(0).delayMs() + between(1_500, 4_000));
            }
        }
        return new StagePlan(guesses, planTalk(stage, guesses));
    }

    /** 짧게 들었을 때보다 많이 들었을 때 틀린 답이라도 던져 본다. */
    private static double eagerness(Stage stage) {
        return switch (stage) {
            case ONE -> 0.45;
            case TWO -> 0.7;
            case FOUR -> 0.9;
        };
    }

    private void planCorrect(List<Guess> guesses, List<String> choices, boolean lastStage) {
        String answer = choices.isEmpty() ? writeAnswer()
                : choices.stream().filter(choice -> choice.equals(question.title())).findFirst().orElseThrow();
        long recall = onTongue ? between(300, 1_500) : recallMs();
        long at = recall + (choices.isEmpty() ? typingMs(answer) : between(250, 900));
        if (at > LAST_ANSWER_MS) {
            if (!lastStage) {
                onTongue = true;
                return;
            }
            at = between(LAST_ANSWER_MS - 1_500, LAST_ANSWER_MS);
        }
        onTongue = false;
        if (choices.isEmpty() && at > 4_500 && chance(profile.wrongRate() * 0.35)) {
            planWrong(guesses, choices, between(1_500, (int) at - 2_500));
        }
        if (choices.isEmpty() && at < LAST_ANSWER_MS - 2_500 && random.nextDouble() < TYPO_RATE) {
            String typo = mistype(answer);
            if (judge.judge(typo) != AnswerJudge.Verdict.CORRECT) {
                guesses.add(new Guess(at, typo, question.artist()));
                at += between(900, 1_400) + typingMs(answer) / 2;
            }
        }
        guesses.add(new Guess(Math.min(at, LAST_ANSWER_MS), answer, question.artist()));
    }

    private void planWrong(List<Guess> guesses, List<String> choices, long earliest) {
        String text;
        String artist = "";
        if (!choices.isEmpty()) {
            List<String> wrong = choices.stream().filter(choice -> !choice.equals(question.title())).toList();
            if (wrong.isEmpty()) {
                return;
            }
            text = wrong.get(random.nextInt(wrong.size()));
        } else {
            if (wrongIdeas.isEmpty()) {
                return;
            }
            Decoy idea = wrongIdeas.remove(0);
            text = casual(idea.title());
            artist = idea.artist();
        }
        long at = earliest + (choices.isEmpty() ? typingMs(text) / 2 : 0);
        if (at <= LAST_ANSWER_MS) {
            guesses.add(new Guess(at, text, artist));
        }
    }

    /** 단계 앞부분에 할 혼잣말. 답을 치기 시작하기 전에 다 칠 수 있을 때만 한다. */
    private Optional<Say> planTalk(Stage stage, List<Guess> guesses) {
        if (!chance(profile.chattiness() * 0.3)) {
            return Optional.empty();
        }
        boolean offGenre = profile.favCategory() != null && profile.favCategory() != question.category();
        boolean feelsKnown = knowsAt != null && knowsAt.ordinal() <= stage.ordinal() + 1;
        Trigger mood = feelsKnown ? Trigger.KNOW : offGenre && chance(50) ? Trigger.OFF_GENRE : Trigger.LOST;
        if (stage == Stage.ONE && chance(25)) {
            mood = Trigger.ROUND_START;
        }
        long start = between(900, 4_500);
        Optional<String> line = line(mood, "", "", stage);
        if (line.isEmpty()) {
            return Optional.empty();
        }
        long at = start + typingMs(line.get());
        boolean busy = guesses.stream().anyMatch(guess -> at > guess.delayMs() - typingMs(guess.text()) && start < guess.delayMs());
        return busy || at > LAST_ANSWER_MS ? Optional.empty() : Optional.of(new Say(at, line.get()));
    }

    /** 일이 생겼을 때 한마디. weight 는 그 상황에서 말이 나올 만한 정도(0~1)다. */
    Optional<Say> react(Trigger trigger, double weight, String nickname, String artist, Stage stage) {
        if (!chance(trigger == Trigger.CALLED ? weight * 100 : profile.chattiness() * weight)) {
            return Optional.empty();
        }
        return line(trigger, nickname, artist, stage)
                .map(text -> new Say(between(500, 1_600) + typingMs(text), text));
    }

    private Optional<String> line(Trigger trigger, String nickname, String artist, Stage stage) {
        List<String> all = profile.lines().getOrDefault(trigger, List.of());
        if (all.isEmpty()) {
            return Optional.empty();
        }
        List<String> left = unused.computeIfAbsent(trigger, key -> new ArrayList<>());
        if (left.isEmpty()) {
            left.addAll(all);
            Collections.shuffle(left, random);
        }
        for (int i = left.size() - 1; i >= 0; i--) {
            String line = left.get(i);
            if (line.contains("{artist}") && artist.isEmpty() || line.contains("{nickname}") && nickname.isEmpty()) {
                continue;
            }
            left.remove(i);
            return Optional.of(laugh(line.replace("{nickname}", nickname).replace("{artist}", artist)
                    .replace("{stage}", stage == null ? "1" : String.valueOf(stage.getSeconds()))));
        }
        return Optional.empty();
    }

    /** "ㅋㅋ" 의 길이를 매번 조금씩 다르게 한다. */
    private String laugh(String line) {
        return line.contains("ㅋㅋ") ? line.replaceFirst("ㅋ{2,}", "ㅋ".repeat(random.nextInt(2, 6))) : line;
    }

    /** 로그 정규 분포. 대부분 빠른 쪽에 몰리고 가끔 한참 걸린다. speed 최소·최대는 대략 앞뒤 5% 지점이다. */
    private long recallMs() {
        double low = Math.log(Math.max(profile.speedMinMs(), 1));
        double high = Math.log(Math.max(profile.speedMaxMs(), profile.speedMinMs() + 1));
        double ms = Math.exp((low + high) / 2 + random.nextGaussian() * (high - low) / 3.3);
        return Math.max(MIN_LISTEN_MS, Math.round(ms));
    }

    private long typingMs(String text) {
        double perKey = 60 + profile.speedMinMs() / 40.0;
        return Math.round(HangulKeys.toKeys(text).length() * perKey * clamp(1 + random.nextGaussian() * 0.15, 0.6, 1.6));
    }

    private String writeAnswer() {
        List<String> plain = question.answers().stream().filter(answer -> !answer.matches(".*[(\\[].*")).toList();
        List<String> korean = plain.stream().filter(TitleAliases::hasHangul).toList();
        List<String> pool = !korean.isEmpty() && !chance(10) ? korean : plain.isEmpty() ? List.of(question.title()) : plain;
        String answer = casual(pool.get(random.nextInt(pool.size())));
        return judge.judge(answer) == AnswerJudge.Verdict.CORRECT ? answer : question.title();
    }

    /** 급하게 칠 때처럼 대문자와 띄어쓰기, 문장부호를 대충 쓴다. */
    private String casual(String title) {
        String text = title.replaceAll("\\s*[(\\[].*?[)\\]]", "").strip();
        if (text.isEmpty()) {
            text = title;
        }
        if (chance(85)) {
            text = text.toLowerCase(Locale.ROOT);
        }
        if (chance(70)) {
            text = text.replaceAll("[,.!?'’]", "");
        }
        return TitleAliases.hasHangul(text) && chance(45) ? text.replace(" ", "") : text;
    }

    /** 자판에서 실제로 나오는 오타. 옆 글쇠와 순서가 바뀌거나, 하나를 빼먹거나, 두 번 누른다. */
    private String mistype(String text) {
        StringBuilder keys = new StringBuilder(HangulKeys.toKeys(text));
        if (keys.length() < 3) {
            return text;
        }
        int at = random.nextInt(1, keys.length() - 1);
        switch (random.nextInt(3)) {
            case 0 -> {
                char moved = keys.charAt(at);
                keys.setCharAt(at, keys.charAt(at + 1));
                keys.setCharAt(at + 1, moved);
            }
            case 1 -> keys.deleteCharAt(at);
            default -> keys.insert(at, keys.charAt(at));
        }
        return HangulKeys.fromKeys(keys.toString());
    }

    private boolean chance(double percent) {
        return random.nextDouble() * 100 < percent;
    }

    private long between(int from, int to) {
        return to <= from ? from : random.nextInt(from, to);
    }

    private static double clamp(double value, double min, double max) {
        return Math.max(min, Math.min(max, value));
    }
}
