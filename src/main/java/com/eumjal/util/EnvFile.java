//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

import java.util.HashMap;
import java.util.Map;

/** KEY=VALUE 파일을 읽는다. Properties 와 달리 값 안의 역슬래시를 그대로 둔다. */
final class EnvFile {

    private EnvFile() {
    }

    static Map<String, String> parse(String text) {
        Map<String, String> values = new HashMap<>();
        for (String line : text.split("\\R")) {
            int equals = line.indexOf('=');
            if (equals > 0 && !line.startsWith("#")) {
                values.put(line.substring(0, equals).strip(), unquote(line.substring(equals + 1).strip()));
            }
        }
        return values;
    }

    private static String unquote(String value) {
        boolean quoted = value.length() >= 2 && value.charAt(0) == value.charAt(value.length() - 1)
                && (value.charAt(0) == '"' || value.charAt(0) == '\'');
        return quoted ? value.substring(1, value.length() - 1) : value;
    }
}
