//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.ArrayList;
import java.util.List;
import java.util.Random;
import java.util.function.Consumer;

import org.junit.jupiter.api.Test;

import com.eumjal.room.RoomSettings.AnswerMode;
import com.eumjal.room.RoomSettings.BotLevel;
import com.eumjal.room.RoomSettings.StageMode;
import com.eumjal.model.User;
import com.eumjal.util.ApiException;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

class RoomTest {

    private final FakeTimer timer = new FakeTimer();
    private final List<GameRecord> saved = new ArrayList<>();
    private boolean closed;
    private Room room;

    /** 가짜 브라우저. 받은 메시지를 모아 둔다. */
    private final class Client implements Connection {
        private final List<JsonObject> received = new ArrayList<>();
        private int seatId;
        private String token;
        private boolean dropped;

        @Override
        public void send(String json) {
            received.add(JsonParser.parseString(json).getAsJsonObject());
        }

        @Override
        public void close(String reason) {
            dropped = true;
        }

        Client join(String withToken, String nickname, User user) {
            seatId = room.join(this, withToken, nickname, "drum", user);
            token = last("JOINED").get("token").getAsString();
            return this;
        }

        void send(String type, String text) {
            room.handle(seatId, new ClientMessage(type, null, null, null, null, null, true, currentRound(), text, null,
                    null, null));
        }

        int currentRound() {
            return all("PREPARE").isEmpty() ? 0 : last("PREPARE").get("round").getAsInt();
        }

        List<JsonObject> all(String type) {
            return received.stream().filter(message -> message.get("type").getAsString().equals(type)).toList();
        }

        JsonObject last(String type) {
            List<JsonObject> found = all(type);
            return found.isEmpty() ? null : found.get(found.size() - 1);
        }

        String phase() {
            return last("STATE").get("phase").getAsString();
        }
    }

    private final RoomServices services = new RoomServices() {
        @Override
        public String blurCover(String artworkUrl) {
            return "data:,";
        }

        @Override
        public void gameStarted(Room started) {
            assertEquals(room, started);
        }

        @Override
        public void gameFinished(GameRecord record, Consumer<Long> done) {
            saved.add(record);
            done.accept((long) saved.size());
        }

        @Override
        public void closed(Room ended) {
            closed = true;
        }
    };

    private Client open(RoomSettings settings) {
        room = new Room(1, "ABCD", Fixtures.set(), settings, timer, services, new Random(7));
        return new Client().join(room.reserveHost("방장", "drum", null), null, null);
    }

    private static RoomSettings settings(StageMode stage, AnswerMode answer) {
        return new RoomSettings(5, stage, answer, true, BotLevel.NORMAL);
    }

    private static RoomSettings text() {
        return settings(StageMode.FULL, AnswerMode.TEXT);
    }

    /** 노래를 모두 받고, 첫 단계의 소리가 나기 시작한 순간까지 간다. */
    private void beginRound(Client... clients) {
        for (Client client : clients) {
            client.send("LOADED", null);
        }
        timer.advance(Room.FIRST_LEAD_MS);
    }

    /** 지금 나오는 곡의 정답. 미리듣기 주소 끝의 번호로 찾는다. */
    private static String answer(Client client) {
        String url = client.last("PREPARE").get("previewUrl").getAsString();
        return Fixtures.TITLES.get(Integer.parseInt(url.substring(url.lastIndexOf('/') + 1)));
    }

    @Test
    void 맞힌_사람은_기다리고_못_맞힌_사람은_2초와_4초를_듣는다() {
        Client host = open(text());
        Client friend = new Client().join(null, "친구", null);
        host.send("START", null);
        beginRound(host, friend);
        timer.advance(2_000);
        host.send("ANSWER", answer(host));

        assertEquals(1160, host.last("CORRECT").get("score").getAsInt());
        assertThrows(ApiException.class, () -> host.send("ANSWER", answer(host)));
        timer.advance(8_300 + Room.NEXT_LEAD_MS);
        assertEquals(2, friend.last("PLAY").get("stage").getAsInt());
        timer.advance(10_300 + Room.NEXT_LEAD_MS);
        assertEquals(4, friend.last("PLAY").get("stage").getAsInt());

        friend.send("ANSWER", answer(friend));
        assertEquals(500, friend.last("CORRECT").get("score").getAsInt());
        assertNull(friend.last("REVEAL"));
        timer.advance(Room.ALL_SOLVED_WAIT_MS);
        assertNotNull(friend.last("REVEAL"), "모두 맞히면 남은 시간을 기다리지 않는다");
    }

    @Test
    void 공개하기_전에는_정답이_어디에도_실려_가지_않는다() {
        Client host = open(text());
        Client friend = new Client().join(null, "친구", null);
        host.send("START", null);
        beginRound(host, friend);
        String answer = answer(host);
        host.send("ANSWER", answer);
        host.send("CHAT", "답은 " + answer + " ㅋㅋ");
        host.send("CHAT", "아직도 몰라?");
        friend.send("ANSWER", answer + "요");

        assertTrue(host.received.toString().contains("답은 " + answer));
        assertTrue(friend.last("WRONG").get("near").getAsBoolean());
        assertEquals("아직도 몰라?", friend.last("CHAT").get("text").getAsString());
        List<JsonObject> others = friend.received.stream()
                .filter(message -> !message.get("type").getAsString().equals("WRONG")).toList();
        assertFalse(others.toString().contains(answer), others.toString());
        assertFalse(others.toString().contains("https://art/"), "표지 원본 주소도 정답이다");
    }

    @Test
    void 비슷한_오답은_못_맞힌_사람에게_가려진다() {
        Client host = open(text());
        Client friend = new Client().join(null, "친구", null);
        host.send("START", null);
        beginRound(host, friend);
        friend.send("ANSWER", "엉뚱한 답");
        assertEquals("엉뚱한 답", host.last("WRONG").get("text").getAsString());
        friend.send("ANSWER", answer(host) + "요");
        assertTrue(host.last("WRONG").get("text").isJsonNull());
        assertFalse(host.last("WRONG").get("near").getAsBoolean());
    }

    @Test
    void 세_번_틀리면_더_못_쓰고_모두_다_쓰면_다음_단계로_넘어간다() {
        Client host = open(text());
        host.send("START", null);
        beginRound(host);
        for (int i = 2; i >= 0; i--) {
            host.send("ANSWER", "틀린 답" + i);
            assertEquals(i, host.last("WRONG").get("triesLeft").getAsInt());
        }
        assertThrows(ApiException.class, () -> host.send("ANSWER", answer(host)));
        timer.advance(Room.ALL_SOLVED_WAIT_MS);
        assertEquals(2, host.last("PLAY").get("stage").getAsInt());
        timer.advance(Room.NEXT_LEAD_MS);
        host.send("ANSWER", answer(host));
        assertNotNull(host.last("CORRECT"));
    }

    @Test
    void 소리가_나기_전과_끝난_뒤에는_답할_수_없다() {
        Client host = open(settings(StageMode.ONE, AnswerMode.TEXT));
        host.send("START", null);
        assertThrows(ApiException.class, () -> host.send("ANSWER", answer(host)));
        host.send("LOADED", null);
        timer.advance(Room.FIRST_LEAD_MS - 1);
        assertThrows(ApiException.class, () -> host.send("ANSWER", answer(host)));
        timer.advance(10_400);
        assertEquals(1, host.all("PLAY").size());
        assertNotNull(host.last("REVEAL"), "1초만 듣는 방은 한 단계로 끝난다");
        assertThrows(ApiException.class, () -> host.send("ANSWER", answer(host)));
    }

    @Test
    void 노래를_못_받은_사람이_있어도_5초_뒤에는_시작한다() {
        Client host = open(text());
        new Client().join(null, "느린이", null);
        host.send("START", null);
        host.send("LOADED", null);
        assertNull(host.last("PLAY"));
        timer.advance(Room.LOAD_WAIT_MS);
        assertNotNull(host.last("PLAY"));
    }

    @Test
    void 끊겼다_돌아오면_같은_자리와_점수로_이어서_한다() {
        Client host = open(text());
        Client friend = new Client().join(null, "친구", null);
        host.send("START", null);
        beginRound(host, friend);
        friend.send("ANSWER", answer(friend));
        int score = friend.last("CORRECT").get("total").getAsInt();

        room.disconnect(friend.seatId, friend);
        Client again = new Client().join(friend.token, null, null);

        assertEquals(friend.seatId, again.seatId);
        assertTrue(again.last("JOINED").get("solved").getAsBoolean());
        assertNotNull(again.last("PREPARE"));
        assertNotNull(again.last("PLAY"));
        assertTrue(again.last("STATE").toString().contains("\"score\":" + score));
    }

    @Test
    void 잠깐_끊긴_사람은_기다리고_오래_끊긴_사람은_기다리지_않는다() {
        Client host = open(text());
        Client friend = new Client().join(null, "친구", null);
        host.send("START", null);
        beginRound(host, friend);

        room.disconnect(friend.seatId, friend);
        host.send("ANSWER", answer(host));
        timer.advance(Room.RECONNECT_WAIT_MS - 1);
        assertNull(host.last("REVEAL"));
        Client again = new Client().join(friend.token, null, null);
        timer.advance(1_000);
        assertNull(host.last("REVEAL"), "돌아왔으니 마저 풀 수 있다");

        room.disconnect(again.seatId, again);
        timer.advance(Room.RECONNECT_WAIT_MS + Room.ALL_SOLVED_WAIT_MS);
        assertNotNull(host.last("REVEAL"));
    }

    @Test
    void 같은_회원이_다른_창에서_들어오면_자리를_옮겨_앉는다() {
        User user = new User(5, "kim", "도훈", "lp", User.Role.USER, 1000);
        open(text());
        Client first = new Client().join(null, null, user);
        Client second = new Client().join(null, null, user);
        assertEquals(first.seatId, second.seatId);
        assertTrue(first.dropped);
        room.disconnect(first.seatId, first);
        second.send("CHAT", "나 여기 있어");
        assertNotNull(second.last("CHAT"), "옛 창이 닫혀도 새 창은 그대로다");
    }

    @Test
    void 도중에_들어온_사람은_다음_곡부터_한다() {
        Client host = open(text());
        host.send("START", null);
        beginRound(host);
        Client late = new Client().join(null, "지각생", null);
        assertNotNull(late.last("PLAY"));
        assertThrows(ApiException.class, () -> late.send("ANSWER", answer(host)));
        host.send("ANSWER", answer(host));
        timer.advance(Room.ALL_SOLVED_WAIT_MS + Room.REVEAL_MS);
        beginRound(host, late);
        late.send("ANSWER", answer(late));
        assertNotNull(late.last("CORRECT"));
    }

    @Test
    void 방장이_나가면_다음_사람이_방장이_되고_모두_나가면_닫힌다() {
        Client host = open(text());
        Client friend = new Client().join(null, "친구", null);
        host.send("LEAVE", null);
        assertEquals(friend.seatId, friend.last("STATE").get("hostId").getAsInt());
        friend.send("LEAVE", null);
        assertTrue(closed);
    }

    @Test
    void 방장이_링크를_보내러_잠깐_나가도_방은_그대로다() {
        Client host = open(text());
        room.disconnect(host.seatId, host);
        for (int i = 0; i < 12; i++) {
            timer.advance(5_000 * 5);
            room.sweep();
        }
        assertFalse(closed);
        Client back = new Client().join(host.token, null, null);
        assertEquals(back.seatId, back.last("STATE").get("hostId").getAsInt());
    }

    @Test
    void 판_중에_사람이_모두_끊기면_1분_뒤_기록_없이_끝난다() {
        Client host = open(text());
        room.addFirstBots(List.of(Fixtures.bot(1, 90, 90, 90, 10, 0)));
        host.send("START", null);
        beginRound(host);
        room.disconnect(host.seatId, host);
        for (int i = 0; i < 11; i++) {
            timer.advance(5_000);
            room.sweep();
        }
        assertFalse(closed, "1분 안에는 돌아올 수 있다");
        for (int i = 0; i < 3; i++) {
            timer.advance(5_000);
            room.sweep();
        }
        assertTrue(closed);
        timer.advance(10 * 60_000);
        assertTrue(saved.isEmpty());
    }

    @Test
    void 아무도_돌아오지_않는_방은_닫힌다() {
        Client host = open(text());
        room.disconnect(host.seatId, host);
        timer.advance(11 * 60_000);
        room.sweep();
        assertTrue(closed);
    }

    @Test
    void 정원은_여덟_명이고_닉네임과_캐릭터는_겹치지_않는다() {
        Client host = open(text());
        for (int i = 0; i < 7; i++) {
            new Client().join(null, "방장", null);
        }
        assertThrows(ApiException.class, () -> new Client().join(null, "아홉째", null));
        var players = host.last("STATE").getAsJsonArray("players").asList();
        assertEquals(8, players.stream().map(p -> p.getAsJsonObject().get("nickname")).distinct().count());
        assertEquals(8, players.stream().map(p -> p.getAsJsonObject().get("characterCode")).distinct().count());
    }

    @Test
    void 방장만_시작하고_준비가_안_됐으면_먼저_묻는다() {
        Client host = open(text());
        Client friend = new Client().join(null, "친구", null);
        assertThrows(ApiException.class, () -> friend.send("START", null));
        ApiException notReady = assertThrows(ApiException.class, () -> room.handle(host.seatId, new ClientMessage(
                "START", null, null, null, null, null, false, null, null, null, null, null)));
        assertEquals("ready", notReady.getField());
        friend.send("READY", null);
        host.send("START", null);
        assertEquals("PREPARING", friend.phase());
    }

    @Test
    void 쉬운_모드는_보기_넷_중_하나를_고른다() {
        Client host = open(settings(StageMode.FULL, AnswerMode.CHOICE));
        host.send("START", null);
        beginRound(host);
        List<String> choices = host.last("PREPARE").getAsJsonArray("choices").asList().stream()
                .map(choice -> choice.getAsString()).toList();
        assertEquals(4, choices.stream().distinct().count());
        assertTrue(choices.contains(answer(host)));
        String wrong = choices.stream().filter(choice -> !choice.equals(answer(host))).findFirst().orElseThrow();
        assertThrows(ApiException.class, () -> host.send("ANSWER", "보기에 없는 답"));
        host.send("ANSWER", wrong);
        timer.advance(Room.ALL_SOLVED_WAIT_MS + Room.NEXT_LEAD_MS);
        assertThrows(ApiException.class, () -> host.send("ANSWER", wrong), "틀린 보기는 다시 못 고른다");
        host.send("ANSWER", answer(host));
        assertNotNull(host.last("CORRECT"));
    }

    @Test
    void 끝까지_하면_기록이_맞게_남고_한_판_더는_안_나온_곡부터_낸다() {
        Client host = open(text());
        room.addBot(host.seatId, Fixtures.bot(1, 40, 60, 80, 60, 80));
        Client friend = new Client().join(null, "친구", null);
        host.send("START", null);
        List<String> first = playToEnd(host);

        assertEquals(1, saved.size());
        GameRecord record = saved.get(0);
        assertEquals(5, record.rounds().size());
        assertEquals(3, record.players().size());
        for (int i = 0; i < record.players().size(); i++) {
            int player = i;
            int sum = record.answers().stream().filter(a -> a.player() == player).mapToInt(GameRecord.Answer::score).sum();
            assertEquals(record.players().get(i).score(), sum, "답마다의 점수 합이 총점이다");
        }
        assertEquals(host.seatId, host.last("FINISHED").get("championId").getAsInt());
        assertEquals(record.shareCode(), friend.last("SAVED").get("shareCode").getAsString());

        friend.send("AGAIN", null);
        assertEquals("LOBBY", host.phase());
        host.send("START", null);
        List<String> second = playToEnd(host);
        assertEquals(1L, saved.get(1).rematchOf());
        assertEquals(3, second.stream().filter(title -> !first.contains(title)).count(), "여덟 곡 중 남은 세 곡이 모두 나온다");
    }

    private List<String> playToEnd(Client host) {
        int before = saved.size();
        List<String> titles = new ArrayList<>();
        for (int guard = 0; saved.size() == before && guard < 50; guard++) {
            if (host.phase().equals("PREPARING") && titles.size() < 5 && !host.last("PREPARE").isEmpty()
                    && titles.size() == host.currentRound() - 1) {
                titles.add(answer(host));
                timer.advance(Room.LOAD_WAIT_MS + Room.FIRST_LEAD_MS + 800);
                host.send("ANSWER", answer(host));
            }
            timer.advance(5_000);
        }
        return titles;
    }
}
