//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.util.Map;

import org.junit.jupiter.api.Test;

class EnvFileTest {

    @Test
    void 값_안의_등호와_앤드와_역슬래시를_그대로_둔다() {
        assertEquals(Map.of("DB_URL", "jdbc:mysql://h/d?a=1&b=2", "DB_PASSWORD", "x\\y#z"),
                EnvFile.parse("# 설명\r\nDB_URL=jdbc:mysql://h/d?a=1&b=2\r\n\r\nDB_PASSWORD='x\\y#z'\n"));
    }
}
