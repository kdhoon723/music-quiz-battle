//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Optional;
import java.util.Random;
import java.util.Set;
import java.util.function.Predicate;
import java.util.stream.IntStream;
import java.util.stream.Stream;

import com.eumjal.game.AnswerJudge;
import com.eumjal.game.AnswerNormalizer;
import com.eumjal.game.Decoy;
import com.eumjal.game.DecoyPicker;
import com.eumjal.game.HangulKeys;
import com.eumjal.game.Question;
import com.eumjal.game.Stage;
import com.eumjal.model.BotProfile;
import com.eumjal.model.BotProfile.Trigger;
import com.eumjal.model.CharacterCode;
import com.eumjal.model.Song;
import com.eumjal.model.User;
import com.eumjal.music.ItunesSong;
import com.eumjal.util.ApiException;
import com.eumjal.util.Codes;

/**
 * 대결 방 하나. 대기실 → (곡 준비 → 1·2·4초 듣기 → 정답 공개) 반복 → 결과 → 대기실.
 *
 * 들어오는 일은 사람의 메시지와 예약된 일 두 가지뿐이고, 둘 다 이 객체를 잠그고 한 번에 하나씩 처리한다.
 * 단계가 바뀔 때마다 epoch 를 올려, 지난 단계에서 예약한 일은 저절로 무시된다.
 */
public final class Room {

    public enum Phase {
        LOBBY, PREPARING, LISTENING, REVEAL, FINISHED
    }

    public static final int MAX_PLAYERS = 8;
    public static final int MAX_BOTS = 3;
    public static final Set<String> REACTIONS = Set.of("ㅋㅋㅋ", "헐", "아깝다", "나이스", "뭐지", "한 번만 더");

    static final int LOAD_WAIT_MS = 5_000;
    static final int FIRST_LEAD_MS = 1_500;
    static final int NEXT_LEAD_MS = 1_200;
    static final int ANSWER_GRACE_MS = 300;
    static final int ALL_SOLVED_WAIT_MS = 1_000;
    static final int REVEAL_MS = 6_500;

    private static final long GAME_HOST_AWAY_MS = 10_000;
    /** 방장이 카톡으로 링크를 보내러 가면 휴대폰이 연결을 끊는다. 대기실에서는 넉넉히 기다린다. */
    private static final long LOBBY_HOST_AWAY_MS = 60_000;
    private static final long LOBBY_SEAT_MS = 3 * 60_000;
    private static final long EMPTY_ROOM_MS = 10 * 60_000;
    private static final long IDLE_ROOM_MS = 30 * 60_000;
    /** 와이파이가 잠깐 끊긴 사람을 이만큼은 기다린다. 그동안은 남은 사람이 다 맞혀도 곡을 끝내지 않는다. */
    static final int RECONNECT_WAIT_MS = 5_000;
    private static final int BOT_CHAT_GAP_MS = 2_200;
    private static final int BOT_CHAT_LATE_MS = 6_000;
    private static final int MAX_TEXT = 100;

    private final long id;
    private final String code;
    private final Timer timer;
    private final RoomServices services;
    private final Random random;

    private final List<Seat> seats = new ArrayList<>();
    private int nextSeatId = 1;
    private Seat host;
    private RoomSet set;
    private RoomSettings settings;
    private Phase phase = Phase.LOBBY;
    private long epoch;
    private boolean closed;
    private long lastActivityAt;
    private long lastHumanAt;
    /** 봇끼리 말이 겹치지 않게 잡아 둔 다음 차례. */
    private long nextBotChatAt;

    /** 이 방에서 이미 나온 곡. 한 판 더 할 때 되도록 빼고, 봇은 이 곡을 정답으로 기억한다. */
    private final Set<Long> playedSongs = new HashSet<>();
    private Long lastGameId;

    private List<Question> questions = List.of();
    private DecoyPicker decoyPicker;
    private int round;
    private int stageIndex;
    private long startAt;
    private AnswerJudge judge;
    private List<String> choices = List.of();
    private final Set<String> shownWrong = new HashSet<>();
    private ServerMessage prepareMessage;
    private ServerMessage currentMessage;

    private long gameStartedAt;
    /** 이번 판에 한 번이라도 참가한 자리. 도중에 나간 사람의 기록도 남긴다. */
    private final Set<Seat> gameSeats = new LinkedHashSet<>();
    private final List<GameRecord.Round> rounds = new ArrayList<>();
    private final List<AnswerEntry> answers = new ArrayList<>();
    private final List<ChatEntry> chats = new ArrayList<>();

    private record AnswerEntry(int round, Seat seat, Stage stage, String text, boolean correct, int elapsedMs,
            int score) {
    }

    private record ChatEntry(int round, Seat seat, GameRecord.ChatKind kind, String text, long sentAt) {
    }

    public Room(long id, String code, RoomSet set, RoomSettings settings, Timer timer, RoomServices services,
            Random random) {
        this.id = id;
        this.code = code;
        this.set = set;
        this.settings = settings;
        this.timer = timer;
        this.services = services;
        this.random = random;
        this.lastActivityAt = timer.now();
        this.lastHumanAt = timer.now();
    }

    // ---------- 들어오고 나가기 ----------

    /** 방을 만든 사람의 자리를 잡아 두고, 연결할 때 쓸 열쇠를 돌려준다. */
    public synchronized String reserveHost(String nickname, String characterCode, User user) {
        host = addSeat(nickname, characterCode, user);
        host.disconnectedAt = timer.now();
        return host.token;
    }

    /** 열쇠가 맞으면 원래 자리로, 아니면 새 자리로 들어온다. 돌려주는 번호로 이후 메시지를 보낸다. */
    public synchronized int join(Connection connection, String token, String nickname, String characterCode,
            User user) {
        requireOpen();
        Seat seat = findSeat(token, user);
        boolean isNew = seat == null;
        if (isNew) {
            seat = addSeat(nickname, characterCode, user);
        } else if (!seats.contains(seat)) {
            requireRoomForOne();
            seats.add(seat);
        }
        if (seat.connection != null && seat.connection != connection) {
            seat.connection.send(new ServerMessage.Closed("다른 창에서 들어왔어요").toJson());
            seat.connection.close("다른 창에서 들어옴");
        }
        seat.connection = connection;
        if (host == null || !seats.contains(host)) {
            host = seat;
        }
        touch();
        sendTo(seat, new ServerMessage.Joined(seat.id, seat.token, seat.triesLeft, seat.hasSolved()));
        broadcastState();
        replayTo(seat);
        if (isNew) {
            botTalk(Trigger.GREET, 0.9, seat.nickname, "", null, bot -> true);
        }
        return seat.id;
    }

    private Seat findSeat(String token, User user) {
        List<Seat> known = new ArrayList<>(seats);
        if (inGame()) {
            known.addAll(gameSeats);
        }
        for (Seat seat : known) {
            if (!seat.isBot() && (seat.token.equals(token) || user != null && seat.userId != null
                    && seat.userId == user.id())) {
                return seat;
            }
        }
        return null;
    }

    private Seat addSeat(String nickname, String characterCode, User user) {
        requireRoomForOne();
        String name = nickname == null || nickname.isBlank() ? user == null ? "" : user.nickname() : nickname.strip();
        checkNickname(name);
        String character = characterCode != null ? characterCode : user == null ? null : user.characterCode();
        Seat seat = new Seat(nextSeatId++, Codes.random(24), user == null ? null : user.id(), null,
                uniqueNickname(name, null), freeCharacter(character, null));
        seats.add(seat);
        return seat;
    }

    private void requireRoomForOne() {
        if (seats.size() >= MAX_PLAYERS) {
            throw new ApiException(409, null, "방이 가득 찼어요");
        }
    }

    private static void checkNickname(String name) {
        if (name.isEmpty() || name.length() > 12 || name.chars().anyMatch(Character::isISOControl)) {
            throw new ApiException(400, "nickname", "닉네임은 1~12자예요");
        }
    }

    /** 같은 닉네임이 있으면 뒤에 숫자를 붙인다. */
    private String uniqueNickname(String name, Seat except) {
        String candidate = name;
        for (int i = 2; isTaken(candidate, except); i++) {
            String suffix = String.valueOf(i);
            candidate = name.substring(0, Math.min(name.length(), 12 - suffix.length())) + suffix;
        }
        return candidate;
    }

    private boolean isTaken(String name, Seat except) {
        return seats.stream().anyMatch(seat -> seat != except && seat.nickname.equals(name));
    }

    /** 원하는 캐릭터를 누가 쓰고 있으면 남은 것 중 하나를 준다. 캐릭터가 정원보다 많아 늘 하나는 남는다. */
    private String freeCharacter(String wanted, Seat except) {
        List<String> free = new ArrayList<>();
        for (CharacterCode character : CharacterCode.values()) {
            String value = character.getCode();
            if (seats.stream().noneMatch(seat -> seat != except && seat.characterCode.equals(value))) {
                free.add(value);
            }
        }
        return free.contains(wanted) ? wanted : free.get(random.nextInt(free.size()));
    }

    /** 연결만 끊겼다. 자리와 점수는 남겨 둔다. */
    public synchronized void disconnect(int seatId, Connection connection) {
        Seat seat = seat(seatId);
        if (seat == null || seat.connection != connection) {
            return;
        }
        seat.connection = null;
        seat.disconnectedAt = timer.now();
        broadcastState();
        // 기다리는 사이 단계가 바뀔 수 있어 단계에 묶이는 later 를 쓰지 않는다
        timer.after(RECONNECT_WAIT_MS, () -> {
            synchronized (this) {
                if (!closed && !seat.isConnected()) {
                    advanceIfDone();
                }
            }
        });
    }

    private void leave(Seat seat) {
        Connection connection = seat.connection;
        seat.connection = null;
        removeSeat(seat);
        connection.close("나감");
        if (seats.stream().allMatch(Seat::isBot)) {
            close("모두 나갔어요");
            return;
        }
        broadcastState();
        advanceIfDone();
    }

    private void removeSeat(Seat seat) {
        seats.remove(seat);
        if (seat == host) {
            passHost();
        }
    }

    /** 연결된 사람 중 가장 먼저 들어온 사람이 방장이 된다. */
    private void passHost() {
        seats.stream().filter(seat -> !seat.isBot() && seat.connection != null).findFirst()
                .or(() -> seats.stream().filter(seat -> !seat.isBot()).findFirst()).ifPresent(seat -> host = seat);
    }

    /** 몇 초마다 불린다. 떠난 자리를 치우고, 방장을 넘기고, 빈 방을 닫는다. */
    public synchronized void sweep() {
        if (closed) {
            return;
        }
        long now = timer.now();
        if (seats.stream().anyMatch(seat -> !seat.isBot() && seat.connection != null)) {
            lastHumanAt = now;
        }
        if (now - lastHumanAt > EMPTY_ROOM_MS || !inGame() && now - lastActivityAt > IDLE_ROOM_MS) {
            close("오래 쓰지 않아 방을 닫았어요");
            return;
        }
        boolean changed = false;
        if (!inGame()) {
            changed = seats.removeIf(seat -> seat != host && isAway(seat, now, LOBBY_SEAT_MS));
        }
        Seat before = host;
        if (host != null && isAway(host, now, phase == Phase.LOBBY ? LOBBY_HOST_AWAY_MS : GAME_HOST_AWAY_MS)) {
            passHost();
        }
        if (changed || before != host) {
            broadcastState();
        }
    }

    private static boolean isAway(Seat seat, long now, long limit) {
        return !seat.isConnected() && now - seat.disconnectedAt > limit;
    }

    public synchronized void close(String reason) {
        if (closed) {
            return;
        }
        closed = true;
        epoch++;
        for (Seat seat : seats) {
            if (seat.connection != null) {
                seat.connection.send(new ServerMessage.Closed(reason).toJson());
                seat.connection.close(reason);
            }
        }
        services.closed(this);
    }

    // ---------- 사람이 보낸 메시지 ----------

    /** 잘못된 요청은 ApiException 을 던진다. 보낸 사람에게만 알리면 된다. */
    public synchronized void handle(int seatId, ClientMessage message) {
        requireOpen();
        Seat seat = seat(seatId);
        if (seat == null) {
            throw new ApiException(409, null, "방에서 나온 상태예요");
        }
        if (!seat.allowAction(timer.now())) {
            throw new ApiException(429, null, "조금만 천천히 해 주세요");
        }
        touch();
        switch (message.type()) {
            case "READY" -> {
                requirePhase(Phase.LOBBY);
                seat.ready = !Boolean.FALSE.equals(message.ready());
                broadcastState();
            }
            case "PROFILE" -> changeProfile(seat, message.nickname(), message.characterCode());
            case "SETTINGS" -> {
                requireHostInLobby(seat);
                if (message.settings() == null) {
                    throw new ApiException(400, "settings", "방 설정이 빠졌어요");
                }
                settings = message.settings().check();
                broadcastState();
            }
            case "BOT_REMOVE" -> {
                requireHostInLobby(seat);
                seats.removeIf(other -> other.isBot() && message.botId() != null
                        && other.brain.profile().id() == message.botId());
                broadcastState();
            }
            case "START" -> start(seat, Boolean.TRUE.equals(message.force()));
            case "LOADED" -> {
                if (phase == Phase.PREPARING && message.round() != null && message.round() == round + 1) {
                    seat.loaded = true;
                    startWhenLoaded();
                }
            }
            case "ANSWER" -> answer(seat, message.text());
            case "CHAT" -> chat(seat, message.text());
            case "REACTION" -> react(seat, message.text());
            case "AGAIN" -> again(seat);
            case "LEAVE" -> leave(seat);
            default -> throw new ApiException(400, null, "모르는 메시지예요");
        }
    }

    private void changeProfile(Seat seat, String nickname, String characterCode) {
        requirePhase(Phase.LOBBY);
        if (nickname != null) {
            checkNickname(nickname.strip());
            seat.nickname = uniqueNickname(nickname.strip(), seat);
        }
        if (characterCode != null) {
            if (!characterCode.equals(freeCharacter(characterCode, seat))) {
                throw new ApiException(409, "characterCode", "다른 사람이 쓰고 있는 캐릭터예요");
            }
            seat.characterCode = characterCode;
        }
        broadcastState();
    }

    /** 세트는 DB 에서 읽어야 하므로 잠금 밖에서 읽은 뒤 넘겨받는다. */
    public synchronized void changeSet(int seatId, RoomSet next) {
        requireOpen();
        requireHostInLobby(seat(seatId));
        set = next;
        touch();
        broadcastState();
    }

    public synchronized void addBot(int seatId, BotProfile profile) {
        requireOpen();
        requireHostInLobby(seat(seatId));
        addBot(profile);
        touch();
        broadcastState();
    }

    /** 방을 만들 때 고른 봇을 넣는다. */
    public synchronized void addFirstBots(List<BotProfile> profiles) {
        profiles.forEach(this::addBot);
    }

    private void addBot(BotProfile profile) {
        requireRoomForOne();
        List<Seat> bots = seats.stream().filter(Seat::isBot).toList();
        if (bots.size() >= MAX_BOTS) {
            throw new ApiException(409, "botId", "봇은 " + MAX_BOTS + "명까지 넣을 수 있어요");
        }
        if (bots.stream().anyMatch(seat -> seat.brain.profile().id() == profile.id())) {
            throw new ApiException(409, "botId", "이미 들어와 있는 봇이에요");
        }
        Seat seat = new Seat(nextSeatId++, "", null, new BotBrain(profile, random),
                uniqueNickname(profile.name(), null), freeCharacter(profile.characterCode(), null));
        seat.ready = true;
        seats.add(seat);
        botTalk(Trigger.JOIN, 1.5, "", "", null, bot -> bot == seat);
    }

    // ---------- 판 진행 ----------

    private void start(Seat seat, boolean force) {
        requireHostInLobby(seat);
        if (set.questions().size() < 5) {
            throw new ApiException(409, null, "이 세트는 곡이 모자라요. 다른 세트를 골라 주세요");
        }
        if (!force && seats.stream().anyMatch(other -> other != host && other.isConnected() && !other.ready)) {
            throw new ApiException(409, "ready", "아직 준비하지 않은 사람이 있어요");
        }
        questions = pickQuestions();
        Set<Long> inSet = new HashSet<>(set.questions().stream().map(Question::songId).toList());
        decoyPicker = new DecoyPicker(set.decoys(), inSet);
        gameStartedAt = timer.now();
        gameSeats.clear();
        rounds.clear();
        answers.clear();
        chats.clear();
        for (Seat each : seats) {
            each.ready = each.isBot();
            each.playing = false;
            each.score = 0;
            each.correctCount = 0;
            each.skillDelta = 0;
            if (each.isBot()) {
                each.brain.newGame();
            }
        }
        services.gameStarted(this);
        startRound(0);
    }

    /** 이 방에서 안 나온 곡을 먼저 쓰고, 모자라면 나온 곡으로 채운다. */
    private List<Question> pickQuestions() {
        List<Question> shuffled = new ArrayList<>(set.questions());
        Collections.shuffle(shuffled, random);
        shuffled.sort(Comparator.comparing(question -> playedSongs.contains(question.songId())));
        List<Question> picked = new ArrayList<>(
                shuffled.subList(0, Math.min(settings.songCount(), shuffled.size())));
        Collections.shuffle(picked, random);
        return picked;
    }

    private void startRound(int index) {
        round = index;
        enter(Phase.PREPARING);
        Question question = question();
        judge = question.judge();
        shownWrong.clear();
        choices = settings.answerMode() == RoomSettings.AnswerMode.CHOICE ? makeChoices(question) : List.of();
        for (Seat seat : seats) {
            seat.resetRound();
            seat.playing = true;
            gameSeats.add(seat);
            if (seat.isBot()) {
                seat.brain.newRound(question, settings, decoyPicker, playedSongs);
            }
        }
        broadcastState();
        prepareMessage = new ServerMessage.Prepare(round + 1, questions.size(), question.previewUrl(),
                question.startMs(), services.blurCover(question.artworkUrl()), choices);
        broadcast(prepareMessage);
        later(LOAD_WAIT_MS, () -> startStage(0));
    }

    private List<String> makeChoices(Question question) {
        List<String> titles = new ArrayList<>(decoyPicker.pick(question, Set.of(), 3, random).stream()
                .map(Decoy::title).toList());
        titles.add(question.title());
        Collections.shuffle(titles, random);
        return List.copyOf(titles);
    }

    /** 모두 노래를 받으면 기다리지 않고 시작한다. */
    private void startWhenLoaded() {
        List<Seat> humans = awaitedHumans();
        if (!humans.isEmpty() && humans.stream().allMatch(seat -> seat.loaded)) {
            startStage(0);
        }
    }

    private void startStage(int index) {
        stageIndex = index;
        enter(Phase.LISTENING);
        int lead = index == 0 ? FIRST_LEAD_MS : NEXT_LEAD_MS;
        startAt = timer.now() + lead;
        Stage stage = stage();
        for (Seat seat : seats) {
            if (seat.playing && !seat.hasSolved()) {
                seat.triesLeft = settings.answerMode().tries();
                seat.pendingGuesses = 0;
                if (seat.isBot()) {
                    scheduleBot(seat, stage, lead);
                }
            }
        }
        currentMessage = new ServerMessage.Play(round + 1, stage.getSeconds(), startAt, stage.getSeconds() * 1000,
                startAt + Stage.ANSWER_TIME_MS, settings.answerMode().tries());
        broadcast(currentMessage);
        later(lead + Stage.ANSWER_TIME_MS + ANSWER_GRACE_MS, this::endStage);
    }

    private void endStage() {
        if (stageIndex + 1 < settings.stageMode().stages().size()
                && seats.stream().anyMatch(seat -> seat.playing && !seat.hasSolved())) {
            startStage(stageIndex + 1);
        } else {
            reveal();
        }
    }

    /** 기다릴 사람이 없으면 남은 시간을 건너뛴다. 봇 때문에 사람이 기다리는 일은 없다. */
    private void advanceIfDone() {
        if (phase == Phase.PREPARING) {
            startWhenLoaded();
            return;
        }
        List<Seat> humans = awaitedHumans();
        if (phase != Phase.LISTENING || humans.isEmpty()) {
            return;
        }
        if (humans.stream().allMatch(Seat::hasSolved)) {
            epoch++;
            later(ALL_SOLVED_WAIT_MS, this::reveal);
        } else if (humans.stream().allMatch(seat -> seat.hasSolved() || seat.triesLeft == 0)
                && seats.stream().allMatch(seat -> seat.pendingGuesses == 0)) {
            epoch++;
            later(ALL_SOLVED_WAIT_MS, this::endStage);
        }
    }

    private void answer(Seat seat, String input) {
        long elapsed = timer.now() - startAt;
        if (phase != Phase.LISTENING || !seat.playing || seat.hasSolved() || seat.triesLeft == 0 || elapsed < 0
                || elapsed > Stage.ANSWER_TIME_MS + ANSWER_GRACE_MS) {
            throw new ApiException(409, "answer", "지금은 답할 수 없어요");
        }
        String text = checkText(input);
        boolean choosing = !choices.isEmpty();
        if (choosing && (!choices.contains(text) || seat.triedChoices.contains(text))) {
            throw new ApiException(400, "answer", "고를 수 없는 보기예요");
        }
        AnswerJudge.Verdict verdict = !choosing ? judge.judge(text)
                : text.equals(question().title()) ? AnswerJudge.Verdict.CORRECT : AnswerJudge.Verdict.WRONG;
        seat.triesLeft--;
        if (verdict == AnswerJudge.Verdict.CORRECT) {
            solve(seat, text, (int) elapsed);
        } else {
            miss(seat, text, (int) elapsed, verdict == AnswerJudge.Verdict.NEAR);
        }
        advanceIfDone();
    }

    private void solve(Seat seat, String text, int elapsed) {
        boolean first = seats.stream().noneMatch(Seat::hasSolved);
        Stage stage = stage();
        seat.solvedStage = stage;
        seat.solvedMs = elapsed;
        seat.roundScore = stage.score(elapsed);
        seat.score += seat.roundScore;
        seat.correctCount++;
        answers.add(new AnswerEntry(round, seat, stage, text, true, elapsed, seat.roundScore));
        broadcast(new ServerMessage.Correct(seat.id, stage.getSeconds(), seat.roundScore, seat.score, elapsed));
        boolean fast = stage == Stage.ONE || elapsed < 2_500;
        boolean spoke = seat.isBot() && botTalk(fast ? Trigger.CORRECT_FAST : Trigger.CORRECT_LATE, 0.7, "", "", stage,
                bot -> bot == seat);
        if (!spoke && first) {
            if (fast && !seat.isBot() && random.nextBoolean()) {
                botTalk(Trigger.PRAISE, 0.8, seat.nickname, "", stage, bot -> bot != seat);
            } else {
                botTalk(Trigger.OTHER_FIRST, 0.6, seat.nickname, "", stage,
                        bot -> bot != seat && !bot.hasSolved() && bot.brain.knowsSomeday());
            }
        }
    }

    private void miss(Seat seat, String text, int elapsed, boolean near) {
        answers.add(new AnswerEntry(round, seat, stage(), text, false, elapsed, 0));
        if (!choices.isEmpty()) {
            seat.triedChoices.add(text);
        }
        boolean open = settings.showWrong() && choices.isEmpty();
        for (Seat other : seats) {
            boolean mine = other == seat;
            boolean visible = mine || open && (!near || other.hasSolved());
            sendTo(other, new ServerMessage.Wrong(seat.id, visible ? text : null, near && mine,
                    mine ? seat.triesLeft : null));
        }
        if (open && !near) {
            shownWrong.add(AnswerNormalizer.normalize(text));
        }
    }

    private void reveal() {
        enter(Phase.REVEAL);
        Question question = question();
        playedSongs.add(question.songId());
        List<Seat> playing = seats.stream().filter(seat -> seat.playing).toList();
        rounds.add(new GameRecord.Round(question.songId(), question.startMs(), activeHumans().size()));
        for (Seat seat : playing) {
            if (seat.userId != null && choices.isEmpty() && (seat.hasSolved() || seat.connection != null)) {
                seat.skillDelta += seat.hasSolved() ? skillGain(question.difficulty()) : -3;
            }
        }
        currentMessage = new ServerMessage.Reveal(round + 1, questions.size(), question.title(),
                question.originalTitle(), question.artist(), question.releaseYear(),
                ItunesSong.artworkSize(question.artworkUrl(), 600),
                question.storeUrl(),
                playing.stream().map(seat -> new ServerMessage.RoundResult(seat.id,
                        seat.hasSolved() ? seat.solvedStage.getSeconds() : null, seat.solvedMs, seat.roundScore,
                        seat.score)).toList(),
                timer.now() + REVEAL_MS);
        broadcast(currentMessage);
        if (playing.stream().noneMatch(Seat::hasSolved)) {
            botTalk(Trigger.NOBODY, 0.9, "", "", null, bot -> true);
        }
        later(REVEAL_MS, () -> {
            if (round + 1 < questions.size()) {
                startRound(round + 1);
            } else {
                finish();
            }
        });
    }

    private static int skillGain(Song.Difficulty difficulty) {
        return switch (difficulty) {
            case EASY -> 5;
            case NORMAL -> 10;
            case HARD -> 20;
        };
    }

    private void finish() {
        enter(Phase.FINISHED);
        List<Seat> ranked = gameSeats.stream().sorted(Comparator.comparingInt((Seat seat) -> -seat.score)).toList();
        List<GameRecord.Player> players = new ArrayList<>();
        List<ServerMessage.Ranking> ranking = new ArrayList<>();
        for (Seat seat : ranked) {
            int rank = 1 + (int) ranked.stream().filter(other -> other.score > seat.score).count();
            players.add(new GameRecord.Player(seat.type(), seat.userId,
                    seat.isBot() ? seat.brain.profile().id() : null, seat.nickname, seat.characterCode, seat.score,
                    seat.correctCount, rank, seat.skillDelta));
            ranking.add(new ServerMessage.Ranking(seat.id, seat.nickname, seat.characterCode, seat.type(), rank,
                    seat.score, seat.correctCount, (int) solvedBy(seat).filter(entry -> entry.stage() == Stage.ONE).count(),
                    (int) solvedBy(seat).mapToInt(AnswerEntry::elapsedMs).average().orElse(0), seat.skillDelta));
        }
        Integer champion = ranked.stream().filter(seat -> !seat.isBot() && seat.score > 0).findFirst()
                .map(seat -> seat.id).orElse(null);
        currentMessage = new ServerMessage.Finished(ranking, champion, bestMoment(),
                IntStream.range(0, questions.size()).mapToObj(this::playedSong).toList());
        broadcastState();
        broadcast(currentMessage);

        Seat top = ranked.get(0);
        Seat last = ranked.get(ranked.size() - 1);
        botTalk(Trigger.GAME_WIN, 1.5, "", "", null, bot -> bot == top && top.score > 0);
        botTalk(Trigger.GAME_LAST, 1.2, "", "", null, bot -> bot == last && last != top);
        save(ranked, players);
    }

    private Stream<AnswerEntry> solvedBy(Seat seat) {
        return answers.stream().filter(entry -> entry.correct() && entry.seat() == seat);
    }

    private ServerMessage.PlayedSong playedSong(int index) {
        Question question = questions.get(index);
        return new ServerMessage.PlayedSong(question.title(), question.artist(),
                ItunesSong.artworkSize(question.artworkUrl(), 300), question.storeUrl(),
                answers.stream().filter(entry -> entry.correct() && entry.round() == index)
                        .map(entry -> entry.seat().id).toList());
    }

    /** 가장 빠른 정답. 사람 것이 있으면 사람 것을 고른다. */
    private ServerMessage.BestMoment bestMoment() {
        return answers.stream().filter(AnswerEntry::correct)
                .min(Comparator.comparing((AnswerEntry entry) -> entry.seat().isBot())
                        .thenComparing(AnswerEntry::stage).thenComparingInt(AnswerEntry::elapsedMs))
                .map(entry -> new ServerMessage.BestMoment(entry.seat().id, entry.seat().nickname,
                        questions.get(entry.round()).title(), entry.stage().getSeconds(), entry.elapsedMs()))
                .orElse(null);
    }

    private void save(List<Seat> ranked, List<GameRecord.Player> players) {
        GameRecord record = new GameRecord(Codes.share(), id, set.id(), lastGameId, settings, gameStartedAt,
                timer.now(), players, List.copyOf(rounds),
                answers.stream().map(entry -> new GameRecord.Answer(entry.round(), ranked.indexOf(entry.seat()),
                        entry.stage(), entry.text(), entry.correct(), entry.elapsedMs(), entry.score())).toList(),
                chats.stream().filter(entry -> ranked.contains(entry.seat()))
                        .map(entry -> new GameRecord.Chat(entry.round(), ranked.indexOf(entry.seat()), entry.kind(),
                                entry.text(), entry.sentAt()))
                        .toList());
        services.gameFinished(record, gameId -> {
            synchronized (this) {
                if (gameId != null) {
                    lastGameId = gameId;
                }
                broadcast(new ServerMessage.Saved(gameId == null ? null : record.shareCode()));
            }
        });
    }

    /** 한 판 더. 처음 누른 사람이 방을 대기실로 돌리고, 나머지는 준비를 누른 것이 된다. */
    private void again(Seat seat) {
        if (phase == Phase.FINISHED) {
            enter(Phase.LOBBY);
            currentMessage = null;
            prepareMessage = null;
            seats.forEach(each -> each.playing = false);
        } else {
            requirePhase(Phase.LOBBY);
        }
        seat.ready = true;
        broadcastState();
    }

    // ---------- 채팅 ----------

    private void chat(Seat seat, String input) {
        if (!seat.allowChat(timer.now())) {
            throw new ApiException(429, null, "조금만 천천히 보내 주세요");
        }
        String text = checkText(input);
        say(seat, text);
        answerToChat(seat, text);
    }

    /** 듣는 중에 정답이 드러나는 말은 이미 맞힌 사람과 본인만 본다. */
    private void say(Seat seat, String text) {
        boolean hidden = (phase == Phase.PREPARING || phase == Phase.LISTENING) && judge.leaks(text);
        ServerMessage message = new ServerMessage.Chat(seat.id, text, hidden);
        for (Seat other : seats) {
            if (!hidden || other == seat || other.hasSolved()) {
                sendTo(other, message);
            }
        }
        log(seat, GameRecord.ChatKind.CHAT, text);
    }

    private void react(Seat seat, String text) {
        if (!REACTIONS.contains(text)) {
            throw new ApiException(400, null, "없는 반응이에요");
        }
        if (!seat.allowChat(timer.now())) {
            throw new ApiException(429, null, "조금만 천천히 보내 주세요");
        }
        broadcast(new ServerMessage.Reaction(seat.id, text));
        log(seat, GameRecord.ChatKind.REACTION, text);
    }

    private void log(Seat seat, GameRecord.ChatKind kind, String text) {
        if (inGame()) {
            chats.add(new ChatEntry(round + 1, seat, kind, text, timer.now()));
        }
    }

    private static String checkText(String input) {
        String text = input == null ? "" : input.strip();
        if (text.isEmpty() || text.length() > MAX_TEXT) {
            throw new ApiException(400, "text", "1~" + MAX_TEXT + "자로 써 주세요");
        }
        return text;
    }

    // ---------- 봇 ----------

    private void scheduleBot(Seat bot, Stage stage, int lead) {
        List<String> left = choices.stream().filter(choice -> !bot.triedChoices.contains(choice)).toList();
        boolean last = stageIndex + 1 == settings.stageMode().stages().size();
        BotBrain.StagePlan plan = bot.brain.planStage(stage, left, last);
        bot.pendingGuesses = plan.guesses().size();
        for (BotBrain.Guess guess : plan.guesses()) {
            later(lead + guess.delayMs(), () -> botAnswer(bot, guess));
        }
        if (!plan.guesses().isEmpty()) {
            BotBrain.Guess first = plan.guesses().get(0);
            bot.typingFrom = startAt + first.delayMs() - HangulKeys.toKeys(first.text()).length() * 90L;
            bot.typingUntil = startAt + plan.guesses().get(plan.guesses().size() - 1).delayMs();
        }
        plan.say().ifPresent(say -> later(lead + say.delayMs(), () -> {
            if (timer.now() >= nextBotChatAt) {
                reserveBotChat(timer.now());
                say(bot, say.text());
            }
        }));
    }

    private void botAnswer(Seat bot, BotBrain.Guess guess) {
        bot.pendingGuesses--;
        // 남이 이미 틀린 답은 사람도 따라 쓰지 않는다
        boolean skip = guess.text().length() > MAX_TEXT || shownWrong.contains(AnswerNormalizer.normalize(guess.text()));
        if (seats.contains(bot) && !bot.hasSolved() && bot.triesLeft > 0 && !skip) {
            answer(bot, guess.text());
            if (!bot.hasSolved() && !judge.leaks(guess.text()) && bot.pendingGuesses == 0) {
                botTalk(Trigger.WRONG, 0.5, "", guess.artist(), stage(), other -> other == bot);
            }
        } else {
            advanceIfDone();
        }
    }

    /** 조건에 맞는 봇 중 한 명만 말한다. 여럿이 한꺼번에 떠들면 기계처럼 보인다. */
    private boolean botTalk(Trigger trigger, double weight, String nickname, String artist, Stage stage,
            Predicate<Seat> filter) {
        List<Seat> bots = new ArrayList<>(seats.stream().filter(Seat::isBot).filter(filter).toList());
        Collections.shuffle(bots, random);
        int saidAtRound = round;
        boolean wasInGame = inGame();
        for (Seat bot : bots) {
            Optional<BotBrain.Say> say = bot.brain.react(trigger, weight, nickname, artist, stage);
            if (say.isPresent()) {
                long at = timer.now() + say.get().delayMs();
                if (at >= bot.typingFrom && at <= bot.typingUntil) {
                    at = bot.typingUntil + 900;
                }
                at = Math.max(at, nextBotChatAt);
                if (at - timer.now() > BOT_CHAT_LATE_MS) {
                    return false;
                }
                reserveBotChat(at);
                timer.after(at - timer.now(), () -> {
                    synchronized (this) {
                        // 다음 곡으로 넘어간 뒤에 앞 곡 이야기를 하지 않는다
                        if (!closed && round == saidAtRound && inGame() == wasInGame && seats.contains(bot)) {
                            say(bot, say.get().text());
                        }
                    }
                });
                return true;
            }
        }
        return false;
    }

    private void reserveBotChat(long at) {
        nextBotChatAt = at + BOT_CHAT_GAP_MS + random.nextInt(1_500);
    }

    /** 사람의 말에 대꾸한다. 이름을 부르면 거의 늘, 인사나 웃음에는 가끔. */
    private void answerToChat(Seat seat, String text) {
        String flat = text.replace(" ", "");
        Predicate<Seat> called = bot -> flat.contains(bot.nickname.replace(" ", ""));
        if (seats.stream().filter(Seat::isBot).anyMatch(called)) {
            botTalk(Trigger.CALLED, 0.95, seat.nickname, "", null, called);
        } else if (phase == Phase.LOBBY && flat.matches("(안녕|ㅎㅇ|하이|반가|hi|hello).*")) {
            botTalk(Trigger.GREET, 1, seat.nickname, "", null, bot -> true);
        } else if (flat.contains("ㅋㅋㅋ")) {
            botTalk(Trigger.LAUGH, 0.3, seat.nickname, "", null, bot -> true);
        }
    }

    // ---------- 알리기 ----------

    private void broadcastState() {
        ServerMessage.SetInfo info = new ServerMessage.SetInfo(set.code(), set.title(), set.questions().size(),
                set.covers());
        broadcast(new ServerMessage.State(code, phase, host == null ? 0 : host.id, info, settings,
                seats.stream().map(Room::describe).toList()));
    }

    private static ServerMessage.PlayerInfo describe(Seat seat) {
        BotProfile bot = seat.isBot() ? seat.brain.profile() : null;
        return new ServerMessage.PlayerInfo(seat.id, seat.nickname, seat.characterCode, seat.type(),
                bot == null ? null : bot.id(), bot == null ? null : bot.persona(), seat.ready, seat.isConnected(),
                seat.playing, seat.hasSolved(), seat.score);
    }

    /** 도중에 들어온 사람도 지금 화면을 바로 그릴 수 있게 최근 메시지를 다시 보낸다. */
    private void replayTo(Seat seat) {
        if (inGame() && prepareMessage != null) {
            sendTo(seat, prepareMessage);
        }
        if (phase != Phase.LOBBY && phase != Phase.PREPARING) {
            sendTo(seat, currentMessage);
        }
    }

    private void broadcast(ServerMessage message) {
        String json = message.toJson();
        for (Seat seat : seats) {
            if (seat.connection != null) {
                seat.connection.send(json);
            }
        }
    }

    private static void sendTo(Seat seat, ServerMessage message) {
        if (seat.connection != null) {
            seat.connection.send(message.toJson());
        }
    }

    // ---------- 작은 도우미 ----------

    private void enter(Phase next) {
        phase = next;
        epoch++;
    }

    /** 이 단계 안에서만 할 일을 예약한다. */
    private void later(long delayMs, Runnable task) {
        long scheduledAt = epoch;
        timer.after(delayMs, () -> {
            synchronized (this) {
                if (!closed && epoch == scheduledAt) {
                    task.run();
                }
            }
        });
    }

    private Question question() {
        return questions.get(round);
    }

    private Stage stage() {
        return settings.stageMode().stages().get(stageIndex);
    }

    private boolean inGame() {
        return phase == Phase.PREPARING || phase == Phase.LISTENING || phase == Phase.REVEAL;
    }

    private List<Seat> activeHumans() {
        return seats.stream().filter(Seat::isActiveHuman).toList();
    }

    /** 지금 곡을 같이 하고 있어서 기다려야 하는 사람. 막 끊긴 사람도 들어간다. */
    private List<Seat> awaitedHumans() {
        return seats.stream().filter(seat -> seat.isActiveHuman()
                || !seat.isBot() && seat.playing && !isAway(seat, timer.now(), RECONNECT_WAIT_MS - 1)).toList();
    }

    private Seat seat(int seatId) {
        return seats.stream().filter(seat -> seat.id == seatId).findFirst().orElse(null);
    }

    private void touch() {
        lastActivityAt = timer.now();
    }

    private void requireOpen() {
        if (closed) {
            throw new ApiException(410, null, "닫힌 방이에요");
        }
    }

    private void requirePhase(Phase wanted) {
        if (phase != wanted) {
            throw new ApiException(409, null, "지금은 할 수 없어요");
        }
    }

    private void requireHostInLobby(Seat seat) {
        requirePhase(Phase.LOBBY);
        if (seat == null || seat != host) {
            throw new ApiException(403, null, "방장만 할 수 있어요");
        }
    }

    public long getId() {
        return id;
    }

    public String getCode() {
        return code;
    }

    /** 들어오기 전에 보여 줄 방 소개. */
    public record Preview(String code, String setTitle, List<String> covers, List<String> tags, int songCount,
            String hostNickname, String hostCharacter, int maxPlayers, boolean playing, List<Guest> players) {
    }

    public record Guest(String nickname, String characterCode, boolean bot) {
    }

    public synchronized Preview preview() {
        return new Preview(code, set.title(), set.covers(), set.tags(),
                Math.min(settings.songCount(), set.questions().size()), host.nickname, host.characterCode, MAX_PLAYERS,
                inGame(), seats.stream().map(seat -> new Guest(seat.nickname, seat.characterCode, seat.isBot()))
                        .toList());
    }

    public synchronized RoomSettings getSettings() {
        return settings;
    }

    public synchronized long getSetId() {
        return set.id();
    }
}
