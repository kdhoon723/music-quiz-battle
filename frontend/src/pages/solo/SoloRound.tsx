//20241476-김도훈-(2026-12-17)
import { useState, type FormEvent } from "react";
import type { Solo } from "../../api/client";
import { ListenStage } from "../../components/ListenStage";
import { Avatar, Icon } from "../../components/parts";
import { useAccount } from "../../account";
import { loadProfile } from "../../game/storage";
import { Progress } from "../room/Progress";
import { useKeyboardOpen } from "../room/useKeyboardOpen";
import type { SoloControls } from "./useSolo";

const STAGES = [1, 2, 4];

/** 16 혼자 연습. 시간이 지나도 끊기지 않고, 링이 다 닳으면 빠르기 점수만 없다. */
export function SoloRound({ game, solo }: { game: Solo; solo: SoloControls }) {
  const compact = useKeyboardOpen();
  const { me } = useAccount();
  const [profile] = useState(loadProfile);
  const [text, setText] = useState("");
  const { stage } = game;
  const next = STAGES.find((seconds) => seconds > (stage ?? 0));
  const out = stage !== null && game.triesLeft === 0;
  const submit = (event: FormEvent) => {
    event.preventDefault();
    const value = text.trim();
    if (value === "" || stage === null || out || solo.busy) return;
    solo.act({ name: "answer", text: value });
    setText("");
  };
  const last = game.wrong.at(-1);
  return (
    <main className="scr round solo">
      <Progress round={game.round} total={game.total} done={false} score={game.score} />
      <ListenStage cover={game.blurCover} startAt={solo.startAt} soundAt={solo.soundAt} durationMs={(stage ?? 0) * 1000} compact={compact} label={stage === null ? "준비" : `${stage}초`}>
        <div className="steps" aria-label="들려주는 길이">
          {STAGES.map((seconds) => <span key={seconds} className={stage === seconds ? "on" : ""}>{seconds}초</span>)}
        </div>
      </ListenStage>
      <div className="row2 hear">
        {stage === null ? (
          <button type="button" className="btn yellow small" disabled={solo.busy} onClick={() => solo.act({ name: "listen", seconds: 1 })}>{solo.busy ? "노래 받는 중…" : "▶ 1초 듣기"}</button>
        ) : (
          <>
            <button type="button" className="btn yellow small" onClick={solo.replay}>▶ 다시 듣기</button>
            {next && <button type="button" className={`btn small ${out ? "blue" : "ghost"}`} disabled={solo.busy} onClick={() => solo.act({ name: "listen", seconds: next })}>{next}초로 넘기기</button>}
          </>
        )}
      </div>
      <div className="tried">
        <div className="sec"><b>내가 쓴 답</b>{stage !== null && <span>{out ? "다음 단계로 넘겨 보세요" : `이 단계 ${game.triesLeft}번 남음`}</span>}</div>
        <div className="alias" aria-live="polite">{game.wrong.map((wrong, index) => <span key={index}>{wrong.text}</span>)}</div>
        {last?.near && <span className="near">아까워요! 거의 맞았어요</span>}
        {solo.error && <p className="msgline err" role="alert">{solo.error.message}</p>}
      </div>
      <button type="button" className="gave" disabled={solo.busy} onClick={() => solo.act({ name: "reveal" })}>모르겠어, 정답 보기</button>
      <form className="ibar" onSubmit={submit}>
        <Avatar code={(me ?? profile).characterCode} size="m" />
        <input value={text} onChange={(event) => setText(event.target.value)} maxLength={100} placeholder={out ? "이 단계의 기회를 다 썼어요" : "제목만 쳐도 돼요"} aria-label="노래 제목" autoComplete="off" autoCorrect="off" spellCheck={false} enterKeyHint="send" autoFocus />
        <button type="submit" className="go" aria-label="보내기"><Icon name="send" size={20} /></button>
      </form>
    </main>
  );
}
