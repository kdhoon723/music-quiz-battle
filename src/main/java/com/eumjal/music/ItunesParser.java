//20241476-김도훈-(2026-12-17)
package com.eumjal.music;

import java.util.ArrayList;
import java.util.List;

import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

/** iTunes 응답 JSON 을 ItunesSong 으로 바꾼다. 미리듣기가 없는 곡은 문제로 낼 수 없어 버린다. */
final class ItunesParser {

    private ItunesParser() {
    }

    static List<ItunesSong> parse(String json, String country) {
        List<ItunesSong> songs = new ArrayList<>();
        for (JsonElement element : JsonParser.parseString(json).getAsJsonObject().getAsJsonArray("results")) {
            JsonObject row = element.getAsJsonObject();
            if (!"song".equals(text(row, "kind")) || text(row, "previewUrl") == null
                    || text(row, "artworkUrl100") == null || !row.has("artistId")) {
                continue;
            }
            String released = text(row, "releaseDate");
            songs.add(new ItunesSong(row.get("trackId").getAsLong(), text(row, "trackName"), text(row, "artistName"),
                    row.get("artistId").getAsLong(), text(row, "collectionName"), text(row, "primaryGenreName"),
                    released == null ? null : Integer.valueOf(released.substring(0, 4)), text(row, "previewUrl"),
                    text(row, "artworkUrl100"), text(row, "trackViewUrl"), country));
        }
        return songs;
    }

    private static String text(JsonObject row, String name) {
        return row.has(name) && !row.get(name).isJsonNull() ? row.get(name).getAsString() : null;
    }
}
