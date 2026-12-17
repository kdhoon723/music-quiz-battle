//20241476-김도훈-(2026-12-17)
package com.eumjal.solo;

import java.sql.SQLException;
import java.util.Map;
import java.util.Random;
import java.util.concurrent.ConcurrentHashMap;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.eumjal.dao.GameDAO;
import com.eumjal.dao.RankingDAO;
import com.eumjal.model.CharacterCode;
import com.eumjal.model.Ranking;
import com.eumjal.model.User;
import com.eumjal.service.RoomService;
import com.eumjal.util.ApiException;

/** 하고 있는 혼자 연습 목록. 끝까지 한 판만 저장한다. */
public final class SoloService {

    private static final Logger LOG = Logger.getLogger(SoloService.class.getName());
    private static final int MAX_GAMES = 500;
    private static final long IDLE_MS = 60 * 60_000;

    public record SoloForm(String setCode, String nickname, String characterCode) {
    }

    /** 곡 번호와 함께 오는 요청. seconds 는 듣기, text 는 답하기에만 있다. */
    public record Action(int round, int seconds, String text) {
    }

    private static final class Session {
        private final SoloGame game;
        private volatile long usedAt;
        private SoloView.Result result;

        Session(SoloGame game, long now) {
            this.game = game;
            this.usedAt = now;
        }
    }

    private final Map<String, Session> sessions = new ConcurrentHashMap<>();
    private final RoomService rooms;
    private final GameDAO games = new GameDAO();
    private final RankingDAO rankings = new RankingDAO();

    public SoloService(RoomService rooms) {
        this.rooms = rooms;
    }

    public SoloView start(SoloForm form, User user) throws SQLException {
        long now = System.currentTimeMillis();
        sessions.values().removeIf(session -> now - session.usedAt > IDLE_MS);
        if (sessions.size() >= MAX_GAMES) {
            throw new ApiException(503, null, "지금은 하는 사람이 너무 많아요. 잠시 뒤 다시 해 주세요");
        }
        String nickname = user != null ? user.nickname() : form.nickname() == null ? "" : form.nickname().strip();
        String character = user != null ? user.characterCode() : form.characterCode();
        if (nickname.isEmpty() || nickname.length() > 12) {
            throw new ApiException(400, "nickname", "닉네임은 1~12자예요");
        }
        if (!CharacterCode.exists(character)) {
            throw new ApiException(400, "characterCode", "캐릭터를 골라 주세요");
        }
        SoloGame game = new SoloGame(rooms.loadSet(form.setCode()), user, nickname, character, now, new Random());
        Session session = new Session(game, now);
        sessions.put(game.getId(), session);
        return view(session, now);
    }

    public SoloView look(String id) {
        Session session = find(id);
        synchronized (session) {
            return view(session, System.currentTimeMillis());
        }
    }

    public SoloView act(String id, String name, Action action) {
        Session session = find(id);
        synchronized (session) {
            long now = System.currentTimeMillis();
            session.usedAt = now;
            SoloGame game = session.game;
            switch (name) {
                case "listen" -> game.listen(action.round(), action.seconds(), now);
                case "answer" -> game.answer(action.round(), action.text(), now);
                case "reveal" -> game.giveUp(action.round());
                case "next" -> {
                    if (game.next(action.round())) {
                        session.result = save(game, now);
                    }
                }
                default -> throw new ApiException(404, null, "없는 주소예요");
            }
            return view(session, now);
        }
    }

    private Session find(String id) {
        Session session = sessions.get(id);
        if (session == null) {
            throw new ApiException(404, null, "끝났거나 없는 연습이에요");
        }
        return session;
    }

    private SoloView view(Session session, long now) {
        return session.game.view(now, rooms.blurCover(session.game.currentCover()), session.result);
    }

    private SoloView.Result save(SoloGame game, long now) {
        try {
            Long userId = game.getUserId();
            Ranking.Row before = rankings.solo(game.getSetId(), game.getTotal(), userId).mine();
            games.save(game.record(now));
            Ranking.Row after = rankings.solo(game.getSetId(), game.getTotal(), userId).mine();
            boolean best = after != null && (before == null || after.score() > before.score());
            return game.result(true, after == null ? null : after.rank(), best);
        } catch (SQLException e) {
            LOG.log(Level.SEVERE, "혼자 연습을 저장하지 못했습니다", e);
            return game.result(false, null, false);
        }
    }
}
