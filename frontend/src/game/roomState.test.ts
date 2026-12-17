//20241476-김도훈-(2026-12-17)
import { describe, expect, it } from "vitest";
import type { Play, Prepare, RoomState, ServerMessage } from "./messages";
import { EMPTY_VIEW, reduceRoom, type RoomAction, type RoomView } from "./roomState";

const state = (phase: RoomState["phase"]): RoomState => ({
  type: "STATE",
  code: "ABCD",
  phase,
  hostId: 1,
  set: { code: "s", title: "세트", songCount: 5, covers: [] },
  settings: { songCount: 5, stageMode: "FULL", answerMode: "TEXT", showWrong: true, botLevel: "NORMAL" },
  players: [{ id: 1, nickname: "나", characterCode: "drum", playerType: "GUEST", botId: null, persona: null, ready: true, connected: true, playing: true, solved: false, score: 0 }],
});
const prepare = (round: number): Prepare => ({ type: "PREPARE", round, total: 5, previewUrl: "", startMs: 0, blurCover: null, choices: [] });
const play = (stage: 1 | 2 | 4): Play => ({ type: "PLAY", round: 1, stage, startAt: 0, durationMs: 1000, answerUntil: 0, tries: 3 });
const joined: ServerMessage = { type: "JOINED", playerId: 1, token: "t", triesLeft: 0, solved: false };
const correct: ServerMessage = { type: "CORRECT", playerId: 1, stage: 1, score: 1100, total: 1100, elapsedMs: 900 };
const finished: ServerMessage = { type: "FINISHED", ranking: [], championId: null, bestMoment: null, songs: [] };

const run = (...actions: RoomAction[]): RoomView => actions.reduce(reduceRoom, EMPTY_VIEW);

describe("방 화면 상태", () => {
  it("맞히면 점수가 오르고, 다음 곡에서는 다시 풀 수 있다", () => {
    const solved = run(joined, state("PREPARING"), prepare(1), play(1), correct);
    expect(solved.solved).toBe(true);
    expect(solved.room?.players[0]?.score).toBe(1100);
    expect(reduceRoom(solved, prepare(2)).solved).toBe(false);
  });

  it("틀릴 때마다 남은 기회가 줄고, 다음 단계에서 다시 찬다", () => {
    const wrong = run(joined, state("PREPARING"), prepare(1), play(1), { type: "WRONG", playerId: 1, text: "밤", near: false, triesLeft: 2 });
    expect(wrong.triesLeft).toBe(2);
    expect(reduceRoom(wrong, play(2)).triesLeft).toBe(3);
  });

  it("새로고침으로 돌아와도 이미 맞힌 곡은 맞힌 채로, 쓴 기회는 쓴 채로 있다", () => {
    expect(run({ ...joined, solved: true }, state("LISTENING"), prepare(3), play(2)).solved).toBe(true);
    expect(run({ ...joined, triesLeft: 1 }, state("LISTENING"), prepare(3), play(2)).triesLeft).toBe(1);
  });

  it("친구가 먼저 한 판 더를 눌러도 내가 닫을 때까지 결과가 남는다", () => {
    const result = run(joined, state("FINISHED"), finished, state("LOBBY"));
    expect(result.screen).toBe("result");
    expect(reduceRoom(result, { type: "CLOSE_RESULT" }).screen).toBe("lobby");
    expect(reduceRoom(result, prepare(1)).screen).toBe("round");
  });
});
