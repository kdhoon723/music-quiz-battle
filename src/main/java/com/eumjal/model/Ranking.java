//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

import java.util.List;

/** 세트의 혼자 연습 순위. mine 은 순위에 없으면 null 이다. songCount 는 겨루는 곡 수. */
public record Ranking(int songCount, List<Row> top, Row mine) {

    public record Row(int rank, String nickname, String characterCode, int score, boolean me) {
    }
}
