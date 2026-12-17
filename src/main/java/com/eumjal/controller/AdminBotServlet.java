//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.Random;
import java.util.Set;
import java.util.stream.Stream;

import com.eumjal.dao.BotDAO;
import com.eumjal.dao.SongDAO;
import com.eumjal.game.AnswerNormalizer;
import com.eumjal.game.Decoy;
import com.eumjal.game.DecoyPicker;
import com.eumjal.game.HangulKeys;
import com.eumjal.game.Question;
import com.eumjal.model.BotProfile;
import com.eumjal.model.BotProfile.Trigger;
import com.eumjal.model.Song;
import com.eumjal.util.ApiException;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;

/** A6 봇. /admin/bots?id= 로 고른 봇의 실력과 대사를 고치고, 어떤 틀린 답을 낼지 미리 본다. */
@WebServlet("/admin/bots")
public class AdminBotServlet extends AdminServlet {

    private static final long serialVersionUID = 1L;
    private static final int MAX_SONGS = 500;
    private static final int MAX_LINE = 100;
    private static final int PREVIEWS = 5;

    private final transient BotDAO bots = new BotDAO();
    private final transient SongDAO songs = new SongDAO();

    /** 틀린 답 하나와 고른 까닭. */
    public record Preview(String title, String reason) {
    }

    @Override
    protected String show(HttpServletRequest request) throws SQLException {
        List<BotProfile> all = bots.findAll();
        BotProfile bot = find(all, request);
        Trigger trigger = trigger(request).orElse(Trigger.ROUND_START);
        List<Song> known = songs.sample(MAX_SONGS).stream()
                .sorted(Comparator.comparing(Song::displayTitle)).toList();
        request.setAttribute("bots", all);
        request.setAttribute("bot", bot);
        request.setAttribute("trigger", trigger);
        request.setAttribute("triggers", Trigger.values());
        request.setAttribute("lines", bots.lines(bot.id(), trigger));
        request.setAttribute("categories", Song.Category.values());
        request.setAttribute("songs", known);
        String songId = request.getParameter("song");
        known.stream().filter(song -> String.valueOf(song.id()).equals(songId)).findFirst()
                .ifPresent(song -> {
                    request.setAttribute("previewSong", song);
                    request.setAttribute("previews", preview(song, known));
                });
        return "bots";
    }

    private static BotProfile find(List<BotProfile> all, HttpServletRequest request) {
        String id = request.getParameter("id");
        return all.stream().filter(bot -> id == null || String.valueOf(bot.id()).equals(id)).findFirst()
                .orElseThrow(() -> new ApiException(404, null, "없는 봇입니다"));
    }

    private static Optional<Trigger> trigger(HttpServletRequest request) {
        return Stream.of(Trigger.values()).filter(value -> value.name().equals(request.getParameter("trigger")))
                .findFirst();
    }

    private static List<Preview> preview(Song song, List<Song> known) {
        Question question = new Question(song.id(), song.artistId(), song.displayTitle(), song.title(),
                song.displayArtist(), song.artist(), song.releaseYear(), song.category(), Song.Difficulty.NORMAL,
                song.previewUrl(), 0, song.artworkUrl(), song.storeUrl(), List.of(song.displayTitle(), song.title()));
        DecoyPicker picker = new DecoyPicker(known.stream().map(other -> new Decoy(other.id(), other.artistId(),
                other.displayTitle(), other.displayArtist(), other.releaseYear(), other.category())).toList(), Set.of());
        return picker.pick(question, Set.of(), PREVIEWS, new Random()).stream()
                .map(decoy -> new Preview(decoy.title(), reason(question, decoy))).toList();
    }

    private static String reason(Question question, Decoy decoy) {
        if (decoy.artistId() == question.artistId()) {
            return "같은 가수";
        }
        if (HangulKeys.similarity(AnswerNormalizer.normalize(decoy.title()),
                AnswerNormalizer.normalize(question.title())) >= 0.5) {
            return "비슷한 제목";
        }
        if (decoy.releaseYear() != null && question.releaseYear() != null
                && Math.abs(decoy.releaseYear() - question.releaseYear()) <= 2) {
            return "비슷한 시기";
        }
        return decoy.category() == question.category() ? "같은 분류" : "그냥 고름";
    }

    @Override
    protected String act(String action, HttpServletRequest request) throws SQLException, IOException {
        BotProfile bot = find(bots.findAll(), request);
        switch (action) {
            case "save" -> {
                bots.update(readForm(bot, request));
                return bot.name() + "의 실력을 저장했습니다. 새로 만드는 방부터 바뀝니다";
            }
            case "addLine" -> {
                Trigger trigger = trigger(request).orElseThrow(() -> new ApiException(400, "trigger", "언제 하는 말인지 골라 주세요"));
                bots.addLine(bot.id(), trigger, line(request));
                return "대사를 추가했습니다";
            }
            case "saveLine" -> {
                bots.updateLine(bot.id(), number(request, "lineId"), line(request));
                return "대사를 고쳤습니다";
            }
            case "deleteLine" -> {
                bots.deleteLine(bot.id(), number(request, "lineId"));
                return "대사를 지웠습니다";
            }
            default -> {
                return super.act(action, request);
            }
        }
    }

    private static BotProfile readForm(BotProfile bot, HttpServletRequest request) {
        int one = percent(request, "skill1s");
        int two = percent(request, "skill2s");
        int four = percent(request, "skill4s");
        if (one > two || two > four) {
            throw new ApiException(400, "skill", "오래 들을수록 더 잘 맞혀야 합니다(1초 ≤ 2초 ≤ 4초)");
        }
        int min = (int) number(request, "speedMinMs");
        int max = (int) number(request, "speedMaxMs");
        if (min > max || max > 10_000) {
            throw new ApiException(400, "speed", "떠올리는 시간은 0~10000ms 이고 짧은 쪽을 먼저 씁니다");
        }
        Song.Category favorite = Stream.of(Song.Category.values())
                .filter(value -> value.name().equals(request.getParameter("favCategory"))).findFirst().orElse(null);
        return new BotProfile(bot.id(), bot.name(), bot.persona(), bot.characterCode(), one, two, four, favorite,
                favorite == null ? 0 : percent(request, "favBonus"), percent(request, "wrongRate"), min, max,
                percent(request, "chattiness"), bot.lines());
    }

    private static int percent(HttpServletRequest request, String name) {
        long value = number(request, name);
        if (value > 100) {
            throw new ApiException(400, name, "확률은 0~100 입니다");
        }
        return (int) value;
    }

    private static String line(HttpServletRequest request) {
        String content = text(request, "content", MAX_LINE, "대사는");
        if (content.replaceAll("\\{(nickname|artist|stage)}", "").matches(".*[{}].*")) {
            throw new ApiException(400, "content", "채워 넣는 말은 {nickname}, {artist}, {stage} 만 쓸 수 있습니다");
        }
        return content;
    }
}
