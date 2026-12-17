//20241476-김도훈-(2026-12-17)
import { useEffect, useReducer, useRef, useState, useSyncExternalStore } from "react";
import type { ClientMessage, ServerMessage } from "./messages";
import { RoomSocket, type JoinRequest } from "./RoomSocket";
import { EMPTY_VIEW, findPlayer, reduceRoom } from "./roomState";
import { sound } from "./sound";
import { forgetSeat, loadSeat, saveSeat } from "./storage";

export type Connection = "idle" | "connecting" | "connected" | "reconnecting" | "closed";

/** 방 하나의 연결, 상태, 소리를 묶는다. 화면은 view 를 그리고 send 로 말하기만 한다. */
export function useRoom(code: string) {
  const [view, dispatch] = useReducer(reduceRoom, EMPTY_VIEW);
  const [connection, setConnection] = useState<Connection>(() => (loadSeat(code, "tab") ? "connecting" : "idle"));
  const [notice, setNotice] = useState<{ id: number; text: string; field: string | null } | null>(null);
  const socket = useRef<RoomSocket | null>(null);
  const song = useRef({ url: "", startMs: 0 });
  const token = useRef("");

  const notify = (text: string, field: string | null = null) => setNotice({ id: Date.now(), text, field });

  const receive = (message: ServerMessage) => {
    dispatch(message);
    switch (message.type) {
      case "JOINED":
        token.current = message.token;
        setConnection("connected");
        break;
      case "PREPARE": {
        sound.stop();
        song.current = { url: message.previewUrl, startMs: message.startMs };
        // 노래를 못 받아도 준비됐다고 알려, 나 때문에 모두가 기다리지 않게 한다
        void sound
          .load(message.previewUrl)
          .catch(() => notify("노래를 불러오지 못했어요. 이번 곡은 소리 없이 지나가요"))
          .finally(() => socket.current?.send({ type: "LOADED", round: message.round }));
        break;
      }
      case "PLAY": {
        const { url, startMs } = song.current;
        void sound.playAt(url, startMs, socket.current?.toLocal(message.startAt) ?? Date.now(), message.durationMs).catch(() => undefined);
        break;
      }
      case "ERROR":
        notify(message.message, message.field);
        break;
      case "CLOSED":
        notify(message.message);
        sound.stop();
        setConnection("closed");
        break;
      default:
        break;
    }
  };

  const join = (request: JoinRequest) => {
    socket.current?.end();
    setConnection("connecting");
    socket.current = new RoomSocket(code, request, {
      onMessage: receive,
      onReconnecting: () => {
        sound.stop();
        setConnection("reconnecting");
      },
      onRefused: (message) => {
        forgetSeat(code);
        notify(message);
        setConnection("idle");
      },
    });
  };

  useEffect(() => {
    const seat = loadSeat(code, "tab");
    if (seat) {
      join({ token: seat.token });
    }
    return () => {
      socket.current?.end();
      sound.stop();
    };
    // 방 코드가 바뀌면 RoomPage 가 key 로 새로 만들어진다
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const myName = findPlayer(view, view.myId)?.nickname;
  useEffect(() => {
    if (myName && token.current) {
      saveSeat(code, { token: token.current, nickname: myName });
    }
  }, [code, myName]);

  return {
    view,
    connection,
    notice,
    join,
    send: (message: ClientMessage) => socket.current?.send(message),
    again: () => {
      dispatch({ type: "CLOSE_RESULT" });
      socket.current?.send({ type: "AGAIN" });
    },
    leave: () => {
      socket.current?.send({ type: "LEAVE" });
      forgetSeat(code);
    },
    retry: () => socket.current?.retryNow(),
    toLocal: (serverTime: number) => socket.current?.toLocal(serverTime) ?? serverTime,
    playSong: () => void sound.playOn(song.current.url, song.current.startMs).catch(() => notify("이어 들을 수 없어요")),
  };
}

export type RoomControls = ReturnType<typeof useRoom>;

/** 휴대폰에서 소리가 막혀 있으면 false. */
export const useSoundReady = () => useSyncExternalStore(sound.subscribe, sound.isReady);
