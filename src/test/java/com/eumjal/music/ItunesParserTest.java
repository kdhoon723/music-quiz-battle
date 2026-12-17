//20241476-김도훈-(2026-12-17)
package com.eumjal.music;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.util.List;

import org.junit.jupiter.api.Test;

class ItunesParserTest {

    @Test
    void 미리듣기가_있는_곡만_읽는다() {
        String row = "{\"kind\":\"song\",\"trackId\":%d,\"trackName\":\"밤편지\",\"artistName\":\"IU\",\"artistId\":7,"
                + "\"releaseDate\":\"2017-03-24T12:00:00Z\",\"artworkUrl100\":\"https://a/b/100x100bb.jpg\"%s}";
        String json = "{\"results\":[" + row.formatted(1, ",\"previewUrl\":\"https://p\"") + "," + row.formatted(2, "")
                + ",{\"kind\":\"music-video\"}]}";

        List<ItunesSong> songs = ItunesParser.parse(json, "US");

        assertEquals(1, songs.size());
        assertEquals(2017, songs.get(0).releaseYear());
        assertEquals("https://a/b/300x300bb.jpg", ItunesSong.artworkSize(songs.get(0).artworkUrl(), 300));
    }
}
