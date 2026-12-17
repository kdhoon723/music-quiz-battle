//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

/** 프로필 캐릭터 10개. code 는 이미지 파일 이름이자 DB 에 저장하는 값이다. */
public enum CharacterCode {
    CASSETTE("cassette", "카셋"),
    LP("lp", "판판"),
    KEYS("keys", "도레미"),
    HEADPHONES("headphones", "폰폰"),
    SPEAKER("speaker", "쿵쿵"),
    NOTE("note", "팔분이"),
    TAMBOURINE("tambourine", "찰랑"),
    DRUM("drum", "둥둥"),
    BOOMBOX("boombox", "킹붐"),
    MALLANG("mallang", "말랑");

    private final String code;
    private final String label;

    CharacterCode(String code, String label) {
        this.code = code;
        this.label = label;
    }

    public String getCode() {
        return code;
    }

    public String getLabel() {
        return label;
    }

    public static boolean exists(String code) {
        for (CharacterCode character : values()) {
            if (character.code.equals(code)) {
                return true;
            }
        }
        return false;
    }
}
