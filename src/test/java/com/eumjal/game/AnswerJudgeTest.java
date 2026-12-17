//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import static com.eumjal.game.AnswerJudge.Verdict.CORRECT;
import static com.eumjal.game.AnswerJudge.Verdict.NEAR;
import static com.eumjal.game.AnswerJudge.Verdict.WRONG;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;

import org.junit.jupiter.api.Test;

class AnswerJudgeTest {

    private final AnswerJudge judge = new AnswerJudge(List.of("밤편지", "Through the Night"), List.of("아이유", "IU"));

    @Test
    void 띄어쓰기와_대소문자와_문장부호와_가수_이름은_달라도_정답이다() {
        for (String input : List.of(" 밤 편지 ", "Through the NIGHT!!", "아이유 밤편지", "밤편지 - IU")) {
            assertEquals(CORRECT, judge.judge(input), input);
        }
    }

    @Test
    void 다른_제목과_일부만_쓴_답과_빈_답은_오답이다() {
        for (String input : List.of("밤양갱", "밤", "아이유", " !? ")) {
            assertEquals(WRONG, judge.judge(input), input);
        }
    }

    @Test
    void 정답이_드러나는_글은_따로_알아본다() {
        assertEquals(NEAR, judge.judge("밤편찌"));
        assertEquals(NEAR, judge.judge("이거 밤편지 아님?"));
        assertTrue(judge.leaks("답은 밤 편 지 ㅋㅋ"));
        assertFalse(judge.leaks("아이유 노래 같은데"));
    }

    @Test
    void 한_글자_제목은_그_글자만_썼을_때만_막는다() {
        AnswerJudge one = new AnswerJudge(List.of("봄"), List.of());
        assertTrue(one.leaks("봄!"));
        assertFalse(one.leaks("봄에 듣기 좋다"));
    }
}
