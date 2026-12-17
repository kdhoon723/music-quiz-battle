//20241476-김도훈-(2026-12-17)
package com.eumjal.game;

/**
 * 한글을 두벌식 자판에서 누르는 글쇠 순서로 풀고 다시 합친다.
 * 비슷한 제목을 재거나("밤편지"와 "밤양갱"), 봇이 사람처럼 오타를 낼 때 쓴다.
 */
public final class HangulKeys {

    private static final String[] LEADS = split("ㄱ ㄲ ㄴ ㄷ ㄸ ㄹ ㅁ ㅂ ㅃ ㅅ ㅆ ㅇ ㅈ ㅉ ㅊ ㅋ ㅌ ㅍ ㅎ");
    private static final String[] VOWELS = split(
            "ㅏ ㅐ ㅑ ㅒ ㅓ ㅔ ㅕ ㅖ ㅗ ㅗㅏ ㅗㅐ ㅗㅣ ㅛ ㅜ ㅜㅓ ㅜㅔ ㅜㅣ ㅠ ㅡ ㅡㅣ ㅣ");
    private static final String[] TAILS = split(
            "- ㄱ ㄲ ㄱㅅ ㄴ ㄴㅈ ㄴㅎ ㄷ ㄹ ㄹㄱ ㄹㅁ ㄹㅂ ㄹㅅ ㄹㅌ ㄹㅍ ㄹㅎ ㅁ ㅂ ㅂㅅ ㅅ ㅆ ㅇ ㅈ ㅊ ㅋ ㅌ ㅍ ㅎ");

    private HangulKeys() {
    }

    private static String[] split(String table) {
        return table.split(" ");
    }

    public static String toKeys(String text) {
        StringBuilder keys = new StringBuilder();
        for (char c : text.toCharArray()) {
            int index = c - '가';
            if (index < 0 || index > '힣' - '가') {
                keys.append(c);
                continue;
            }
            keys.append(LEADS[index / 588]).append(VOWELS[index % 588 / 28]);
            if (index % 28 > 0) {
                keys.append(TAILS[index % 28]);
            }
        }
        return keys.toString();
    }

    public static String fromKeys(String keys) {
        StringBuilder text = new StringBuilder();
        String lead = "";
        String vowel = "";
        String tail = "";
        for (char c : keys.toCharArray()) {
            String key = String.valueOf(c);
            boolean isVowel = c >= 'ㅏ' && c <= 'ㅣ';
            boolean isConsonant = c >= 'ㄱ' && c <= 'ㅎ';
            if (isVowel && !tail.isEmpty()) {
                // 받침으로 친 자음이 다음 글자의 첫소리로 넘어간다
                flush(text, lead, vowel, tail.substring(0, tail.length() - 1));
                lead = tail.substring(tail.length() - 1);
                vowel = key;
                tail = "";
            } else if (isVowel && (vowel.isEmpty() ? !lead.isEmpty() : find(VOWELS, vowel + key) >= 0)) {
                vowel += key;
            } else if (isConsonant && !lead.isEmpty() && !vowel.isEmpty() && find(TAILS, tail + key) > 0) {
                tail += key;
            } else {
                flush(text, lead, vowel, tail);
                lead = isConsonant ? key : "";
                vowel = isVowel ? key : "";
                tail = "";
                if (!isVowel && !isConsonant) {
                    text.append(c);
                }
            }
        }
        flush(text, lead, vowel, tail);
        return text.toString();
    }

    /** 0(전혀 다름)에서 1(같음) 사이. 글쇠 순서의 편집 거리로 잰다. */
    public static double similarity(String a, String b) {
        String x = toKeys(a);
        String y = toKeys(b);
        int longest = Math.max(x.length(), y.length());
        return longest == 0 ? 1 : 1 - (double) distance(x, y) / longest;
    }

    private static int distance(String a, String b) {
        int[] previous = new int[b.length() + 1];
        for (int j = 0; j <= b.length(); j++) {
            previous[j] = j;
        }
        for (int i = 1; i <= a.length(); i++) {
            int[] current = new int[b.length() + 1];
            current[0] = i;
            for (int j = 1; j <= b.length(); j++) {
                int change = previous[j - 1] + (a.charAt(i - 1) == b.charAt(j - 1) ? 0 : 1);
                current[j] = Math.min(change, Math.min(previous[j], current[j - 1]) + 1);
            }
            previous = current;
        }
        return previous[b.length()];
    }

    private static void flush(StringBuilder text, String lead, String vowel, String tail) {
        int l = find(LEADS, lead);
        int v = find(VOWELS, vowel);
        if (l >= 0 && v >= 0) {
            text.append((char) ('가' + l * 588 + v * 28 + (tail.isEmpty() ? 0 : find(TAILS, tail))));
        } else {
            text.append(lead).append(vowel).append(tail);
        }
    }

    private static int find(String[] table, String value) {
        for (int i = 0; i < table.length; i++) {
            if (table[i].equals(value)) {
                return i;
            }
        }
        return -1;
    }
}
