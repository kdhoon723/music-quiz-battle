//20241476-김도훈-(2026-12-17)
package com.eumjal.service;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.stream.Stream;

import com.eumjal.dao.LikeDAO;
import com.eumjal.dao.RankingDAO;
import com.eumjal.dao.ReportDAO;
import com.eumjal.dao.SetDAO;
import com.eumjal.dao.SongDAO;
import com.eumjal.game.TitleAliases;
import com.eumjal.model.Ranking;
import com.eumjal.model.ReportReason;
import com.eumjal.model.SetCard;
import com.eumjal.model.SetDetail;
import com.eumjal.model.SetDraft;
import com.eumjal.model.Song;
import com.eumjal.model.User;
import com.eumjal.music.ItunesClient;
import com.eumjal.music.ItunesSong;
import com.eumjal.solo.SoloGame;
import com.eumjal.util.ApiException;

/** 곡 찾기와 세트 만들기 규칙. */
public class SetService {

    private static final int PAGE_SIZE = 20;
    private static final int OFFICIAL_LIMIT = 200;
    private static final int MAX_TITLE = 40;
    private static final int MAX_DETAIL = 200;

    public record Likes(boolean liked, int likeCount) {
    }

    public record ReportForm(String reason, String detail) {
    }

    /** 검색 결과 한 줄. 이미 가진 곡은 한글 제목으로 보인다. */
    public record FoundSong(long trackId, String title, String artist, Integer releaseYear, String artworkUrl,
            String previewUrl) {
    }

    private final SetDAO sets = new SetDAO();
    private final SongDAO songs = new SongDAO();
    private final LikeDAO likes = new LikeDAO();
    private final ReportDAO reports = new ReportDAO();
    private final RankingDAO rankings = new RankingDAO();
    private final ItunesClient itunes = new ItunesClient();

    public List<FoundSong> searchSongs(String query) throws SQLException, IOException {
        String term = query == null ? "" : query.strip();
        if (term.isEmpty() || term.length() > 60) {
            throw new ApiException(400, "q", "찾을 노래나 가수를 1~60자로 써 주세요");
        }
        List<Song> known = songs.search(term, 10);
        List<ItunesSong> found;
        try {
            found = itunes.search(term);
        } catch (IOException e) {
            if (known.isEmpty()) {
                throw e;
            }
            found = List.of();
        }
        Map<Long, Song> saved = songs.findByTrackIds(found.stream().map(ItunesSong::trackId).toList());
        List<Long> shown = new ArrayList<>();
        List<FoundSong> result = new ArrayList<>();
        Stream.concat(known.stream().map(SetService::row), found.stream().map(song -> {
            Song mine = saved.get(song.trackId());
            return mine != null ? row(mine)
                    : new FoundSong(song.trackId(), song.title(), song.artist(), song.releaseYear(),
                            ItunesSong.artworkSize(song.artworkUrl(), 300), song.previewUrl());
        })).forEach(row -> {
            if (!shown.contains(row.trackId())) {
                shown.add(row.trackId());
                result.add(row);
            }
        });
        return result;
    }

    private static FoundSong row(Song song) {
        return new FoundSong(song.trackId(), song.displayTitle(), song.displayArtist(), song.releaseYear(),
                ItunesSong.artworkSize(song.artworkUrl(), 300), song.previewUrl());
    }

    public List<SetCard> list(String tabName, String query, int page, User user) throws SQLException {
        SetDAO.Tab tab = switch (tabName == null ? "popular" : tabName) {
            case "popular" -> SetDAO.Tab.POPULAR;
            case "recent" -> SetDAO.Tab.RECENT;
            case "mine" -> SetDAO.Tab.MINE;
            case "liked" -> SetDAO.Tab.LIKED;
            case "official" -> SetDAO.Tab.OFFICIAL;
            default -> throw new ApiException(400, "tab", "없는 탭이에요");
        };
        if ((tab == SetDAO.Tab.MINE || tab == SetDAO.Tab.LIKED) && user == null) {
            throw new ApiException(401, null, "로그인해 주세요");
        }
        // 공식 세트는 봇 대결이 그중에서 고르므로 나누지 않고 모두 준다
        if (tab == SetDAO.Tab.OFFICIAL) {
            return sets.list(tab, null, "", OFFICIAL_LIMIT, 0);
        }
        return sets.list(tab, user == null ? null : user.id(), query == null ? "" : query.strip(), PAGE_SIZE,
                Math.max(0, page) * PAGE_SIZE);
    }

    public SetDetail detail(String code, User user) throws SQLException {
        SetDAO.SetRow row = find(code);
        SetCard card = sets.card(row.id());
        return new SetDetail(card, row.description(), row.tags(), user != null && user.id() == row.ownerId(),
                user != null && likes.isLiked(row.id(), user.id()),
                card.songCount() >= SetDAO.MIN_SONGS, sets.countDifficulty(row.id()));
    }

    public SetDraft draft(String code, User user) throws SQLException {
        SetDAO.SetRow row = findMine(code, user);
        List<SetDraft.Item> items = new ArrayList<>();
        int playable = 0;
        for (SetDAO.ItemRow item : sets.loadItems(row.id())) {
            Song song = item.song();
            if (song.active()) {
                playable++;
            }
            boolean korean = Stream.concat(item.commonAliases().stream(), item.aliases().stream())
                    .anyMatch(TitleAliases::hasHangul);
            items.add(new SetDraft.Item(song.trackId(), shownTitle(item), song.title(), song.displayArtist(),
                    song.releaseYear(), ItunesSong.artworkSize(song.artworkUrl(), 300), song.previewUrl(),
                    song.active(), item.startMs(), item.commonAliases(), item.aliases(), !korean));
        }
        return new SetDraft(row.code(), row.title(), row.description(), row.isPublic(), row.tags(),
                playable >= SetDAO.MIN_SONGS, items);
    }

    /** 화면에 보일 제목. 곡에 한글 제목이 없으면 만든 사람이 넣은 첫 한글 정답을 쓴다. */
    public static String shownTitle(SetDAO.ItemRow item) {
        String title = item.song().displayTitle();
        if (TitleAliases.hasHangul(title)) {
            return title;
        }
        return item.aliases().stream().filter(TitleAliases::hasHangul).findFirst().orElse(title);
    }

    public SetDraft create(SetForm input, User user) throws SQLException, IOException {
        SetForm form = input.check();
        return draft(sets.create(user.id(), form, fetchNewSongs(form)), user);
    }

    public SetDraft save(String code, SetForm input, User user) throws SQLException, IOException {
        SetForm form = input.check();
        SetDAO.SetRow row = findMine(code, user);
        sets.replace(row.id(), form, fetchNewSongs(form));
        return draft(code, user);
    }

    public void delete(String code, User user) throws SQLException {
        sets.delete(findMine(code, user).id());
    }

    public Ranking ranking(String code, User user) throws SQLException {
        SetDAO.SetRow row = find(code);
        int songCount = SoloGame.songCount(sets.card(row.id()).songCount());
        return rankings.solo(row.id(), songCount, user == null ? null : user.id());
    }

    public Likes like(String code, boolean liked, User user) throws SQLException {
        return new Likes(liked, likes.set(find(code).id(), user.id(), liked));
    }

    /** 남의 세트를 내 세트로 복사한다. 고치기 전에 남에게 보이지 않게 비공개로 시작한다. */
    public SetDraft copy(String code, User user) throws SQLException {
        SetDAO.SetRow row = find(code);
        String suffix = " 복사";
        String title = row.title().substring(0, Math.min(row.title().length(), MAX_TITLE - suffix.length())) + suffix;
        return draft(sets.copy(row.id(), user.id(), title), user);
    }

    public void report(String code, ReportForm form, User user) throws SQLException {
        SetDAO.SetRow row = find(code);
        if (row.ownerId() == user.id()) {
            throw new ApiException(400, null, "내 세트는 신고할 수 없어요");
        }
        ReportReason reason = Arrays.stream(ReportReason.values())
                .filter(value -> value.name().equals(form.reason())).findFirst()
                .orElseThrow(() -> new ApiException(400, "reason", "신고하는 이유를 골라 주세요"));
        String detail = form.detail() == null ? "" : form.detail().strip();
        if (detail.length() > MAX_DETAIL) {
            throw new ApiException(400, "detail", "설명은 " + MAX_DETAIL + "자까지 쓸 수 있어요");
        }
        reports.save(row.id(), user.id(), reason, detail);
    }

    private SetDAO.SetRow find(String code) throws SQLException {
        return sets.find(code).orElseThrow(() -> new ApiException(404, null, "없는 세트예요"));
    }

    private SetDAO.SetRow findMine(String code, User user) throws SQLException {
        SetDAO.SetRow row = find(code);
        if (row.ownerId() != user.id()) {
            throw new ApiException(403, null, "만든 사람만 고칠 수 있어요");
        }
        return row;
    }

    /** 브라우저가 보낸 곡 정보는 믿지 않고, 처음 보는 번호는 iTunes 에서 다시 가져온다. */
    private Collection<ItunesSong> fetchNewSongs(SetForm form) throws SQLException, IOException {
        List<Long> ids = form.items().stream().map(SetForm.Item::trackId).toList();
        Map<Long, Song> saved = songs.findByTrackIds(ids);
        List<Long> missing = ids.stream().filter(id -> !saved.containsKey(id)).toList();
        if (missing.isEmpty()) {
            return List.of();
        }
        Map<Long, ItunesSong> found = itunes.lookup(missing);
        if (found.size() < missing.size()) {
            throw new ApiException(400, "items", "Apple Music 에서 찾을 수 없는 곡이 있어요");
        }
        return found.values();
    }
}
