//20241476-김도훈-(2026-12-17)
import type { CharacterCode } from "../game/characters";
import type { RoomSettings } from "../game/messages";

/** 서버 앱의 주소 앞부분. JSP 가 적어 준다(예: /eumjal). */
export const APP_ROOT = document.querySelector<HTMLMetaElement>('meta[name="app-root"]')?.content ?? "";

/** 서버가 거절한 까닭. message 는 그대로 화면에 보여 준다. */
export class ApiError extends Error {
  constructor(readonly status: number, message: string) {
    super(message);
  }
}

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  let response: Response;
  try {
    response = await fetch(`${APP_ROOT}/api${path}`, init);
  } catch {
    throw new ApiError(0, "인터넷 연결을 확인해 주세요");
  }
  const body = (await response.json().catch(() => null)) as (T & { message?: string }) | null;
  if (!response.ok || body === null) {
    throw new ApiError(response.status, body?.message ?? "서버가 잠깐 쉬고 있어요. 다시 해 주세요");
  }
  return body;
}

export interface RoomPreview {
  code: string;
  setTitle: string;
  covers: string[];
  tags: string[];
  songCount: number;
  hostNickname: string;
  hostCharacter: CharacterCode;
  maxPlayers: number;
  playing: boolean;
  players: { nickname: string; characterCode: CharacterCode; bot: boolean }[];
}

export interface SetCard {
  code: string;
  title: string;
  ownerNickname: string;
  ownerCharacter: CharacterCode;
  songCount: number;
  playCount: number;
  covers: string[];
}

export interface BotCard {
  id: number;
  name: string;
  persona: string;
  characterCode: CharacterCode;
}

export interface NewRoom {
  nickname: string;
  characterCode: CharacterCode;
  setCode: string;
  settings: RoomSettings;
  botIds: number[];
}

export const getRoom = (code: string) => request<RoomPreview>(`/rooms/${encodeURIComponent(code)}`);
export const getBots = async () => (await request<{ bots: BotCard[] }>("/bots")).bots;
export const getSets = async (tab: "popular" | "recent") => (await request<{ sets: SetCard[] }>(`/sets?tab=${tab}`)).sets;
export const createRoom = (room: NewRoom) =>
  request<{ code: string; token: string }>("/rooms", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(room),
  });
