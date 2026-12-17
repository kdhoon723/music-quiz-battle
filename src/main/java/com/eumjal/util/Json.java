//20241476-김도훈-(2026-12-17)
package com.eumjal.util;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;

/** JSON 변환 설정. 값이 없는 칸도 null 로 남겨 화면에서 모양이 늘 같다. */
public final class Json {

    public static final Gson GSON = new GsonBuilder().serializeNulls().disableHtmlEscaping().create();

    private Json() {
    }
}
