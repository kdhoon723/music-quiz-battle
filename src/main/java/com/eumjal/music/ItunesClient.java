//20241476-김도훈-(2026-12-17)
package com.eumjal.music;

import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * iTunes Search API. 한국 스토어는 결과가 없어 미국, 일본 순서로 찾는다.
 * 분당 요청 수가 제한되므로 같은 검색은 잠시 기억해 둔다.
 */
public class ItunesClient {

    public static final List<String> COUNTRIES = List.of("US", "JP");
    private static final int SEARCH_LIMIT = 25;
    private static final int LOOKUP_LIMIT = 100;
    private static final int CACHE_SIZE = 300;
    private static final long CACHE_MS = Duration.ofMinutes(30).toMillis();

    private record Cached(List<ItunesSong> songs, long savedAt) {
    }

    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(4)).build();
    private final Map<String, Cached> cache = new LinkedHashMap<>(16, 0.75f, true) {
        private static final long serialVersionUID = 1L;

        @Override
        protected boolean removeEldestEntry(Map.Entry<String, Cached> eldest) {
            return size() > CACHE_SIZE;
        }
    };

    public List<ItunesSong> search(String term) throws IOException {
        return search(term, COUNTRIES);
    }

    /** 적은 순서대로 찾아 결과가 있는 첫 스토어의 것을 준다. */
    public List<ItunesSong> search(String term, List<String> countries) throws IOException {
        String words = term.strip().toLowerCase(Locale.ROOT);
        String key = countries + words;
        synchronized (cache) {
            Cached hit = cache.get(key);
            if (hit != null && System.currentTimeMillis() - hit.savedAt() < CACHE_MS) {
                return hit.songs();
            }
        }
        List<ItunesSong> found = List.of();
        for (String country : countries) {
            found = get("search?media=music&entity=song&limit=" + SEARCH_LIMIT + "&term="
                    + URLEncoder.encode(words, StandardCharsets.UTF_8), country);
            if (!found.isEmpty()) {
                break;
            }
        }
        synchronized (cache) {
            cache.put(key, new Cached(found, System.currentTimeMillis()));
        }
        return found;
    }

    /** 번호로 곡을 다시 확인한다. 찾지 못한 번호는 결과에서 빠진다. */
    public Map<Long, ItunesSong> lookup(Collection<Long> trackIds) throws IOException {
        Map<Long, ItunesSong> found = new LinkedHashMap<>();
        for (String country : COUNTRIES) {
            List<Long> missing = trackIds.stream().filter(id -> !found.containsKey(id)).toList();
            for (int from = 0; from < missing.size(); from += LOOKUP_LIMIT) {
                String ids = missing.subList(from, Math.min(missing.size(), from + LOOKUP_LIMIT)).stream()
                        .map(String::valueOf).collect(Collectors.joining(","));
                for (ItunesSong song : get("lookup?id=" + ids, country)) {
                    found.put(song.trackId(), song);
                }
            }
        }
        return found;
    }

    private List<ItunesSong> get(String path, String country) throws IOException {
        HttpRequest request = HttpRequest.newBuilder(
                URI.create("https://itunes.apple.com/" + path + "&country=" + country))
                .timeout(Duration.ofSeconds(8)).build();
        try {
            HttpResponse<String> response = http.send(request,
                    HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (response.statusCode() != 200) {
                throw new IOException("iTunes 응답 " + response.statusCode());
            }
            return new ArrayList<>(ItunesParser.parse(response.body(), country));
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IOException("iTunes 요청이 중단됨", e);
        } catch (RuntimeException e) {
            throw new IOException("iTunes 응답을 읽지 못함", e);
        }
    }
}
