//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

import java.util.ArrayDeque;
import java.util.Deque;
import java.util.HashMap;
import java.util.Map;

/** 같은 주소가 정해진 시간 안에 몇 번까지 할 수 있는지 센다. */
public final class RateLimiter {

    private final int limit;
    private final long windowMs;
    private final Map<String, Deque<Long>> history = new HashMap<>();

    public RateLimiter(int limit, long windowMs) {
        this.limit = limit;
        this.windowMs = windowMs;
    }

    public synchronized boolean allow(String key, long now) {
        // 다시 오지 않는 주소가 쌓이지 않게 지난 기록을 함께 지운다
        history.values().removeIf(times -> {
            times.removeIf(time -> now - time >= windowMs);
            return times.isEmpty();
        });
        Deque<Long> times = history.computeIfAbsent(key, unused -> new ArrayDeque<>());
        if (times.size() >= limit) {
            return false;
        }
        times.add(now);
        return true;
    }
}
