//20241476-김도훈-(2026-12-17)
import { useEffect, useRef, useState, type FormEvent } from "react";
import { MAX_SONGS, searchSongs, type ApiError, type FoundSong } from "../../api/client";
import { Icon, TopBar } from "../../components/parts";
import { sound } from "../../game/sound";

interface Props {
  picked: number[];
  onAdd: (song: FoundSong) => void;
  onRemove: (trackId: number) => void;
  onClose: () => void;
}

/** 19 노래 찾기 */
export function FindSongs({ picked, onAdd, onRemove, onClose }: Props) {
  const [text, setText] = useState("");
  const [songs, setSongs] = useState<FoundSong[] | null>(null);
  const [searching, setSearching] = useState(false);
  const [error, setError] = useState("");
  const [playing, setPlaying] = useState<number | null>(null);
  const turn = useRef(0);
  useEffect(() => () => sound.stop(), []);

  const search = async (event: FormEvent) => {
    event.preventDefault();
    const query = text.trim();
    if (query === "") return;
    const mine = ++turn.current;
    (document.activeElement as HTMLElement | null)?.blur();
    setSearching(true);
    try {
      const found = await searchSongs(query);
      if (mine !== turn.current) return;
      setSongs(found);
      setError("");
    } catch (failure) {
      if (mine !== turn.current) return;
      setError((failure as ApiError).message);
    }
    setSearching(false);
  };
  const listen = (song: FoundSong) => {
    sound.stop();
    if (playing === song.trackId) {
      setPlaying(null);
      return;
    }
    sound.unlock();
    setPlaying(song.trackId);
    sound.playOn(song.previewUrl, 0).catch(() => setError("미리듣기를 불러오지 못했어요"));
  };
  return (
    <main className="scr">
      <TopBar title="노래 찾기" onBack={onClose}><span className="sm">{picked.length}곡 담음</span></TopBar>
      <form className="ibar" role="search" onSubmit={search}>
        <input type="search" autoFocus maxLength={60} value={text} placeholder="노래 제목이나 가수" aria-label="노래 찾기" enterKeyHint="search" autoComplete="off" onChange={(event) => setText(event.target.value)} />
        <button type="submit" className="go" aria-label="찾기"><Icon name="search" size={20} /></button>
      </form>
      <p className="fine left" role="status">{searching ? "찾는 중…" : songs?.length === 0 ? "찾는 노래가 없어요" : "표지를 누르면 미리 들을 수 있어요."}</p>
      {error && <p className="msgline err" role="alert">{error}</p>}
      {songs?.map((song) => {
        const added = picked.includes(song.trackId);
        return (
          <div key={song.trackId} className="songrow">
            <button type="button" className="cover" aria-label={`${song.title} ${playing === song.trackId ? "멈추기" : "미리 듣기"}`} onClick={() => listen(song)}>
              <img src={song.artworkUrl} alt="" loading="lazy" />
              <Icon name={playing === song.trackId ? "stop" : "play"} size={20} fill="#fff" />
            </button>
            <div><b>{song.title}</b><span>{song.artist}{song.releaseYear && ` · ${song.releaseYear}`}</span></div>
            <button type="button" className={`pill ${added ? "k" : "y"}`} aria-pressed={added} disabled={!added && picked.length >= MAX_SONGS} onClick={() => (added ? onRemove(song.trackId) : onAdd(song))}>{added ? "담음 ✓" : "담기"}</button>
          </div>
        );
      })}
      <p className="tip"><b>찾는 노래가 없나요?</b><br />영어 제목으로도 찾아보세요. 밤편지는 Through the Night로 나와요. Apple Music에 없는 노래는 담을 수 없어요.</p>
      <div className="stick"><button type="button" className="btn blue wide" onClick={onClose}>다 담았어</button></div>
    </main>
  );
}
