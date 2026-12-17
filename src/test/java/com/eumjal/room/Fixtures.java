//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import java.util.ArrayList;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

import com.eumjal.game.Decoy;
import com.eumjal.game.Question;
import com.eumjal.model.BotProfile;
import com.eumjal.model.BotProfile.Trigger;
import com.eumjal.model.Song;

/** 테스트용 세트와 봇. */
final class Fixtures {

    static final List<String> TITLES = List.of("밤편지", "사건의 지평선", "첫눈처럼 너에게 가겠다", "예뻤어", "좋은 날", "거리에서", "취중진담",
            "너의 의미");

    private Fixtures() {
    }

    static Question question(int number, Song.Category category) {
        String title = TITLES.get(number);
        return new Question(number + 1, number % 3, title, "Song " + number, "가수" + number % 3, "Artist" + number % 3,
                2017, category, Song.Difficulty.NORMAL, "https://preview/" + number, 0,
                "https://art/" + number + "/100x100bb.jpg", "https://store/" + number, List.of(title));
    }

    static RoomSet set() {
        List<Question> questions = new ArrayList<>();
        List<Decoy> decoys = new ArrayList<>();
        for (int i = 0; i < TITLES.size(); i++) {
            Question question = question(i, Song.Category.BALLAD);
            questions.add(question);
            decoys.add(new Decoy(question.songId(), question.artistId(), question.title(), question.artist(), 2017,
                    question.category()));
        }
        return new RoomSet(1, "setcode", "발라드 모음", List.of(), List.of("발라드"), questions, decoys);
    }

    static BotProfile bot(long id, int skill1s, int skill2s, int skill4s, int wrongRate, int chattiness) {
        Map<Trigger, List<String>> lines = new EnumMap<>(Trigger.class);
        for (Trigger trigger : Trigger.values()) {
            lines.put(trigger, List.of(trigger + " 하나", trigger + " 둘", trigger + " 셋"));
        }
        return new BotProfile(id, "봇" + id, "", "lp", skill1s, skill2s, skill4s, null, 0, wrongRate, 900, 4_500,
                chattiness, lines);
    }
}
