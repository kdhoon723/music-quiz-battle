//20241476-김도훈-(2026-12-17)
package com.eumjal.music;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Base64;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;

/**
 * 흐린 표지. 원본 주소를 화면에 주고 CSS 로 흐리게 하면 개발자 도구에서 정답이 보인다.
 * 그래서 서버가 16픽셀 그림을 받아 data URI 로 보낸다.
 */
public class CoverCache {

    private static final int SIZE = 16;
    private static final int MAX_BYTES = 8 * 1024;
    private static final int MAX_COVERS = 2_000;
    private static final int WAIT_MS = 1_500;

    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();
    private final Map<String, String> covers = Collections.synchronizedMap(new LinkedHashMap<>(16, 0.75f, true) {
        private static final long serialVersionUID = 1L;

        @Override
        protected boolean removeEldestEntry(Map.Entry<String, String> eldest) {
            return size() > MAX_COVERS;
        }
    });

    /** 표지를 한꺼번에 받는다. 정해진 시간까지만 기다리고, 늦거나 실패한 표지는 없이 진행한다. */
    public void prepare(List<String> artworkUrls) {
        List<CompletableFuture<Void>> loading = new ArrayList<>();
        for (String url : artworkUrls) {
            if (covers.containsKey(url)) {
                continue;
            }
            HttpRequest request = HttpRequest.newBuilder(URI.create(ItunesSong.artworkSize(url, SIZE)))
                    .timeout(Duration.ofSeconds(5)).build();
            loading.add(http.sendAsync(request, HttpResponse.BodyHandlers.ofByteArray()).thenAccept(response -> {
                if (response.statusCode() == 200 && response.body().length <= MAX_BYTES) {
                    covers.put(url, "data:image/jpeg;base64," + Base64.getEncoder().encodeToString(response.body()));
                }
            }).exceptionally(failure -> null));
        }
        CompletableFuture.allOf(loading.toArray(CompletableFuture[]::new))
                .completeOnTimeout(null, WAIT_MS, TimeUnit.MILLISECONDS).join();
    }

    public String find(String artworkUrl) {
        return covers.get(artworkUrl);
    }
}
