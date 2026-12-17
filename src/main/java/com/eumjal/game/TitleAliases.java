//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** iTunes 제목 하나에서 정답으로 인정할 제목들을 만든다. 예: "에잇 (feat. SUGA)" 는 "에잇" 도 정답이다. */
public final class TitleAliases {

    private static final Pattern BRACKET = Pattern.compile("[(\\[]([^)\\]]*)[)\\]]");
    private static final Pattern VERSION_TAIL = Pattern.compile("\\s+[-–]\\s+.*$");
    private static final Pattern NOT_A_TITLE = Pattern.compile(
            "(?i).*\\b(feat|ft|prod|with|ver|version|remix|live|inst|instrumental|acoustic|remaster(ed)?|from|ost|edit)\\b.*");

    private TitleAliases() {
    }

    public static List<String> from(String title) {
        Map<String, String> found = new LinkedHashMap<>();
        String bare = VERSION_TAIL.matcher(BRACKET.matcher(title).replaceAll(" ")).replaceAll("").strip();
        add(found, bare);
        add(found, title);
        Matcher bracket = BRACKET.matcher(title);
        while (bracket.find()) {
            String inner = bracket.group(1).strip();
            // "봄날 (Spring Day)" 처럼 두 언어로 적은 제목만 괄호 안도 제목으로 본다
            if (hasHangul(inner) != hasHangul(bare) && !NOT_A_TITLE.matcher(inner).matches()) {
                add(found, inner);
            }
        }
        return new ArrayList<>(found.values());
    }

    public static boolean hasHangul(String text) {
        return text.codePoints().anyMatch(c -> Character.UnicodeScript.of(c) == Character.UnicodeScript.HANGUL);
    }

    private static void add(Map<String, String> found, String alias) {
        String normalized = AnswerNormalizer.normalize(alias);
        if (!normalized.isEmpty()) {
            found.putIfAbsent(normalized, alias);
        }
    }
}
