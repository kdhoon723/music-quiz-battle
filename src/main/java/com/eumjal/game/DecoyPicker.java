//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Set;
import java.util.random.RandomGenerator;

/** 정답과 헷갈릴 만한 곡을 고른다. 같은 가수, 비슷한 제목, 비슷한 시기일수록 잘 뽑힌다. */
public final class DecoyPicker {

    private static final int CANDIDATES = 10;

    private record Scored(Decoy decoy, double score) {
    }

    private final List<Decoy> songs;
    private final Set<Long> inSet;

    /** inSet 은 지금 하는 세트에 든 곡. 세트 분위기에 맞는 오답이 더 그럴듯하다. */
    public DecoyPicker(List<Decoy> songs, Set<Long> inSet) {
        this.songs = List.copyOf(songs);
        this.inSet = Set.copyOf(inSet);
    }

    /** excluded 에 든 곡과 정답처럼 읽히는 제목은 고르지 않는다. 겹치지 않게 최대 count 개. */
    public List<Decoy> pick(Question question, Set<Long> excluded, int count, RandomGenerator random) {
        AnswerJudge judge = question.judge();
        List<Scored> pool = new ArrayList<>(songs.stream()
                .filter(song -> song.songId() != question.songId() && !excluded.contains(song.songId()))
                .filter(song -> !judge.leaks(song.title()))
                .map(song -> new Scored(song, score(question, song)))
                .sorted(Comparator.comparingDouble(Scored::score).reversed()).limit(CANDIDATES).toList());
        List<Decoy> picked = new ArrayList<>();
        while (picked.size() < count && !pool.isEmpty()) {
            double ticket = random.nextDouble() * pool.stream().mapToDouble(Scored::score).sum();
            int index = 0;
            while (index < pool.size() - 1 && (ticket -= pool.get(index).score()) > 0) {
                index++;
            }
            Decoy chosen = pool.remove(index).decoy();
            if (picked.stream().noneMatch(song -> song.title().equals(chosen.title()))) {
                picked.add(chosen);
            }
        }
        return picked;
    }

    private double score(Question question, Decoy song) {
        double score = 0.3;
        if (song.artistId() == question.artistId()) {
            score += 3;
        }
        if (HangulKeys.similarity(AnswerNormalizer.normalize(song.title()),
                AnswerNormalizer.normalize(question.title())) >= 0.5) {
            score += 2;
        }
        // 보기 넷 중 하나만 한글이면 듣지 않아도 답을 안다
        if (TitleAliases.hasHangul(song.title()) == TitleAliases.hasHangul(question.title())) {
            score += 2;
        }
        if (inSet.contains(song.songId())) {
            score += 2;
        }
        if (song.category() == question.category()) {
            score += 1;
        }
        if (song.releaseYear() != null && question.releaseYear() != null
                && Math.abs(song.releaseYear() - question.releaseYear()) <= 2) {
            score += 1;
        }
        return score;
    }
}
