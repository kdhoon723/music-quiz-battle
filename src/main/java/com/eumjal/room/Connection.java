//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

/** 브라우저 한 개와의 연결. send 는 기다리지 않고 바로 돌아와야 한다. */
public interface Connection {

    void send(String json);

    void close(String reason);
}
