//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import java.util.Collection;
import java.util.Set;
import java.util.stream.Collectors;

/** 한 곡의 채점. 사람과 봇의 답, 채팅의 정답 새기를 모두 여기서 가린다. */
public final class AnswerJudge {

    /** 이 이상 비슷하면 오타로 본다. 정답은 아니지만 남에게 보여 주면 정답이 드러난다. */
    private static final double NEAR = 0.8;

    public enum Verdict {
        CORRECT, NEAR, WRONG
    }

    private final Set<String> answers;
    private final Set<String> artists;

    public AnswerJudge(Collection<String> aliases, Collection<String> artists) {
        this.answers = normalized(aliases);
        this.artists = normalized(artists);
    }

    private static Set<String> normalized(Collection<String> texts) {
        return texts.stream().map(AnswerNormalizer::normalize).filter(text -> !text.isEmpty())
                .collect(Collectors.toUnmodifiableSet());
    }

    public Verdict judge(String input) {
        String text = AnswerNormalizer.normalize(input);
        if (answers.contains(text)) {
            return Verdict.CORRECT;
        }
        for (String artist : artists) {
            // "아이유 밤편지", "밤편지 아이유" 도 제목을 맞힌 것이다
            if (text.startsWith(artist) && answers.contains(text.substring(artist.length()))
                    || text.endsWith(artist) && answers.contains(text.substring(0, text.length() - artist.length()))) {
                return Verdict.CORRECT;
            }
        }
        for (String answer : answers) {
            if (answer.length() > 1
                    && (text.contains(answer) || HangulKeys.similarity(text, answer) >= NEAR)) {
                return Verdict.NEAR;
            }
        }
        return Verdict.WRONG;
    }

    /** 아직 못 맞힌 사람이 보면 안 되는 글인가. */
    public boolean leaks(String text) {
        return judge(text) != Verdict.WRONG;
    }
}
