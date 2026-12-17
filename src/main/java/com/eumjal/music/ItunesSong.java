//20241476-김도훈-(2026-12-17)
package com.eumjal.music;

/** iTunes Search API 가 돌려준 곡 중 쓰는 값만 담는다. */
public record ItunesSong(long trackId, String title, String artist, long artistId, String album, String genre,
        Integer releaseYear, String previewUrl, String artworkUrl, String storeUrl, String country) {

    /** 주소 끝의 100x100bb 를 바꾸면 애플이 그 크기로 내준다. */
    public static String artworkSize(String artworkUrl, int size) {
        return artworkUrl.replaceFirst("/\\d+x\\d+bb\\.", "/" + size + "x" + size + "bb.");
    }
}
