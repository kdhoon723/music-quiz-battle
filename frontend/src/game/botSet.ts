//20241476-김도훈-(2026-12-18)
import type { SetCard } from "../api/client";

const LAST = "eumjal.lastBotSet";

/** 봇 대결 세트를 공식 세트 가운데 랜덤으로 고른다. 방금 한 세트는 다른 세트가 있으면 피한다. */
export function pickBotSet(sets: SetCard[], lastCode: string | null, random = Math.random): SetCard | null {
  const others = sets.filter((set) => set.code !== lastCode);
  const pool = others.length > 0 ? others : sets;
  return pool[Math.floor(random() * pool.length)] ?? null;
}

export function loadLastBotSet(): string | null {
  try {
    return localStorage.getItem(LAST);
  } catch {
    return null;
  }
}

export function saveLastBotSet(code: string): void {
  try {
    localStorage.setItem(LAST, code);
  } catch {
    // 저장하지 못하면 다음에 같은 세트가 나올 수 있을 뿐이다
  }
}
