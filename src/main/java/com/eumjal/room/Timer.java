//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

/** 시계와 예약. 테스트에서는 실제로 기다리지 않는 가짜 시계로 바꾼다. */
public interface Timer {

    long now();

    void after(long delayMs, Runnable task);
}
