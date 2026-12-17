//20241476-김도훈-(2026-12-17)
import { describe, expect, it } from "vitest";
import { EMPTY_SET, formatStart, move, needsKorean, newItem, normalize, shownTitle, takeFacts } from "./draft";

const song = { trackId: 1, title: "You Were Beautiful", artist: "DAY6", artworkUrl: "", previewUrl: "" };

describe("세트 고치기", () => {
  it("한글 정답을 넣기 전에는 알려 주고, 넣으면 그 제목으로 보인다", () => {
    const item = newItem(song);
    expect(needsKorean(item)).toBe(true);
    const named = { ...item, aliases: ["day6 노래", "예뻤어"] };
    expect(needsKorean(named)).toBe(false);
    expect(shownTitle({ ...item, aliases: ["예뻤어"] })).toBe("예뻤어");
  });

  it("순서를 앞뒤로 옮긴다", () => {
    expect(move(["a", "b", "c", "d"], 0, 2)).toEqual(["b", "c", "a", "d"]);
    expect(move(["a", "b", "c", "d"], 3, 1)).toEqual(["a", "d", "b", "c"]);
  });

  it("들려줄 곳은 0.1초까지 보인다", () => {
    expect([0, 12_000, 4_300].map(formatStart)).toEqual(["0:00", "0:12", "0:04.3"]);
  });

  it("띄어쓰기와 부호만 다른 정답은 같은 것으로 본다", () => {
    expect(normalize("SORRY, SORRY!")).toBe(normalize("sorry sorry"));
  });

  it("저장하는 사이에 고친 것을 서버 답이 덮지 않는다", () => {
    const now = { ...EMPTY_SET, title: "새 이름", items: [{ ...newItem(song), startMs: 5_000 }, newItem({ ...song, trackId: 2 })] };
    const saved = { ...EMPTY_SET, code: "x", title: "옛 이름", items: [{ ...newItem(song), commonAliases: ["예뻤어", "You Were Beautiful"] }] };
    const merged = takeFacts(now, saved);
    expect(merged.title).toBe("새 이름");
    expect(merged.items.map((item) => item.startMs)).toEqual([5_000, 0]);
    expect(needsKorean(merged.items[0]!)).toBe(false);
  });
});
