//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

/** 신고 이유. */
public enum ReportReason {
    TITLE("제목이 불쾌해요"), WRONG_ANSWER("정답이 틀려요"), SPAM("장난으로 만든 세트"), ETC("다른 이유");

    private final String label;

    ReportReason(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }
}
