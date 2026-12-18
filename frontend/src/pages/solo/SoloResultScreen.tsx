//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import type { ApiError, SetCard, Solo, SoloResult, SoloSong } from "../../api/client";
import { formatScore, TopBar } from "../../components/parts";
import { sound } from "../../game/sound";

/** 17 혼자 연습 결과. 못 맞힌 곡은 바로 들어 볼 수 있다. */
export function SoloResultScreen({ game, set, onAgain, busy, error }: { game: Solo; set: SetCard; onAgain: () => void; busy: boolean; error: ApiError | null }) {
  const navigate = useNavigate();
  const [playing, setPlaying] = useState<SoloSong | null>(null);
  useEffect(() => () => sound.stop(), []);
  const result = game.result as SoloResult;
  const listen = (song: SoloSong) => {
    sound.unlock();
    sound.stop();
    if (playing !== song) void sound.playOn(song.previewUrl, song.startMs).catch(() => setPlaying(null));
    setPlaying(playing === song ? null : song);
  };
  const again = () => {
    sound.unlock();
    sound.stop();
    onAgain();
  };
  return (
    <main className="scr roomy">
      <TopBar title="혼자 연습 결과" onBack={() => navigate(`/sets/${set.code}`)} />
      <p className="ctr title">{game.setTitle} · {game.total}곡</p>
      <div className="score">{formatScore(game.score)}</div>
      <p className="ctr badge">
        {!result.saved ? <span className="warn">기록을 저장하지 못했어요</span>
          : !result.member ? <Link className="link" to="/login" state={{ back: `/sets/${set.code}` }}>로그인하고 하면 순위에 올라요</Link>
            : result.rank !== null && <span className="tag">{result.best ? `내 최고 점수! ${result.rank}위` : `내 최고 기록은 ${result.rank}위`}</span>}
      </p>
      <div className="stat3">
        <div><b>{result.correctCount}</b><span>맞힌 곡</span></div>
        <div><b>{result.firstStageCount}</b><span>1초 정답</span></div>
        <div><b>{result.member ? `${result.skillDelta >= 0 ? "+" : ""}${result.skillDelta}` : "-"}</b><span>실력 점수</span></div>
      </div>
      <div className="sec"><b>곡별 결과</b><span>{game.total}곡</span></div>
      {result.songs.map((song) => (
        <div key={song.previewUrl} className="songrow">
          <img src={song.artworkUrl} alt="" />
          <div><b>{song.title}</b><span>{song.stage === null ? <><span className="warn">못 맞힘</span> · {song.artist}</> : `${song.artist} · ${song.stage}초에 정답`}</span></div>
          {song.stage === null ? <button type="button" className="pill" aria-label={`${song.title} ${playing === song ? "멈추기" : "듣기"}`} onClick={() => listen(song)}>{playing === song ? "■" : "듣기"}</button> : <span className="pt">+{formatScore(song.score)}</span>}
        </div>
      ))}
      {error && <p className="msgline err" role="alert">{error.message}</p>}
      <div className="row2 end">
        <button type="button" className="btn ghost" onClick={() => navigate("/rooms/new", { state: { set } })}>이 세트로 방 열기</button>
        <button type="button" className="btn blue" disabled={busy} onClick={again}>다시 하기</button>
      </div>
    </main>
  );
}
