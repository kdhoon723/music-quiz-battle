//20241476-김도훈-(2026-12-17)
import { useEffect, useState, type KeyboardEvent } from "react";
import { useNavigate, useParams, useSearchParams } from "react-router-dom";
import { MembersOnly, useAccount } from "../account";
import { APP_ROOT, MAX_SONGS, MIN_SONGS, type SetContents } from "../api/client";
import { Avatar, Mosaic, TopBar } from "../components/parts";
import { newItem } from "../sets/draft";
import { useSetDraft } from "../sets/useSetDraft";
import { useShare } from "../share";
import { FindSongs } from "./edit/FindSongs";
import { SongList } from "./edit/SongList";
import { SongSheet } from "./edit/SongSheet";

const NEW = "new";
const STATES = { untouched: "", saving: "저장 중…", saved: "저장됨", failed: "저장 못 함" } as const;

/** 18 내 세트 만들기. 새 세트의 주소는 /sets/new/edit 이고, 처음 저장되면 코드가 붙은 주소로 바뀐다. */
export function SetEditPage() {
  return <MembersOnly><Editor /></MembersOnly>;
}

function Editor() {
  const { code: param = NEW } = useParams();
  const { me } = useAccount();
  const [search] = useSearchParams();
  const navigate = useNavigate();
  const { copied, share } = useShare();
  const fallbackTitle = `${me?.nickname}의 세트`;
  const { draft, code, state, error, edit, save } = useSetDraft(param === NEW ? null : param, fallbackTitle);
  const [opened, setOpened] = useState<number | null>(null);
  const finding = search.has("find");

  useEffect(() => {
    if (code !== null && param !== code) {
      navigate({ pathname: `/sets/${code}/edit`, search: location.search }, { replace: true });
    }
  }, [code, param, navigate, finding]);

  if (!draft) {
    return (
      <main className="scr">
        <TopBar title="내 세트 만들기" onBack={() => navigate("/sets")} />
        {error && <div className="middle"><Avatar code="mallang" size="xl" /><h1 className="ttl">{error.message}</h1></div>}
      </main>
    );
  }
  const status = (
    <span className="sm" role="status">
      {state === "failed" ? <button type="button" className="link" onClick={save}>저장 못 함 · 다시</button> : STATES[state]}
    </span>
  );
  const { items } = draft;
  const setItems = (change: (items: SetContents["items"]) => SetContents["items"]) => edit((set) => ({ ...set, items: change(set.items) }));

  if (finding) {
    return (
      <FindSongs
        picked={items.map((item) => item.trackId)}
        onAdd={(song) => setItems((all) => [...all, newItem(song)])}
        onRemove={(trackId) => setItems((all) => all.filter((item) => item.trackId !== trackId))}
        onClose={() => navigate(-1)}
      />
    );
  }
  const covers = items.map((item) => item.artworkUrl);
  const playable = items.filter((item) => item.active).length;
  const ready = playable >= MIN_SONGS && state !== "saving" && state !== "failed" && code !== null;
  const title = draft.title.trim() || fallbackTitle;
  const openedItem = items.find((item) => item.trackId === opened);

  return (
    <main className="scr">
      <TopBar title="내 세트 만들기" onBack={() => navigate("/sets?tab=mine")}>{status}</TopBar>
      <div className="setbig editing">
        <Mosaic covers={covers} />
        <div>
          <input className="input" aria-label="세트 이름" maxLength={40} placeholder={fallbackTitle} value={draft.title} onChange={(event) => edit((set) => ({ ...set, title: event.target.value }))} />
          <span className="sm">표지는 앞 4곡으로 자동</span>
        </div>
      </div>
      <textarea className="input about" aria-label="세트 설명" maxLength={200} rows={2} placeholder="어떤 노래를 모았나요? (안 써도 돼요)" value={draft.description} onChange={(event) => edit((set) => ({ ...set, description: event.target.value }))} />
      <Tags tags={draft.tags} onChange={(tags) => edit((set) => ({ ...set, tags }))} />
      <div className="tg">
        <div>
          <b>모두에게 공개</b>
          <span>끄면 링크를 받은 친구만 할 수 있어요</span>
        </div>
        <button type="button" className={`sw ${draft.isPublic ? "" : "no"}`} role="switch" aria-checked={draft.isPublic} aria-label="모두에게 공개" onClick={() => edit((set) => ({ ...set, isPublic: !set.isPublic }))} />
      </div>
      <div className="sec"><b>담은 노래</b><span>{items.length}곡{playable < MIN_SONGS && ` · ${MIN_SONGS}곡부터 할 수 있어요`}</span></div>
      {state === "failed" && (
        <p className="msgline err" role="alert">
          {error?.message}
          {error?.status === 401 && <> · <a className="link" href={`${APP_ROOT}/login`} target="_blank" rel="noreferrer">새 창에서 로그인</a>하고 다시 저장해 주세요</>}
        </p>
      )}
      <SongList items={items} onOpen={setOpened} onMove={(next) => setItems(() => next)} />
      <button type="button" className="addbot find" disabled={items.length >= MAX_SONGS} onClick={() => navigate("?find=1")}>+ 노래 찾아서 담기</button>
      <div className="row2 end">
        <button type="button" className="btn ghost" disabled={!ready} onClick={() => share(`${title} · ${playable}곡, 1초 듣고 맞혀 봐`, `/sets/${code}`)}>{copied ? "복사했어요" : "친구에게 보내기"}</button>
        <button type="button" className="btn blue" disabled={!ready} onClick={() => navigate("/rooms/new", { state: { set: { code, title, songCount: playable, covers: covers.slice(0, 4) } } })}>방 만들기</button>
      </div>
      {openedItem && (
        <SongSheet
          key={openedItem.trackId}
          item={openedItem}
          onClose={() => setOpened(null)}
          onSave={(changed) => {
            setItems((all) => all.map((item) => (item.trackId === changed.trackId ? { ...item, startMs: changed.startMs, aliases: changed.aliases } : item)));
            setOpened(null);
          }}
          onRemove={() => {
            setItems((all) => all.filter((item) => item.trackId !== openedItem.trackId));
            setOpened(null);
          }}
        />
      )}
    </main>
  );
}

const MAX_TAGS = 5;

function Tags({ tags, onChange }: { tags: string[]; onChange: (tags: string[]) => void }) {
  const [text, setText] = useState("");
  const add = () => {
    const tag = text.trim().replace(/^#+/, "").trim();
    if (tag !== "" && !tags.includes(tag)) onChange([...tags, tag]);
    setText("");
  };
  const onKey = (event: KeyboardEvent) => {
    // 한글을 조합하는 중의 Enter 는 글자를 끝내는 것이라 건너뛴다
    if (event.key === "Enter" && !event.nativeEvent.isComposing) {
      event.preventDefault();
      add();
    }
  };
  return (
    <div className="alias">
      {tags.map((tag) => <button key={tag} type="button" aria-label={`태그 ${tag} 빼기`} onClick={() => onChange(tags.filter((other) => other !== tag))}>#{tag} ×</button>)}
      {tags.length < MAX_TAGS && <input aria-label="태그 추가" placeholder="+ 태그" maxLength={20} enterKeyHint="done" value={text} onChange={(event) => setText(event.target.value)} onKeyDown={onKey} onBlur={add} />}
    </div>
  );
}
