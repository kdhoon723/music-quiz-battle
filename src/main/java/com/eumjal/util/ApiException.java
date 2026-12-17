//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

/** 화면에 그대로 보여 줄 수 있는 오류. field 는 잘못된 입력칸 이름이고 없으면 null 이다. */
public class ApiException extends RuntimeException {

    private static final long serialVersionUID = 1L;

    private final int status;
    private final String field;

    public ApiException(int status, String field, String message) {
        super(message);
        this.status = status;
        this.field = field;
    }

    public int getStatus() {
        return status;
    }

    public String getField() {
        return field;
    }
}
