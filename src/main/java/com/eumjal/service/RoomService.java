//20241476-김도훈-(2026-12-17)
package com.eumjal.service;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.OptionalLong;
import java.util.Random;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.TimeUnit;
import java.util.function.Consumer;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.eumjal.dao.BotDAO;
import com.eumjal.dao.GameDAO;
import com.eumjal.dao.RoomDAO;
import com.eumjal.dao.SetDAO;
import com.eumjal.dao.SongDAO;
import com.eumjal.game.Decoy;
import com.eumjal.game.Question;
import com.eumjal.game.RoomCode;
import com.eumjal.game.TitleAliases;
import com.eumjal.model.BotProfile;
import com.eumjal.model.Song;
import com.eumjal.model.User;
import com.eumjal.music.CoverCache;
import com.eumjal.room.GameRecord;
import com.eumjal.room.Room;
import com.eumjal.room.RoomServices;
import com.eumjal.room.RoomSet;
import com.eumjal.room.RoomSettings;
import com.eumjal.room.Timer;
import com.eumjal.util.ApiException;
import com.eumjal.util.Database;

/** 열린 방 목록. 방 진행은 Room 이 하고, 여기서는 시계와 DB 를 이어 준다. */
public final class RoomService implements RoomServices {

    private static final Logger LOG = Logger.getLogger(RoomService.class.getName());
    private static final int MAX_ROOMS = 300;
    private static final int MAX_DECOYS = 400;
    private static final int SWEEP_SECONDS = 5;

    /** 방 만들기 입력. */
    public record RoomForm(String nickname, String characterCode, String setCode, RoomSettings settings,
            List<Long> botIds) {
    }

    /** token 으로 연결하면 방장 자리에 앉는다. */
    public record Created(String code, String token) {
    }

    private final Map<String, Room> rooms = new ConcurrentHashMap<>();
    private final ScheduledExecutorService clock = Executors.newScheduledThreadPool(4, daemon("room-timer"));
    /** 저장은 한 줄로 세운다. 방 만들기, 판 시작, 판 저장의 순서가 뒤바뀌지 않는다. */
    private final ScheduledExecutorService writer = Executors.newSingleThreadScheduledExecutor(daemon("room-writer"));
    private final CoverCache covers = new CoverCache();
    private final RoomDAO roomDao = new RoomDAO();
    private final GameDAO gameDao = new GameDAO();
    private final SetDAO setDao = new SetDAO();
    private final SongDAO songDao = new SongDAO();
    private final BotDAO botDao = new BotDAO();

    private static ThreadFactory daemon(String name) {
        return task -> {
            Thread thread = new Thread(task, name);
            thread.setDaemon(true);
            return thread;
        };
    }

    public void open() {
        // 운영과 DB 를 같이 쓰는 개발 서버가 운영에서 열려 있는 방까지 닫으면 안 된다
        boolean sharedDatabase = "true".equals(System.getenv("EUMJAL_SHARED_DB"));
        if (Database.isConfigured() && !sharedDatabase) {
            write("지난 방 닫기", roomDao::closeAll);
        }
        clock.scheduleWithFixedDelay(() -> rooms.values().forEach(room -> guard(room, room::sweep)), SWEEP_SECONDS,
                SWEEP_SECONDS, TimeUnit.SECONDS);
    }

    /** 서버가 꺼질 때. 저장 중인 판은 끝까지 저장한다. */
    public void shutdown() {
        rooms.values().forEach(room -> room.close("서버를 다시 켜는 중이에요"));
        clock.shutdownNow();
        writer.shutdown();
        try {
            if (!writer.awaitTermination(10, TimeUnit.SECONDS)) {
                LOG.warning("저장하지 못한 판이 있습니다");
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }

    public Created create(RoomForm form, User user) throws SQLException {
        if (rooms.size() >= MAX_ROOMS) {
            throw new ApiException(503, null, "지금은 방이 너무 많아요. 잠시 뒤 다시 해 주세요");
        }
        RoomSettings settings = (form.settings() == null ? RoomSettings.DEFAULT : form.settings()).check();
        RoomSet set = loadSet(form.setCode());
        List<BotProfile> bots = new ArrayList<>();
        for (Long botId : form.botIds() == null ? List.<Long>of() : form.botIds()) {
            bots.add(findBot(botId));
        }
        String nickname = form.nickname() == null || form.nickname().isBlank()
                ? user == null ? "" : user.nickname()
                : form.nickname().strip();
        if (nickname.isEmpty() || nickname.length() > 12) {
            throw new ApiException(400, "nickname", "닉네임은 1~12자예요");
        }
        for (int attempt = 0; attempt < 20; attempt++) {
            String code = RoomCode.create();
            OptionalLong id = roomDao.insert(code, user == null ? null : user.id(), nickname, set.id(), settings);
            if (id.isEmpty()) {
                continue;
            }
            Room room = new Room(id.getAsLong(), code, set, settings, timerFor(code), this, new Random());
            try {
                String token = room.reserveHost(nickname, form.characterCode(), user);
                room.addFirstBots(bots);
                rooms.put(code, room);
                return new Created(code, token);
            } catch (ApiException e) {
                closed(room);
                throw e;
            }
        }
        throw new ApiException(503, null, "방 코드를 만들지 못했어요. 다시 해 주세요");
    }

    public Room find(String code) {
        Room room = code == null ? null : rooms.get(code.toUpperCase(Locale.ROOT));
        if (room == null) {
            throw new ApiException(404, null, "없는 방이에요");
        }
        return room;
    }

    public List<BotProfile> bots() throws SQLException {
        return botDao.findAll();
    }

    public BotProfile findBot(Long botId) throws SQLException {
        return botDao.findAll().stream().filter(bot -> botId != null && bot.id() == botId).findFirst()
                .orElseThrow(() -> new ApiException(400, "botId", "없는 봇이에요"));
    }

    /** 비공개 세트도 코드를 아는 사람은 쓸 수 있다. */
    public RoomSet loadSet(String setCode) throws SQLException {
        SetDAO.SetRow row = setDao.find(setCode == null ? "" : setCode)
                .orElseThrow(() -> new ApiException(404, "setCode", "없는 세트예요"));
        List<Question> questions = new ArrayList<>();
        Set<Long> inSet = new HashSet<>();
        for (SetDAO.ItemRow item : setDao.loadItems(row.id())) {
            if (item.song().active()) {
                questions.add(toQuestion(item, row.tags()));
                inSet.add(item.song().id());
            }
        }
        if (questions.size() < SetDAO.MIN_SONGS) {
            throw new ApiException(409, "setCode", "곡이 " + SetDAO.MIN_SONGS + "개는 있어야 할 수 있어요");
        }
        covers.prepare(questions.stream().map(Question::artworkUrl).toList());
        List<Decoy> decoys = new ArrayList<>(questions.stream().map(question -> new Decoy(question.songId(),
                question.artistId(), question.title(), question.artist(), question.releaseYear(),
                question.category())).toList());
        for (Song song : songDao.sample(MAX_DECOYS)) {
            if (!inSet.contains(song.id())) {
                decoys.add(new Decoy(song.id(), song.artistId(), song.displayTitle(), song.displayArtist(),
                        song.releaseYear(), song.category()));
            }
        }
        return new RoomSet(row.id(), row.code(), row.title(), setDao.card(row.id()).covers(), row.tags(), questions, decoys);
    }

    private static Question toQuestion(SetDAO.ItemRow item, List<String> tags) {
        Song song = item.song();
        Set<String> answers = new LinkedHashSet<>(item.commonAliases());
        answers.addAll(item.aliases());
        answers.add(song.displayTitle());
        return new Question(song.id(), song.artistId(), SetService.shownTitle(item), song.title(),
                song.displayArtist(), song.artist(), song.releaseYear(), category(song, tags), item.difficulty(),
                song.previewUrl(), item.startMs(), song.artworkUrl(), song.storeUrl(), List.copyOf(answers));
    }

    /** iTunes 장르로는 발라드와 아이돌을 가릴 수 없다. 관리자가 고르기 전에는 세트 태그로 짐작한다. */
    private static Song.Category category(Song song, List<String> tags) {
        boolean ballad = tags.contains("발라드");
        boolean idol = tags.contains("아이돌");
        if (song.category() != Song.Category.ETC || ballad == idol) {
            return song.category();
        }
        return ballad ? Song.Category.BALLAD : Song.Category.IDOL;
    }

    // ---------- 방이 맡기는 일 ----------

    @Override
    public String blurCover(String artworkUrl) {
        return covers.find(artworkUrl);
    }

    @Override
    public void gameStarted(Room room) {
        long setId = room.getSetId();
        RoomSettings settings = room.getSettings();
        write("판 시작", () -> roomDao.markPlaying(room.getId(), setId, settings));
    }

    @Override
    public void gameFinished(GameRecord record, Consumer<Long> done) {
        writer.execute(() -> {
            Long gameId = null;
            try {
                gameId = gameDao.save(record);
            } catch (SQLException | RuntimeException e) {
                LOG.log(Level.SEVERE, "판을 저장하지 못했습니다", e);
            }
            done.accept(gameId);
        });
    }

    @Override
    public void closed(Room room) {
        rooms.remove(room.getCode(), room);
        write("방 닫기", () -> roomDao.markClosed(room.getId()));
    }

    private interface Write {
        void run() throws SQLException;
    }

    private void write(String name, Write work) {
        writer.execute(() -> {
            try {
                work.run();
            } catch (SQLException | RuntimeException e) {
                LOG.log(Level.SEVERE, name + " 저장 실패", e);
            }
        });
    }

    /** 방의 잠금 밖에서 곧바로 처리한다. */
    public void run(Runnable task) {
        if (!clock.isShutdown()) {
            clock.execute(() -> guard(null, task));
        }
    }

    private Timer timerFor(String code) {
        return new Timer() {
            @Override
            public long now() {
                return System.currentTimeMillis();
            }

            @Override
            public void after(long delayMs, Runnable task) {
                if (!clock.isShutdown()) {
                    clock.schedule(() -> guard(rooms.get(code), task), delayMs, TimeUnit.MILLISECONDS);
                }
            }
        };
    }

    /** 예약한 일이 실패하면 방이 멈춘 채 남는다. 그럴 바에는 알리고 닫는다. */
    private static void guard(Room room, Runnable task) {
        try {
            task.run();
        } catch (RuntimeException e) {
            LOG.log(Level.SEVERE, "방 진행 중 오류", e);
            if (room != null) {
                room.close("문제가 생겨 방을 닫았어요");
            }
        }
    }
}
