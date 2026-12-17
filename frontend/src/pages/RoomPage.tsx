//20241476-김도훈-(2026-12-17)
import { useEffect, useRef, useState } from "react";
import { Link, useLocation, useNavigate, useParams } from "react-router-dom";
import { Avatar, Dialog } from "../components/parts";
import { sound } from "../game/sound";
import { useRoom, useSoundReady } from "../game/useRoom";
import { EntryScreen } from "./room/EntryScreen";
import { LobbyScreen } from "./room/LobbyScreen";
import { ResultScreen } from "./room/ResultScreen";
import { RevealScreen } from "./room/RevealScreen";
import { RoundScreen } from "./room/RoundScreen";

export function RoomPage() {
  const code = (useParams().code ?? "").toUpperCase();
  return <Room key={code} code={code} />;
}

/** 방 안에서는 주소가 바뀌지 않는다. 방 상태에 맞는 화면을 골라 보여 준다. */
function Room({ code }: { code: string }) {
  const room = useRoom(code);
  const { view, connection, notice } = room;
  const navigate = useNavigate();
  const startNow = (useLocation().state as { startNow?: boolean } | null)?.startNow === true;
  const started = useRef(false);
  const soundReady = useSoundReady();

  useEffect(() => {
    if (startNow && !started.current && view.room?.phase === "LOBBY" && view.room.hostId === view.myId) {
      started.current = true;
      room.send({ type: "START", force: true });
    }
  });

  const leave = () => {
    room.leave();
    navigate("/");
  };

  if (connection === "idle") {
    return <><EntryScreen code={code} join={room.join} /><Toast notice={notice} /></>;
  }
  if (!view.room) {
    return <main className="scr center"><p className="lead">방에 들어가는 중…</p></main>;
  }
  const screens = {
    lobby: () => <LobbyScreen room={room} onLeave={leave} />,
    round: () => <RoundScreen room={room} />,
    reveal: () => <RevealScreen room={room} />,
    result: () => <ResultScreen room={room} onLeave={leave} />,
  };
  return (
    <>
      {screens[view.screen]()}
      {!soundReady && connection === "connected" && (
        <button type="button" className="soundbar" onClick={() => sound.unlock()}>소리가 꺼져 있어요. 눌러서 켜기</button>
      )}
      {connection === "reconnecting" && (
        <Dialog title="다시 연결하는 중">
          <Avatar code="headphones" size="xl" />
          <p>자리와 점수는 그대로 있어요.<br />연결되면 바로 이어서 할 수 있어요.</p>
          <button type="button" className="btn yellow" onClick={room.retry}>지금 다시 연결</button>
        </Dialog>
      )}
      {connection === "closed" && (
        <Dialog title="방에서 나왔어요">
          <p>{notice?.text}</p>
          <Link to="/" className="btn yellow">첫 화면으로</Link>
        </Dialog>
      )}
      {connection !== "closed" && <Toast notice={notice} />}
    </>
  );
}

function Toast({ notice }: { notice: { id: number; text: string; field: string | null } | null }) {
  const [hidden, setHidden] = useState(0);
  useEffect(() => {
    if (!notice) return;
    const timer = window.setTimeout(() => setHidden(notice.id), 3_000);
    return () => window.clearTimeout(timer);
  }, [notice]);
  // 준비 안 한 사람이 있다는 알림은 대기실이 물어보는 창으로 보여 준다
  return notice && notice.id !== hidden && notice.field !== "ready" ? <p className="toast" role="alert">{notice.text}</p> : null;
}
