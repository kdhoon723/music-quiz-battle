//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class RateLimiterTest {

    @Test
    void 주소마다_따로_세고_시간이_지나면_다시_된다() {
        RateLimiter limiter = new RateLimiter(2, 1_000);
        assertTrue(limiter.allow("a", 0));
        assertTrue(limiter.allow("a", 500));
        assertFalse(limiter.allow("a", 999));
        assertTrue(limiter.allow("b", 999));
        assertTrue(limiter.allow("a", 1_000));
        assertFalse(limiter.allow("a", 1_001));
    }
}
