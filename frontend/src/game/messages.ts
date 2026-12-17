//20241476-김도훈-(2026-12-17)
import type { CharacterCode } from "./characters";

/** 서버의 ServerMessage.java, ClientMessage.java 와 짝이 되는 모양. 설명은 docs/architecture.md 에 있다. */

export interface RoomSettings {
  songCount: number;
  stageMode: "ONE" | "FULL";
  answerMode: "TEXT" | "CHOICE";
  showWrong: boolean;
  botLevel: "EASY" | "NORMAL" | "HARD";
}

export const DEFAULT_SETTINGS: RoomSettings = { songCount: 10, stageMode: "FULL", answerMode: "TEXT", showWrong: true, botLevel: "NORMAL" };

export interface Player {
  id: number;
  nickname: string;
  characterCode: CharacterCode;
  playerType: "USER" | "GUEST" | "BOT";
  botId: number | null;
  persona: string | null;
  ready: boolean;
  connected: boolean;
  playing: boolean;
  solved: boolean;
  score: number;
}

export interface RoomState {
  type: "STATE";
  code: string;
  phase: "LOBBY" | "PREPARING" | "LISTENING" | "REVEAL" | "FINISHED";
  hostId: number;
  set: { code: string; title: string; songCount: number; covers: string[] };
  settings: RoomSettings;
  players: Player[];
}

export interface Prepare {
  type: "PREPARE";
  round: number;
  total: number;
  previewUrl: string;
  startMs: number;
  blurCover: string | null;
  choices: string[];
}

export interface Play {
  type: "PLAY";
  round: number;
  stage: 1 | 2 | 4;
  startAt: number;
  durationMs: number;
  answerUntil: number;
  tries: number;
}

export interface Reveal {
  type: "REVEAL";
  round: number;
  total: number;
  title: string;
  originalTitle: string;
  artist: string;
  releaseYear: number | null;
  artworkUrl: string;
  storeUrl: string;
  results: { playerId: number; stage: number | null; elapsedMs: number; score: number; total: number }[];
  nextAt: number;
}

export interface Ranking {
  playerId: number;
  nickname: string;
  characterCode: CharacterCode;
  playerType: Player["playerType"];
  rank: number;
  score: number;
  correctCount: number;
  firstStageCount: number;
  averageMs: number;
  skillDelta: number;
}

export interface Finished {
  type: "FINISHED";
  ranking: Ranking[];
  championId: number | null;
  bestMoment: { playerId: number; nickname: string; title: string; stage: number; elapsedMs: number } | null;
  songs: { title: string; artist: string; artworkUrl: string; storeUrl: string; solvedBy: number[] }[];
}

export type ServerMessage =
  | RoomState
  | Prepare
  | Play
  | Reveal
  | Finished
  | { type: "JOINED"; playerId: number; token: string; triesLeft: number; solved: boolean }
  | { type: "WRONG"; playerId: number; text: string | null; near: boolean; triesLeft: number | null }
  | { type: "CORRECT"; playerId: number; stage: number; score: number; total: number; elapsedMs: number }
  | { type: "CHAT"; playerId: number; text: string; hidden: boolean }
  | { type: "REACTION"; playerId: number; text: string }
  | { type: "SAVED"; shareCode: string | null }
  | { type: "ERROR"; message: string; field: string | null }
  | { type: "CLOSED"; message: string }
  | { type: "TIME"; clientTime: number; serverTime: number };

export type ClientMessage =
  | { type: "TIME"; clientTime: number }
  | { type: "JOIN"; token?: string; nickname?: string; characterCode?: CharacterCode }
  | { type: "READY"; ready: boolean }
  | { type: "PROFILE"; nickname?: string; characterCode?: CharacterCode }
  | { type: "SETTINGS"; settings: RoomSettings }
  | { type: "SET"; setCode: string }
  | { type: "BOT_ADD" | "BOT_REMOVE"; botId: number }
  | { type: "START"; force: boolean }
  | { type: "LOADED"; round: number }
  | { type: "ANSWER" | "CHAT" | "REACTION"; text: string }
  | { type: "AGAIN" | "LEAVE" };

export const REACTIONS = ["ㅋㅋㅋ", "헐", "아깝다", "나이스", "뭐지", "한 번만 더"] as const;
