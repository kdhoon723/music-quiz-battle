//20241476-김도훈-(2026-12-17)
import { describe, expect, it } from "vitest";
import { describeDay, describeOthers, skillHistory } from "./format";

describe("내 정보", () => {
  it("같이 한 사람 이름에 맞는 조사를 붙인다", () => {
    expect([["민지", "현우"], ["킹붐"], ["Bob"], ["가", "나", "다", "라"], []].map(describeOthers)).toEqual(["민지, 현우와", "킹붐과", "Bob와", "5명", "혼자"]);
  });

  it("자정을 넘기면 어제가 된다", () => {
    const now = new Date(2026, 11, 17, 0, 10).getTime();
    expect([now, now - 20 * 60_000, new Date(2026, 11, 14, 23).getTime()].map((time) => describeDay(time, now))).toEqual(["오늘", "어제", "12월 14일"]);
  });

  it("지금 점수에서 거꾸로 지난 점수를 구한다", () => {
    expect(skillHistory(1_031, [34, -3])).toEqual([1_000, 997, 1_031]);
  });
});
