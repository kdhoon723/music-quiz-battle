//20241476-김도훈-(2026-12-17)
import { useEffect, useState, type FormEvent } from "react";
import { useAccount } from "../account";
import { getSets, MIN_SONGS, SET_PAGE, type ApiError, type SetCard, type SetTab } from "../api/client";
import { Avatar, Icon, Mosaic } from "./parts";

const SET_COLORS = ["yellow", "pink", "blue", "green"] as const;
export const setColor = (index: number) => SET_COLORS[index % SET_COLORS.length];

/** 탭, 검색, 세트 카드. 세트 고르기 화면과 방 안의 시트가 같이 쓴다. */
export function SetBrowser({ initialTab = "popular", playableOnly = false, onPick }: { initialTab?: SetTab; playableOnly?: boolean; onPick: (set: SetCard) => void }) {
  const { me } = useAccount();
  const [tab, setTab] = useState<SetTab>(initialTab);
  const [typed, setTyped] = useState("");
  const [query, setQuery] = useState("");
  const [page, setPage] = useState(0);
  const [sets, setSets] = useState<SetCard[] | null>(null);
  const [more, setMore] = useState(false);
  const [error, setError] = useState("");

  useEffect(() => {
    let current = true;
    getSets(tab, query, page).then(
      (found) => {
        if (!current) return;
        setSets((before) => (page === 0 ? found : [...(before ?? []), ...found]));
        setMore(found.length === SET_PAGE);
        setError("");
      },
      (failure: ApiError) => current && setError(failure.message),
    );
    return () => {
      current = false;
    };
  }, [tab, query, page]);

  const show = (nextTab: SetTab, nextQuery: string) => {
    if (nextTab === tab && nextQuery === query) return;
    setSets(null);
    setPage(0);
    setTab(nextTab);
    setQuery(nextQuery);
  };
  const search = (event: FormEvent) => {
    event.preventDefault();
    show(tab, typed.trim());
  };
  const tabs: [SetTab, string][] = [["popular", "인기"], ["recent", "최신"], ...(me ? ([["mine", "내 세트"], ["liked", "좋아요"]] as [SetTab, string][]) : [])];

  return (
    <>
      <form className="ibar search" role="search" onSubmit={search}>
        <input type="search" value={typed} maxLength={40} placeholder="세트 이름이나 태그" aria-label="세트 찾기" enterKeyHint="search" onChange={(event) => { setTyped(event.target.value); if (event.target.value === "") show(tab, ""); }} />
        <button type="submit" className="go" aria-label="찾기"><Icon name="search" size={20} /></button>
      </form>
      <div className="tabs" role="tablist">
        {tabs.map(([value, text]) => <button key={value} type="button" role="tab" aria-selected={tab === value} className={tab === value ? "on" : ""} onClick={() => show(value, query)}>{text}</button>)}
      </div>
      {error && <p className="msgline err" role="alert">{error}</p>}
      {sets?.length === 0 && <p className="lead ctr none">{query ? `"${query}"에 맞는 세트가 없어요` : tab === "liked" ? "아직 좋아요한 세트가 없어요" : "아직 만든 세트가 없어요"}</p>}
      {sets && <SetGrid sets={sets} mine={tab === "mine"} playableOnly={playableOnly} onPick={onPick} />}
      {more && <button type="button" className="btn ghost wide" onClick={() => setPage(page + 1)}>더 보기</button>}
    </>
  );
}

export function SetGrid({ sets, mine, playableOnly = false, onPick }: { sets: SetCard[]; mine: boolean; playableOnly?: boolean; onPick: (set: SetCard) => void }) {
  return (
    <div className="sgrid">
      {sets.map((set, index) => {
        const short = set.songCount < MIN_SONGS;
        return (
          <button key={set.code} type="button" className={`sc ${setColor(index)}`} disabled={playableOnly && short} onClick={() => onPick(set)}>
            <Mosaic covers={set.covers} big />
            <b>{set.title}</b>
            <span className="by">
              <Avatar code={set.ownerCharacter} size="t" round />
              {mine ? `${set.songCount}곡 · ${short ? `${MIN_SONGS}곡부터 가능` : set.isPublic ? "공개" : "비공개"}` : `${set.ownerNickname} · ${set.songCount}곡`}
            </span>
          </button>
        );
      })}
    </div>
  );
}
