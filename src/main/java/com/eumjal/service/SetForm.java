//20241476-김도훈-(2026-12-17)
package com.eumjal.service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import com.eumjal.game.AnswerNormalizer;
import com.eumjal.util.ApiException;

/** 세트 저장 입력. 화면은 세트 전체를 한 번에 보내고, 서버는 그 모양 그대로 저장한다. */
public record SetForm(String title, String description, boolean isPublic, List<String> tags, List<Item> items) {

    public static final int MAX_ITEMS = 100;
    /** 미리듣기 30초 안에서 4초까지 들려줄 수 있는 마지막 시작 지점. */
    public static final int MAX_START_MS = 26_000;
    private static final int MAX_TAGS = 5;
    private static final int MAX_ALIASES = 10;

    public record Item(long trackId, int startMs, List<String> aliases) {
    }

    public SetForm check() {
        String name = title == null ? "" : title.strip();
        if (name.isEmpty() || name.length() > 40) {
            throw new ApiException(400, "title", "세트 이름은 1~40자예요");
        }
        String text = description == null ? "" : description.strip();
        if (text.length() > 200) {
            throw new ApiException(400, "description", "설명은 200자까지예요");
        }
        return new SetForm(name, text, isPublic, checkTags(), checkItems());
    }

    private List<String> checkTags() {
        Set<String> checked = new LinkedHashSet<>();
        for (String tag : tags == null ? List.<String>of() : tags) {
            String name = tag == null ? "" : tag.strip().replaceFirst("^#+", "");
            if (name.isEmpty() || name.length() > 20) {
                throw new ApiException(400, "tags", "태그는 1~20자예요");
            }
            checked.add(name);
        }
        if (checked.size() > MAX_TAGS) {
            throw new ApiException(400, "tags", "태그는 " + MAX_TAGS + "개까지예요");
        }
        return List.copyOf(checked);
    }

    private List<Item> checkItems() {
        List<Item> given = items == null ? List.of() : items;
        if (given.size() > MAX_ITEMS) {
            throw new ApiException(400, "items", "한 세트에 " + MAX_ITEMS + "곡까지 담을 수 있어요");
        }
        Map<Long, Item> checked = new LinkedHashMap<>();
        for (Item item : given) {
            if (item == null || item.trackId <= 0) {
                throw new ApiException(400, "items", "곡 번호가 없어요");
            }
            if (item.startMs < 0 || item.startMs > MAX_START_MS) {
                throw new ApiException(400, "items", "들려줄 곳은 0~26초 사이예요");
            }
            if (checked.put(item.trackId, new Item(item.trackId, item.startMs, checkAliases(item))) != null) {
                throw new ApiException(400, "items", "같은 곡이 두 번 들어 있어요");
            }
        }
        return List.copyOf(checked.values());
    }

    private static List<String> checkAliases(Item item) {
        Map<String, String> checked = new LinkedHashMap<>();
        for (String alias : item.aliases == null ? List.<String>of() : item.aliases) {
            String text = alias == null ? "" : alias.strip();
            String normalized = AnswerNormalizer.normalize(text);
            if (normalized.isEmpty() || text.length() > 100) {
                throw new ApiException(400, "items", "정답은 글자가 들어간 1~100자예요");
            }
            checked.putIfAbsent(normalized, text);
        }
        if (checked.size() > MAX_ALIASES) {
            throw new ApiException(400, "items", "정답은 한 곡에 " + MAX_ALIASES + "개까지예요");
        }
        return new ArrayList<>(checked.values());
    }
}
