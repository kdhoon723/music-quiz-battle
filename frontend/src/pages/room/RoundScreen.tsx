//20241476-김도훈-(2026-12-17)
import { useEffect, useRef, useState, type FormEvent } from "react";
import { Avatar, formatScore, Icon } from "../../components/parts";
import { REACTIONS, type Prepare } from "../../game/messages";
import { findPlayer, type FeedItem, type RoomView } from "../../game/roomState";
import type { RoomControls } from "../../game/useRoom";
import { Progress } from "./Progress";
import { useKeyboardOpen } from "./useKeyboardOpen";

const ANSWER_MS = 10_000;

/** 04 라운드, 14 키보드가 올라온 라운드, 15 쉬운 모드 */
export function RoundScreen({ room }: { room: RoomControls }) {
  const { view, send, toLocal } = room;
  const compact = useKeyboardOpen();
  const prepare = view.prepare as Prepare;
  const { play } = view;
  const me = findPlayer(view, view.myId);
  const startAt = play ? toLocal(play.startAt) : null;
  const stages = view.room?.settings.stageMode === "ONE" ? [1] : [1, 2, 4];
  const answering = play !== null && me?.playing === true && !view.solved && view.triesLeft > 0;

  return (
    <main className="scr round">
      <Progress round={prepare.round} total={prepare.total} done={false} score={me?.score ?? 0} />
      <Stage cover={prepare.blurCover} startAt={startAt} durationMs={play?.durationMs ?? 0} compact={compact}>
        <div className="steps" aria-label="들려주는 길이">
          {stages.map((seconds) => <span key={seconds} className={play?.stage === seconds ? "on" : ""}>{seconds}초</span>)}
        </div>
      </Stage>
      <Feed view={view} />
      {prepare.choices.length > 0 && me?.playing ? (
        <>
          <div className="quiz4">
            {prepare.choices.map((choice) => {
              const tried = view.triedChoices.includes(choice);
              return <button key={choice} type="button" className={tried ? "x" : ""} disabled={tried || !answering} onClick={() => send({ type: "ANSWER", text: choice })}>{choice}</button>;
            })}
          </div>
          <p className="fine">{view.solved ? "맞혔어요! 친구들을 기다려요" : "한 단계에 한 번만 고를 수 있어요"}</p>
        </>
      ) : (
        <AnswerBar room={room} answering={answering} />
      )}
    </main>
  );
}

/** 남은 시간 링과 흐린 표지. 매 화면마다 다시 그리는 값은 React 를 거치지 않고 직접 바꾼다. */
function Stage({ cover, startAt, durationMs, compact, children }: { cover: string | null; startAt: number | null; durationMs: number; compact: boolean; children: React.ReactNode }) {
  const ring = useRef<HTMLDivElement>(null);
  const clock = useRef<HTMLSpanElement>(null);
  const [sounding, setSounding] = useState(false);

  useEffect(() => {
    let frame = 0;
    const draw = () => {
      const passed = startAt === null ? 0 : Date.now() - startAt;
      const left = Math.min(ANSWER_MS, Math.max(0, ANSWER_MS - passed));
      ring.current?.style.setProperty("--left", `${(left / ANSWER_MS) * 100}%`);
      if (clock.current) clock.current.textContent = startAt === null || passed < 0 ? "준비" : `0:${String(Math.ceil(left / 1000)).padStart(2, "0")}`;
      setSounding(startAt !== null && passed >= 0 && passed < durationMs);
      frame = requestAnimationFrame(draw);
    };
    draw();
    return () => cancelAnimationFrame(frame);
  }, [startAt, durationMs]);

  return (
    <div className={compact ? "mini-stage" : "stage-box"}>
      <div className="stage">
        <div className="ring" ref={ring}>
          <div className="mystery">
            {cover && <img className="blur" src={cover} alt="" />}
            <span className="qm">?</span>
            <span className={`eq ${sounding ? "" : "still"}`}>{Array.from({ length: 7 }, (_, index) => <i key={index} />)}</span>
          </div>
        </div>
        <span className="clock" ref={clock} role="timer" />
      </div>
      {children}
    </div>
  );
}

function Feed({ view }: { view: RoomView }) {
  const box = useRef<HTMLDivElement>(null);
  useEffect(() => {
    box.current?.scrollTo({ top: box.current.scrollHeight });
  }, [view.feed, box]);
  return (
    <div className="feed" ref={box} aria-live="polite">
      <div className="feed-in">
        {view.feed.map((item) => <FeedRow key={item.id} item={item} view={view} />)}
      </div>
    </div>
  );
}

function FeedRow({ item, view }: { item: FeedItem; view: RoomView }) {
  const player = findPlayer(view, item.playerId);
  if (!player) return null;
  const name = item.playerId === view.myId ? "나" : player.nickname;
  if (item.kind === "correct") {
    return <div className="sys"><Avatar code={player.characterCode} size="m" /> <b>{name}</b> 정답! <em>+{formatScore(item.score ?? 0)}</em></div>;
  }
  return (
    <div className="msg">
      <Avatar code={player.characterCode} size="m" />
      <div>
        <small>{name}</small>
        {item.kind === "wrong" && item.text === null ? (
          <p className="bub missed">✗ 틀렸어요</p>
        ) : (
          <p className={`bub ${item.kind}`}>{item.text}</p>
        )}
        {item.near && <span className="near">아까워요! 거의 맞았어요</span>}
      </div>
    </div>
  );
}

/** 못 맞힌 동안 쓰면 답이 되고, 맞혔거나 기회를 다 쓰면 채팅이 된다. */
function AnswerBar({ room, answering }: { room: RoomControls; answering: boolean }) {
  const { view, send } = room;
  const [text, setText] = useState("");
  const me = findPlayer(view, view.myId);
  const started = view.play !== null;
  const guessing = answering || (!started && me?.playing === true);
  const submit = (event: FormEvent) => {
    event.preventDefault();
    const value = text.trim();
    if (value === "" || (guessing && !started)) return;
    send({ type: guessing ? "ANSWER" : "CHAT", text: value });
    setText("");
  };
  const hint = !me?.playing ? "다음 곡부터 같이 해요" : view.solved ? "맞혔어요! 기다리며 한마디" : guessing ? "제목만 쳐도 돼요" : "기회를 다 썼어요. 한마디 남기기";
  return (
    <>
      {!guessing && (
        <div className="reacts">
          {REACTIONS.map((reaction) => <button key={reaction} type="button" className="pill" onClick={() => send({ type: "REACTION", text: reaction })}>{reaction}</button>)}
        </div>
      )}
      <form className="ibar" onSubmit={submit}>
        {me && <Avatar code={me.characterCode} size="m" />}
        <input value={text} onChange={(event) => setText(event.target.value)} maxLength={100} placeholder={hint} aria-label={guessing ? "노래 제목" : "채팅"} autoComplete="off" autoCorrect="off" spellCheck={false} enterKeyHint="send" autoFocus />
        {answering && <span className="tries" aria-label={`남은 기회 ${view.triesLeft}번`}>{"●".repeat(view.triesLeft)}</span>}
        <button type="submit" className="go" aria-label="보내기"><Icon name="send" size={20} /></button>
      </form>
    </>
  );
}
