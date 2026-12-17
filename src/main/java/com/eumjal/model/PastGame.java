//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

import java.util.List;

/** 지난 판 한 줄. setCode 는 세트가 지워졌으면 null, others 는 같이 한 사람들이고 혼자 연습이면 비어 있다. */
public record PastGame(String setCode, String setTitle, List<String> covers, long endedAt, boolean solo, int rank,
        int score, int correctCount, int songCount, List<String> others) {
}
