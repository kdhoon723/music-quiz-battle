//20241476-김도훈-(2026-12-17)
import type { CharacterCode } from "../game/characters";
import type { RoomSettings } from "../game/messages";

/** 서버 앱의 주소 앞부분. JSP 가 적어 준다(예: /eumjal). */
export const APP_ROOT = document.querySelector<HTMLMetaElement>('meta[name="app-root"]')?.content ?? "";

/** 서버가 거절한 까닭. message 는 그대로 화면에 보여 준다. */
export class ApiError extends Error {
  constructor(readonly status: number, message: string, readonly field: string | null = null) {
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
  if (response.status === 204) return undefined as T;
  const body = (await response.json().catch(() => null)) as (T & { message?: string; field?: string }) | null;
  if (!response.ok || body === null) {
    throw new ApiError(response.status, body?.message ?? "서버가 잠깐 쉬고 있어요. 다시 해 주세요", body?.field ?? null);
  }
  return body;
}

const send = <T>(method: "POST" | "PUT" | "DELETE", path: string, body: unknown) =>
  // keepalive 는 저장하는 도중에 창을 닫아도 끝까지 보내게 한다
  request<T>(path, { method, headers: { "Content-Type": "application/json" }, body: JSON.stringify(body), keepalive: true });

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
  isPublic: boolean;
  songCount: number;
  playCount: number;
  likeCount: number;
  covers: string[];
}

/** 방을 만들 때 필요한 만큼의 세트. */
export type PickedSet = Pick<SetCard, "code" | "title" | "songCount" | "covers">;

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
export const createRoom = (room: NewRoom) => send<{ code: string; token: string }>("POST", "/rooms", room);

export interface User {
  loginId: string;
  nickname: string;
  characterCode: CharacterCode;
  skillScore: number;
}

interface Me {
  user?: User | null;
}

export const getMe = async () => (await request<Me>("/auth/me")).user ?? null;
export const login = async (loginId: string, password: string) => (await send<Me>("POST", "/auth/login", { loginId, password })).user as User;
export const signup = async (form: { loginId: string; password: string; nickname: string; characterCode: CharacterCode }) => (await send<Me>("POST", "/auth/signup", form)).user as User;
export const logout = () => send<Me>("POST", "/auth/logout", {});
export const isIdAvailable = async (loginId: string) => (await request<{ available: boolean }>(`/auth/available?loginId=${encodeURIComponent(loginId)}`)).available;

export type SetTab = "popular" | "recent" | "mine" | "liked";
export type Difficulty = "EASY" | "NORMAL" | "HARD";
/** 목록은 한 번에 이만큼 온다. */
export const SET_PAGE = 20;
/** 이만큼은 있어야 방을 열 수 있다. */
export const MIN_SONGS = 5;
export const MAX_SONGS = 100;

export interface SetDetail {
  card: SetCard;
  description: string;
  tags: string[];
  mine: boolean;
  liked: boolean;
  playable: boolean;
  difficulty: Record<Difficulty, number>;
}

export interface FoundSong {
  trackId: number;
  title: string;
  artist: string;
  releaseYear?: number;
  artworkUrl: string;
  previewUrl: string;
}

/** commonAliases 는 모든 세트에서 쓰는 정답이라 지울 수 없고, aliases 는 이 세트에만 넣은 정답이다. */
export interface DraftItem extends FoundSong {
  active: boolean;
  startMs: number;
  commonAliases: string[];
  aliases: string[];
}

export interface SetContents {
  title: string;
  description: string;
  isPublic: boolean;
  tags: string[];
  items: DraftItem[];
}

export interface SetDraft extends SetContents {
  code: string;
}

export const getSets = async (tab: SetTab, query = "", page = 0) => (await request<{ sets: SetCard[] }>(`/sets?${new URLSearchParams({ tab, q: query, page: String(page) })}`)).sets;
export const getOfficialSets = async () => (await request<{ sets: SetCard[] }>("/sets?tab=official")).sets;
export const getSet = (code: string) => request<SetDetail>(`/sets/${encodeURIComponent(code)}`);
export const getDraft = (code: string) => request<SetDraft>(`/sets/${encodeURIComponent(code)}/edit`);
export const deleteSet = (code: string) => request<void>(`/sets/${encodeURIComponent(code)}`, { method: "DELETE" });
export const searchSongs = async (query: string) => (await request<{ songs: FoundSong[] }>(`/songs?q=${encodeURIComponent(query)}`)).songs;

export function saveSet(code: string | null, set: SetContents): Promise<SetDraft> {
  const form = { ...set, items: set.items.map(({ trackId, startMs, aliases }) => ({ trackId, startMs, aliases })) };
  return code === null ? send("POST", "/sets", form) : send("PUT", `/sets/${encodeURIComponent(code)}`, form);
}

export interface RankRow {
  rank: number;
  nickname: string;
  characterCode: CharacterCode;
  score: number;
  me: boolean;
}

/** 혼자 연습 순위. 같은 곡 수로 한 판끼리 겨룬다. */
export interface SoloRanking {
  songCount: number;
  top: RankRow[];
  mine: RankRow | null;
}

export type ReportReason = "TITLE" | "WRONG_ANSWER" | "SPAM" | "ETC";

const setPath = (code: string, action: string) => `/sets/${encodeURIComponent(code)}/${action}`;
export const getRanking = (code: string) => request<SoloRanking>(setPath(code, "ranking"));
export const likeSet = (code: string, liked: boolean) => send<{ liked: boolean; likeCount: number }>(liked ? "PUT" : "DELETE", setPath(code, "like"), {});
export const copySet = (code: string) => send<SetDraft>("POST", setPath(code, "copy"), {});
export const reportSet = (code: string, reason: ReportReason, detail: string) => send<void>("POST", setPath(code, "report"), { reason, detail });

export interface SoloSong {
  title: string;
  artist: string;
  artworkUrl: string;
  previewUrl: string;
  startMs: number;
  /** null 이면 못 맞힌 곡이다. */
  stage: number | null;
  score: number;
}

export interface SoloResult {
  saved: boolean;
  member: boolean;
  rank: number | null;
  best: boolean;
  correctCount: number;
  firstStageCount: number;
  skillDelta: number;
  songs: SoloSong[];
}

/** 혼자 연습의 지금 모습. 서버는 무엇을 하든 이것으로 답한다. */
export interface Solo {
  id: string;
  setCode: string;
  setTitle: string;
  phase: "READY" | "LISTENING" | "REVEAL" | "FINISHED";
  round: number;
  total: number;
  score: number;
  previewUrl: string;
  startMs: number;
  blurCover: string | null;
  stage: number | null;
  /** 이 단계가 시작된 뒤 지난 시간. 아직 소리가 나기 전이면 음수다. */
  elapsedMs: number | null;
  triesLeft: number;
  wrong: { text: string; near: boolean }[];
  reveal: { title: string; originalTitle: string; artist: string; releaseYear: number | null; artworkUrl: string; storeUrl: string; stage: number | null; score: number } | null;
  result: SoloResult | null;
}

export type SoloAction = { name: "listen"; seconds: number } | { name: "answer"; text: string } | { name: "reveal" } | { name: "next" };

export const startSolo = (setCode: string, profile: { nickname: string; characterCode: CharacterCode }) => send<Solo>("POST", "/solo", { setCode, ...profile });
export const getSolo = (id: string) => request<Solo>(`/solo/${encodeURIComponent(id)}`);
export const actSolo = (id: string, round: number, { name, ...rest }: SoloAction) => send<Solo>("POST", `/solo/${encodeURIComponent(id)}/${name}`, { round, ...rest });

export interface MyStats {
  games: number;
  wins: number;
  correct: number;
  songs: number;
  fastestMs: number | null;
  /** 몇 초에 맞혔는지. 열쇠는 1, 2, 4 다. */
  stages: Record<string, number>;
  /** 최근 판에서 바뀐 실력 점수. 새 것부터 온다. */
  skillDeltas: number[];
}

export interface PastGame {
  setCode: string | null;
  setTitle: string;
  covers: string[];
  endedAt: number;
  solo: boolean;
  rank: number;
  score: number;
  correctCount: number;
  songCount: number;
  others: string[];
}

export const getMyPage = () => request<{ user: User; stats: MyStats }>("/me");
export const getMyGames = async (page: number) => (await request<{ games: PastGame[] }>(`/me/games?page=${page}`)).games;
export const changeProfile = (profile: { nickname: string; characterCode: CharacterCode }) => send<User>("PUT", "/me/profile", profile);
export const changePassword = (current: string, next: string) => send<void>("PUT", "/me/password", { current, next });
