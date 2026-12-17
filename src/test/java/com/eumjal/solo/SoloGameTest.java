//20241476-김도훈-(2026-12-17)
package com.eumjal.solo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;
import java.util.Random;
import java.util.stream.IntStream;

import org.junit.jupiter.api.Test;

import com.eumjal.game.Question;
import com.eumjal.model.Song;
import com.eumjal.model.User;
import com.eumjal.room.GameRecord;
import com.eumjal.room.RoomSet;
import com.eumjal.util.ApiException;
import com.eumjal.util.Json;

class SoloGameTest {

    private static final long NOW = 1_000_000;
    private static final User MEMBER = new User(7, "junseo", "준서", "drum", User.Role.USER, 1000);

    private static SoloGame game(int songs, User user) {
        List<Question> questions = IntStream.range(0, songs)
                .mapToObj(i -> new Question(i, i, "노래" + i, "Song " + i, "가수" + i, "Artist " + i, 2020,
                        Song.Category.ETC, Song.Difficulty.NORMAL, "https://preview/" + i, 0,
                        "https://art/" + i + "/100x100bb.jpg", "https://store/" + i, List.of("노래" + i)))
                .toList();
        return new SoloGame(new RoomSet(1, "setcode", "세트", List.of(), List.of(), questions, List.of()), user, "준서",
                "drum", NOW, new Random(3));
    }

    private static SoloView look(SoloGame game) {
        return game.view(NOW, null, null);
    }

    private static String title(SoloGame game) {
        return "노래" + look(game).previewUrl().substring("https://preview/".length());
    }

    @Test
    void 단계를_넘겨_맞히면_그_단계의_점수를_받는다() {
        SoloGame game = game(12, MEMBER);
        assertEquals(10, look(game).total());
        game.listen(1, 2, NOW);
        assertEquals(SoloGame.Phase.READY, look(game).phase(), "1초를 건너뛸 수 없다");
        game.listen(1, 1, NOW);
        game.listen(1, 2, NOW);
        game.answer(1, title(game), NOW + SoloGame.LEAD_MS + 5_000);
        SoloView view = look(game);
        assertEquals(SoloGame.Phase.REVEAL, view.phase());
        assertEquals(700, view.score());
        assertEquals(2, view.reveal().stage());
    }

    @Test
    void 십_초가_지나도_답할_수_있고_빠르기_점수만_없다() {
        SoloGame game = game(5, null);
        game.listen(1, 1, NOW);
        game.answer(1, title(game), NOW + 10 * 60_000);
        assertEquals(1000, look(game).score());
    }

    @Test
    void 단계마다_세_번이고_마지막_단계에서_다_쓰면_정답을_보여_준다() {
        SoloGame game = game(5, null);
        for (int seconds : List.of(1, 2, 4)) {
            game.listen(1, seconds, NOW);
            for (int i = 0; i < 3; i++) {
                game.answer(1, "모르는 노래", NOW + 2_000);
            }
            if (seconds < 4) {
                assertThrows(ApiException.class, () -> game.answer(1, "한 번 더", NOW + 2_000));
            }
        }
        SoloView view = look(game);
        assertEquals(9, view.wrong().size());
        assertEquals(SoloGame.Phase.REVEAL, view.phase());
        assertNull(view.reveal().stage());
    }

    @Test
    void 지난_곡의_요청과_두_번_누른_요청은_무시한다() {
        SoloGame game = game(5, null);
        game.giveUp(1);
        assertFalse(game.next(1));
        assertFalse(game.next(1));
        assertEquals(2, look(game).round());
        game.giveUp(1);
        assertEquals(SoloGame.Phase.READY, look(game).phase());
    }

    @Test
    void 정답은_공개하기_전에_새지_않는다() {
        SoloGame game = game(5, null);
        game.listen(1, 1, NOW);
        String json = Json.GSON.toJson(look(game));
        assertFalse(json.contains(title(game)));
        assertFalse(json.contains("Song "));
        assertFalse(json.contains("art/"));
        assertFalse(json.contains("store/"));
    }

    @Test
    void 끝나면_방_번호_없이_저장하고_손님은_실력_점수가_없다() {
        for (User user : new User[] { MEMBER, null }) {
            SoloGame game = game(5, user);
            for (int round = 1; round <= 5; round++) {
                game.listen(round, 1, NOW);
                if (round <= 3) {
                    game.answer(round, title(game), NOW + SoloGame.LEAD_MS);
                } else {
                    game.giveUp(round);
                }
                assertEquals(round == 5, game.next(round));
            }
            GameRecord record = game.record(NOW + 60_000);
            assertNull(record.roomId());
            assertEquals(5, record.rounds().size());
            GameRecord.Player player = record.players().get(0);
            assertEquals(3600, player.score());
            assertEquals(3, player.correctCount());
            assertEquals(user == null ? 0 : 3 * 10 - 2 * 3, player.skillDelta());
            SoloView.Result result = game.result(true, null, false);
            assertNotNull(result.songs().get(0).stage());
            assertNull(result.songs().get(4).stage());
            assertEquals(user != null, result.member());
            assertTrue(result.saved());
        }
    }
}
