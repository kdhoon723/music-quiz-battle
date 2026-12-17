//20241476-김도훈-(2026-12-17)
import { useState } from "react";
import { sound } from "../game/sound";

interface Answer {
  title: string;
  originalTitle: string;
  artist: string;
  releaseYear: number | null;
  artworkUrl: string;
}

/** 정답이 된 노래의 표지와 제목. */
export function AnswerCard({ song }: { song: Answer }) {
  return (
    <>
      <div className="bigc">
        <img className="rv" src={song.artworkUrl} alt={`${song.title} 앨범 표지`} />
        <span className="ans">정답</span>
      </div>
      <h1 className="song">{song.title}</h1>
      <p className="art">
        {song.artist}{song.releaseYear !== null && ` · ${song.releaseYear}`}
        {song.originalTitle !== song.title && <span>원래 제목 {song.originalTitle}</span>}
      </p>
    </>
  );
}

export function ListenOn({ storeUrl, onPlay }: { storeUrl: string; onPlay: () => void }) {
  const [listening, setListening] = useState(false);
  const toggle = () => {
    if (listening) sound.stop();
    else onPlay();
    setListening(!listening);
  };
  return (
    <div className="listen">
      <button type="button" className="pp" onClick={toggle}>{listening ? "■ 멈추기" : "▶ 이어 듣기"}</button>
      <a className="am" href={storeUrl} target="_blank" rel="noreferrer">Apple Music에서 듣기</a>
    </div>
  );
}
