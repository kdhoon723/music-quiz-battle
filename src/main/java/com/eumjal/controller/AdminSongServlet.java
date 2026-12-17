//20241476-김도훈-(2026-12-17)
package com.eumjal.controller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Stream;

import com.eumjal.dao.AdminSongDAO;
import com.eumjal.dao.SongDAO;
import com.eumjal.game.AnswerJudge;
import com.eumjal.game.AnswerNormalizer;
import com.eumjal.model.Song;
import com.eumjal.music.ItunesClient;
import com.eumjal.music.ItunesSong;
import com.eumjal.util.ApiException;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;

/** A3 곡 목록(/admin/songs), A4 불러오기(/admin/songs/import), A5 곡 고치기(/admin/songs/{번호}) */
@WebServlet("/admin/songs/*")
public class AdminSongServlet extends AdminServlet {

    private static final long serialVersionUID = 1L;
    private static final int WRONG_ROWS = 15;
    private static final int MAX_TITLE = 100;

    private final transient AdminSongDAO songs = new AdminSongDAO();
    private final transient SongDAO savedSongs = new SongDAO();
    private final transient ItunesClient itunes = new ItunesClient();

    /** 불러오기 결과 한 줄. saved 면 이미 있는 곡이다. */
    public record Found(ItunesSong song, boolean saved) {
    }

    /** correct 는 그 뒤에 정답을 추가해 이제는 맞는 답, otherTitle 은 다른 곡의 제목. */
    public record Wrong(String text, int count, boolean correct, boolean otherTitle) {
    }

    @Override
    protected String show(HttpServletRequest request) throws SQLException {
        if (request.getPathInfo() == null || "/".equals(request.getPathInfo())) {
            return list(request);
        }
        return "/import".equals(request.getPathInfo()) ? search(request) : detail(request);
    }

    private String list(HttpServletRequest request) throws SQLException {
        AdminSongDAO.Filter filter = new AdminSongDAO.Filter(request.getParameter("q"), request.getParameter("state"),
                request.getParameter("difficulty"));
        int page = page(request, songs.count(filter));
        request.setAttribute("songs", songs.list(filter, PAGE_SIZE, page * PAGE_SIZE));
        request.setAttribute("difficulties", Song.Difficulty.values());
        return "songs";
    }

    private String search(HttpServletRequest request) throws SQLException {
        String query = request.getParameter("q") == null ? "" : request.getParameter("q").strip();
        String country = request.getParameter("country") == null ? "" : request.getParameter("country");
        List<Found> found = new ArrayList<>();
        if (!query.isEmpty()) {
            try {
                List<ItunesSong> songsFound = itunes.search(query,
                        ItunesClient.COUNTRIES.contains(country) ? List.of(country) : ItunesClient.COUNTRIES);
                Map<Long, Song> saved = savedSongs
                        .findByTrackIds(songsFound.stream().map(ItunesSong::trackId).toList());
                for (ItunesSong song : songsFound) {
                    found.add(new Found(song, saved.containsKey(song.trackId())));
                }
            } catch (IOException e) {
                log("iTunes 오류", e);
                request.setAttribute("failed", "지금은 iTunes 에서 찾을 수 없습니다. 잠시 뒤 다시 해 주세요");
            }
        }
        request.setAttribute("found", found);
        return "song-import";
    }

    private String detail(HttpServletRequest request) throws SQLException {
        AdminSongDAO.Row row = find(request);
        Song song = row.song();
        List<AdminSongDAO.Alias> aliases = songs.aliases(song.id());
        AnswerJudge judge = new AnswerJudge(
                Stream.concat(aliases.stream().map(AdminSongDAO.Alias::text), Stream.of(song.displayTitle())).toList(),
                List.of(song.artist(), song.displayArtist()));
        List<Wrong> wrong = new ArrayList<>();
        for (AdminSongDAO.WrongInput input : songs.wrongInputs(song.id(), WRONG_ROWS)) {
            wrong.add(new Wrong(input.text(), input.count(), judge.judge(input.text()) == AnswerJudge.Verdict.CORRECT,
                    songs.isOtherTitle(song.id(), AnswerNormalizer.normalize(input.text()))));
        }
        String trying = request.getParameter("try");
        request.setAttribute("verdict", trying == null || trying.isBlank() ? null : judge.judge(trying));
        request.setAttribute("row", row);
        request.setAttribute("aliases", aliases);
        request.setAttribute("shownTitle", AnswerNormalizer.normalize(song.displayTitle()));
        request.setAttribute("wrong", wrong);
        request.setAttribute("categories", Song.Category.values());
        return "song";
    }

    private AdminSongDAO.Row find(HttpServletRequest request) throws SQLException {
        return songs.find(id(request)).orElseThrow(() -> new ApiException(404, null, "없는 곡입니다"));
    }

    @Override
    protected String act(String action, HttpServletRequest request) throws SQLException, IOException {
        if ("import".equals(action)) {
            return importSongs(request);
        }
        Song song = find(request).song();
        switch (action) {
            case "save" -> {
                String category = request.getParameter("category");
                if (Stream.of(Song.Category.values()).noneMatch(value -> value.name().equals(category))) {
                    throw new ApiException(400, "category", "분류를 골라 주세요");
                }
                songs.update(song.id(), answer(request, "title", "제목은"), text(request, "artist", MAX_TITLE, "가수는"),
                        Song.Category.valueOf(category));
                return "저장했습니다";
            }
            case "on", "off" -> {
                songs.setActive(song.id(), "on".equals(action));
                return "on".equals(action) ? "다시 켰습니다" : "껐습니다. 새로 여는 방부터 나오지 않습니다";
            }
            case "addAlias" -> {
                String alias = answer(request, "alias", "정답은");
                if (!songs.addAlias(song.id(), alias)) {
                    throw new ApiException(409, "alias", "이미 있는 정답입니다");
                }
                return "새 정답을 추가했습니다: " + alias;
            }
            case "deleteAlias" -> {
                songs.deleteAlias(song.id(), number(request, "aliasId"));
                return "정답을 뺐습니다";
            }
            default -> {
                return super.act(action, request);
            }
        }
    }

    private static String answer(HttpServletRequest request, String name, String label) {
        String value = text(request, name, MAX_TITLE, label);
        if (AnswerNormalizer.normalize(value).isEmpty()) {
            throw new ApiException(400, name, label + " 글자나 숫자가 있어야 합니다");
        }
        return value;
    }

    /** 화면이 보낸 것은 곡 번호와 한글 제목뿐이고, 곡 정보는 iTunes 에서 다시 가져온다. */
    private String importSongs(HttpServletRequest request) throws SQLException, IOException {
        String[] picked = request.getParameterValues("trackId");
        if (picked == null) {
            throw new ApiException(400, "trackId", "불러올 곡을 골라 주세요");
        }
        Map<Long, String> korean = new LinkedHashMap<>();
        for (String trackId : picked) {
            if (trackId.matches("\\d{1,18}")) {
                String title = request.getParameter("title" + trackId);
                korean.put(Long.parseLong(trackId),
                        title == null || AnswerNormalizer.normalize(title).isEmpty() ? "" : title.strip());
            }
        }
        if (korean.values().stream().anyMatch(title -> title.length() > MAX_TITLE)) {
            throw new ApiException(400, "title", "한글 정답은 " + MAX_TITLE + "자까지 쓸 수 있습니다");
        }
        Map<ItunesSong, String> chosen = new LinkedHashMap<>();
        try {
            itunes.lookup(korean.keySet()).forEach((trackId, song) -> chosen.put(song, korean.get(trackId)));
        } catch (IOException e) {
            log("iTunes 오류", e);
            throw new ApiException(502, null, "iTunes 에서 곡 정보를 가져오지 못했습니다. 다시 해 주세요");
        }
        songs.importSongs(chosen);
        return chosen.size() + "곡을 저장했습니다";
    }
}
