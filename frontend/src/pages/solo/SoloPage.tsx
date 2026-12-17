//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { getSet, type ApiError, type SetCard, type Solo } from "../../api/client";
import { AnswerCard, ListenOn } from "../../components/AnswerCard";
import { Avatar, formatScore, Mosaic, TopBar } from "../../components/parts";
import { sound } from "../../game/sound";
import { Progress } from "../room/Progress";
import { SoloResultScreen } from "./SoloResultScreen";
import { SoloRound } from "./SoloRound";
import { useSolo, type SoloControls } from "./useSolo";

/** 16 혼자 연습, 17 혼자 연습 결과 */
export function SoloPage() {
  const { code = "" } = useParams();
  const solo = useSolo(code);
  const [set, setSet] = useState<SetCard | null>(null);
  const [missing, setMissing] = useState<ApiError | null>(null);
  useEffect(() => {
    getSet(code).then((detail) => setSet(detail.card), setMissing);
  }, [code]);
  const { game } = solo;

  if (missing && !game) {
    return (
      <main className="scr">
        <div className="middle"><Avatar code="mallang" size="xl" /><h1 className="ttl">{missing.status === 404 ? "없는 세트예요" : missing.message}</h1><Link to="/sets?solo" className="btn ghost wide">다른 세트 보기</Link></div>
      </main>
    );
  }
  if (game === undefined || !set) return <main className="scr" />;
  if (game === null) return <Intro set={set} solo={solo} />;
  if (game.phase === "REVEAL") return <SoloReveal game={game} solo={solo} />;
  if (game.phase === "FINISHED") return <SoloResultScreen game={game} set={set} onAgain={solo.start} busy={solo.busy} error={solo.error} />;
  return <SoloRound key={game.round} game={game} solo={solo} />;
}

/** 링크를 바로 열었을 때. 한 번 눌러야 브라우저가 소리를 내게 해 준다. */
function Intro({ set, solo }: { set: SetCard; solo: SoloControls }) {
  const navigate = useNavigate();
  return (
    <main className="scr">
      <TopBar title="혼자 연습" onBack={() => navigate(`/sets/${set.code}`)} />
      <div className="setbig"><Mosaic covers={set.covers} /><div><h1>{set.title}</h1><div className="by mut">{Math.min(10, set.songCount)}곡</div></div></div>
      <p className="lead">1초 듣고 모르겠으면 2초, 4초로 넘겨요. 천천히 생각해도 끊기지 않아요. 10초 안에 맞히면 점수를 더 받아요.</p>
      {solo.error && <p className="msgline err" role="alert">{solo.error.message}</p>}
      <div className="push"><button type="button" className="btn blue wide" disabled={solo.busy} onClick={() => { sound.unlock(); solo.start(); }}>시작하기</button></div>
    </main>
  );
}

function SoloReveal({ game, solo }: { game: Solo; solo: SoloControls }) {
  const answer = game.reveal;
  if (!answer) return null;
  return (
    <main className="scr">
      <Progress round={game.round} total={game.total} done score={game.score} />
      <AnswerCard song={answer} />
      <p className={`got ${answer.stage === null ? "x" : ""}`}>{answer.stage === null ? "못 맞혔어요" : <>{answer.stage}초에 정답 <b>+{formatScore(answer.score)}</b></>}</p>
      {solo.error && <p className="msgline err" role="alert">{solo.error.message}</p>}
      <ListenOn storeUrl={answer.storeUrl} onPlay={() => { sound.unlock(); void sound.playOn(game.previewUrl, game.startMs); }} />
      <button type="button" className="btn blue wide" autoFocus disabled={solo.busy} onClick={() => solo.act({ name: "next" })}>{game.round === game.total ? "결과 보기" : "다음 곡"}</button>
    </main>
  );
}
