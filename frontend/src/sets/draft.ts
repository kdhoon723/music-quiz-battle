//20241476-김도훈-(2026-12-17)
import type { DraftItem, FoundSong, SetContents, SetDraft } from "../api/client";

/** 세트를 고치는 계산. 화면과 서버를 모른다. */

export const EMPTY_SET: SetContents = { title: "", description: "", isPublic: false, tags: [], items: [] };

const hasHangul = (text: string) => /[가-힣]/.test(text);

/** 서버의 AnswerNormalizer 와 같은 규칙. 같은 정답을 두 번 넣지 않게 한다. */
export const normalize = (text: string) => text.normalize("NFKC").toLowerCase().replace(/[^\p{L}\p{N}]/gu, "");

type Titled = Pick<DraftItem, "title" | "commonAliases" | "aliases">;

/** 한글 정답이 하나도 없으면 한글로 쓴 답이 모두 오답이 된다. */
export const needsKorean = (item: Titled) => ![...item.commonAliases, ...item.aliases].some(hasHangul);

export const shownTitle = (item: Titled) => (hasHangul(item.title) ? item.title : (item.aliases.find(hasHangul) ?? item.title));

export const newItem = (song: FoundSong): DraftItem => ({ ...song, active: true, startMs: 0, commonAliases: [song.title], aliases: [] });

export function move<T>(list: T[], from: number, to: number): T[] {
  const next = [...list];
  next.splice(to, 0, ...next.splice(from, 1));
  return next;
}

/** 저장하는 사이에 더 고쳤을 수 있다. 고친 것은 그대로 두고 서버만 아는 정답과 상태만 가져온다. */
export function takeFacts(local: SetContents, saved: SetDraft): SetContents {
  const facts = new Map(saved.items.map((item) => [item.trackId, item]));
  return {
    ...local,
    items: local.items.map((item) => {
      const fact = facts.get(item.trackId);
      return fact ? { ...item, title: fact.title, active: fact.active, commonAliases: fact.commonAliases } : item;
    }),
  };
}

/** 12000 → 0:12, 12300 → 0:12.3 */
export const formatStart = (ms: number) => `0:${String(Math.floor(ms / 1000)).padStart(2, "0")}${ms % 1000 ? `.${Math.floor((ms % 1000) / 100)}` : ""}`;
