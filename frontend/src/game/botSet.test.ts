//20241476-김도훈-(2026-12-18)
import { describe, expect, it } from "vitest";
import type { SetCard } from "../api/client";
import { pickBotSet } from "./botSet";

const card = (code: string): SetCard => ({ code, title: code, ownerNickname: "음잘알", ownerCharacter: "headphones", isPublic: true, songCount: 15, playCount: 0, likeCount: 0, covers: [] });
const sets = ["a", "b", "c", "d"].map(card);

describe("pickBotSet", () => {
  it("방금 한 세트는 고르지 않는다", () => {
    for (let i = 0; i < 40; i++) expect(pickBotSet(sets, "b", () => i / 40)?.code).not.toBe("b");
  });
  it("남은 세트가 모두 나올 수 있다", () => {
    const seen = new Set([0, 0.34, 0.67, 0.99].map((r) => pickBotSet(sets, "b", () => r)?.code));
    expect([...seen].sort()).toEqual(["a", "c", "d"]);
  });
  it("세트가 하나뿐이면 그 세트를 다시 고른다", () => {
    expect(pickBotSet([card("a")], "a")?.code).toBe("a");
  });
  it("세트가 없으면 없다고 한다", () => {
    expect(pickBotSet([], null)).toBeNull();
  });
});
