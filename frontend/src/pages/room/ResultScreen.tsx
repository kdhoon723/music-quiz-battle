//20241476-김도훈-(2026-12-17)
import { useState } from "react";
import { APP_ROOT } from "../../api/client";
import { Avatar, formatScore, Icon } from "../../components/parts";
import type { Finished, Ranking } from "../../game/messages";
import type { RoomControls } from "../../game/useRoom";

/** 06 최종 결과 */
export function ResultScreen({ room, onLeave }: { room: RoomControls; onLeave: () => void }) {
  const { view, again } = room;
  const [copied, setCopied] = useState(false);
  const { ranking, championId, bestMoment, songs } = view.finished as Finished;
  const mine = ranking.find((row) => row.playerId === view.myId);
  const champion = ranking.find((row) => row.playerId === championId);
  const [first, second, third, ...rest] = ranking;
  const playAgain = view.room?.phase === "LOBBY";

  const share = async () => {
    const text = `음잘알 ${mine ? `${mine.rank}등, ${songs.length}곡 중 ${mine.correctCount}곡 맞혔어!` : "한 판 했어!"} 너도 1초 듣고 맞혀 봐`;
    const url = `${location.origin}${APP_ROOT}/`;
    if (navigator.share) {
      await navigator.share({ title: "음잘알", text, url }).catch(() => undefined);
      return;
    }
    await navigator.clipboard.writeText(`${text}\n${url}`).then(() => setCopied(true), () => undefined);
  };

  return (
    <main className="scr">
      <div className="rthead">
        <h1 className="rt">최종 결과</h1>
        {champion && <span className="king">오늘의 음잘알<b>{champion.nickname}</b></span>}
      </div>
      <div className="podium">
        {second && <Podium row={second} place={2} />}
        {first && <Podium row={first} place={1} />}
        {third && <Podium row={third} place={3} />}
      </div>
      {rest.map((row) => (
        <div key={row.playerId} className={`rank ${row.playerId === view.myId ? "mine" : ""}`}>
          <span className="no">{row.rank}</span><Avatar code={row.characterCode} size="m" /><b>{row.nickname}</b><span className="pt">{formatScore(row.score)}</span>
        </div>
      ))}
      {mine && (
        <div className="mycard">
          <div>
            <small>내 기록</small>
            <b>{mine.correctCount} / {songs.length}곡</b>
            <span>{mine.correctCount > 0 ? `평균 ${(mine.averageMs / 1000).toFixed(1)}초 · 1초 정답 ${mine.firstStageCount}번` : "다음 판엔 꼭 맞혀요"}</span>
          </div>
          <button type="button" className="sharebtn" onClick={share}>{copied ? "복사했어요" : "결과 보내기"}</button>
        </div>
      )}
      {bestMoment && (
        <p className="best">가장 빠른 정답은 <b>{bestMoment.nickname}</b>, {bestMoment.title} {(bestMoment.elapsedMs / 1000).toFixed(1)}초</p>
      )}
      <div className="sec"><b>이번 판 노래</b><span>{songs.length}곡</span></div>
      <div className="played">
        {songs.map((song) => {
          const solved = view.myId !== null && song.solvedBy.includes(view.myId);
          return (
            <a key={song.storeUrl} className={`pc ${solved ? "" : "no"}`} href={song.storeUrl} target="_blank" rel="noreferrer" aria-label={`${song.title}, ${song.artist}, ${solved ? "맞힘" : "못 맞힘"}. Apple Music에서 듣기`} title={`${song.title} - ${song.artist}`}>
              <img src={song.artworkUrl} alt="" /><i>{solved ? "✓" : "✗"}</i>
            </a>
          );
        })}
      </div>
      <div className="row2 end">
        <button type="button" className="btn ghost" onClick={onLeave}>나가기</button>
        <button type="button" className="btn blue" onClick={again}>한 판 더</button>
      </div>
      {playAgain && <p className="fine">친구가 다음 판을 기다리고 있어요</p>}
    </main>
  );
}

function Podium({ row, place }: { row: Ranking; place: 1 | 2 | 3 }) {
  return (
    <div className={`pd p${place}`}>
      {place === 1 && <span className="crown"><Icon name="crown" size={34} fill="#ffd43b" /></span>}
      <Avatar code={row.characterCode} size="lg" />
      <b>{row.nickname}</b>
      <span className="blk">{row.rank}<small>{formatScore(row.score)}</small></span>
    </div>
  );
}
