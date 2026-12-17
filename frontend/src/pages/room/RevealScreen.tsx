//20241476-김도훈-(2026-12-17)
import { useEffect, useRef, useState } from "react";
import { Avatar, formatScore } from "../../components/parts";
import type { Reveal } from "../../game/messages";
import { findPlayer } from "../../game/roomState";
import { sound } from "../../game/sound";
import type { RoomControls } from "../../game/useRoom";
import { Progress } from "./Progress";

/** 05 정답 공개 */
export function RevealScreen({ room }: { room: RoomControls }) {
  const { view, toLocal, playSong } = room;
  const [listening, setListening] = useState(false);
  const reveal = view.reveal as Reveal;
  const me = findPlayer(view, view.myId);
  const speaker = findPlayer(view, view.lastSpeaker);
  const last = reveal.round === reveal.total;
  const results = [...reveal.results].sort((a, b) => b.score - a.score);
  const listen = () => {
    if (listening) sound.stop();
    else playSong();
    setListening(!listening);
  };
  return (
    <main className="scr">
      <Progress round={reveal.round} total={reveal.total} done score={me?.score ?? 0} />
      <div className="bigc">
        <img className="rv" src={reveal.artworkUrl} alt={`${reveal.title} 앨범 표지`} />
        <span className="ans">정답</span>
      </div>
      <h1 className="song">{reveal.title}</h1>
      <p className="art">
        {reveal.artist}{reveal.releaseYear !== null && ` · ${reveal.releaseYear}`}
        {reveal.originalTitle !== reveal.title && <span>원래 제목 {reveal.originalTitle}</span>}
      </p>
      <div className="who">
        {results.map((result) => {
          const player = findPlayer(view, result.playerId);
          if (!player) return null;
          const solved = result.stage !== null;
          return (
            <div key={result.playerId} className={`w ${solved ? "" : "x"} ${result.playerId === view.myId ? "mine" : ""}`}>
              <Avatar code={player.characterCode} />
              <b>{result.playerId === view.myId ? "나" : player.nickname}</b>
              <span>{solved ? `${result.stage}초` : "못 맞힘"}</span>
              <em>{solved ? `+${formatScore(result.score)}` : "0"}</em>
            </div>
          );
        })}
      </div>
      {speaker && view.lastSpeaker !== null && (
        <div className="quip"><Avatar code={speaker.characterCode} size="m" /><p className="bub">{view.lastWords[view.lastSpeaker]}</p></div>
      )}
      <div className="listen">
        <button type="button" className="pp" onClick={listen}>{listening ? "■ 멈추기" : "▶ 이어 듣기"}</button>
        <a className="am" href={reveal.storeUrl} target="_blank" rel="noreferrer">Apple Music에서 듣기</a>
      </div>
      <NextBar key={reveal.round} until={toLocal(reveal.nextAt)} label={last ? "결과까지" : "다음 곡까지"} />
    </main>
  );
}

function NextBar({ until, label }: { until: number; label: string }) {
  const bar = useRef<HTMLElement>(null);
  const [total] = useState(() => Math.max(1, until - Date.now()));
  const [seconds, setSeconds] = useState(() => Math.ceil(total / 1000));
  useEffect(() => {
    const timer = window.setInterval(() => {
      const left = Math.max(0, until - Date.now());
      bar.current?.style.setProperty("width", `${100 - (left / total) * 100}%`);
      setSeconds(Math.ceil(left / 1000));
    }, 100);
    return () => window.clearInterval(timer);
  }, [until, total]);
  return <div className="next"><i ref={bar} /><span>{label} {seconds}초</span></div>;
}
