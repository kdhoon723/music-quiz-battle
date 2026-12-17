//20241476-김도훈-(2026-12-17)
import { CHARACTERS, randomCharacter, type CharacterCode } from "./characters";

export interface Profile {
  nickname: string;
  characterCode: CharacterCode;
}

const PROFILE = "eumjal.profile";
const seatKey = (code: string) => `eumjal.seat.${code}`;

/** 저장소를 막아 둔 브라우저(사생활 보호 창)에서도 게임은 된다. */
function read(storage: Storage, key: string): string | null {
  try {
    return storage.getItem(key);
  } catch {
    return null;
  }
}

function write(storage: Storage, key: string, value: string | null): void {
  try {
    if (value === null) storage.removeItem(key);
    else storage.setItem(key, value);
  } catch {
    // 저장하지 못하면 새로고침할 때 자리를 잃을 뿐이다
  }
}

/** 지난번에 쓴 닉네임과 캐릭터. 처음이면 캐릭터를 랜덤으로 붙인다. */
export function loadProfile(): Profile {
  const saved = JSON.parse(read(localStorage, PROFILE) ?? "null") as Profile | null;
  return saved && CHARACTERS.some((character) => character.code === saved.characterCode) ? saved : { nickname: "", characterCode: randomCharacter() };
}

export const saveProfile = (profile: Profile) => write(localStorage, PROFILE, JSON.stringify(profile));

const soloKey = (setCode: string) => `eumjal.solo.${setCode}`;

/** 하고 있는 혼자 연습의 번호. 새로고침하면 이어서 한다. */
export const loadSolo = (setCode: string) => read(sessionStorage, soloKey(setCode));
export const saveSolo = (setCode: string, id: string | null) => write(sessionStorage, soloKey(setCode), id);

export interface Seat {
  token: string;
  nickname: string;
}

/**
 * 자리 열쇠. 이 탭의 것(sessionStorage)이 있으면 새로고침한 것이라 바로 돌아간다.
 * 없고 localStorage 에만 있으면 탭을 닫았다 온 것이거나 옆 탭에서 하는 중이라, 돌아갈지 물어본다.
 */
export function loadSeat(code: string, from: "tab" | "browser"): Seat | null {
  return JSON.parse(read(from === "tab" ? sessionStorage : localStorage, seatKey(code)) ?? "null") as Seat | null;
}

export function saveSeat(code: string, seat: Seat): void {
  write(sessionStorage, seatKey(code), JSON.stringify(seat));
  write(localStorage, seatKey(code), JSON.stringify(seat));
}

export function forgetSeat(code: string): void {
  write(sessionStorage, seatKey(code), null);
  write(localStorage, seatKey(code), null);
}
