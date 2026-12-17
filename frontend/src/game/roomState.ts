//20241476-김도훈-(2026-12-17)
import type { Finished, Play, Player, Prepare, Reveal, RoomState, ServerMessage } from "./messages";

export interface FeedItem {
  id: number;
  kind: "chat" | "reaction" | "wrong" | "correct";
  playerId: number;
  text: string | null;
  near?: boolean;
  score?: number;
}

/** 화면을 그리는 데 필요한 모든 것. 서버 메시지를 차례로 reduceRoom 에 넣으면 만들어진다. */
export interface RoomView {
  screen: "lobby" | "round" | "reveal" | "result";
  myId: number | null;
  room: RoomState | null;
  prepare: Prepare | null;
  play: Play | null;
  reveal: Reveal | null;
  finished: Finished | null;
  shareCode: string | null;
  solved: boolean;
  triesLeft: number;
  triedChoices: string[];
  feed: FeedItem[];
  nextFeedId: number;
  /** 사람마다 마지막으로 한 말. 대기실 말풍선과 정답 공개의 한마디에 쓴다. */
  lastWords: Record<number, string>;
  lastSpeaker: number | null;
}

export const EMPTY_VIEW: RoomView = {
  screen: "lobby",
  myId: null,
  room: null,
  prepare: null,
  play: null,
  reveal: null,
  finished: null,
  shareCode: null,
  solved: false,
  triesLeft: 0,
  triedChoices: [],
  feed: [],
  nextFeedId: 1,
  lastWords: {},
  lastSpeaker: null,
};

const MAX_FEED = 40;

/** 결과를 보는 중에 친구가 먼저 "한 판 더"를 눌러도, 내가 누를 때까지 결과를 보여 준다. */
export type RoomAction = ServerMessage | { type: "CLOSE_RESULT" };

export function reduceRoom(view: RoomView, action: RoomAction): RoomView {
  switch (action.type) {
    case "JOINED":
      return { ...view, myId: action.playerId, solved: action.solved, triesLeft: action.triesLeft };
    case "STATE": {
      const toLobby = action.phase === "LOBBY" && view.screen !== "result";
      return { ...view, room: action, screen: toLobby ? "lobby" : view.screen };
    }
    case "PREPARE": {
      // 다시 연결하면 같은 곡의 PREPARE 가 한 번 더 온다. 그때는 이미 맞힌 상태를 지우지 않는다
      const again = view.prepare?.round === action.round && view.screen !== "result";
      return {
        ...view,
        screen: "round",
        prepare: action,
        play: null,
        reveal: null,
        finished: null,
        shareCode: null,
        solved: again || view.prepare === null ? view.solved : false,
        triesLeft: again || view.prepare === null ? view.triesLeft : 0,
        triedChoices: again ? view.triedChoices : [],
        feed: again ? view.feed : [],
        lastSpeaker: null,
      };
    }
    case "PLAY": {
      const rejoined = view.play === null && view.triesLeft > 0;
      return { ...view, play: action, triesLeft: rejoined ? view.triesLeft : action.tries };
    }
    case "WRONG": {
      const mine = action.playerId === view.myId;
      const next = mine
        ? {
            ...view,
            triesLeft: action.triesLeft ?? view.triesLeft,
            triedChoices: action.text === null ? view.triedChoices : [...view.triedChoices, action.text],
          }
        : view;
      return addFeed(next, { kind: "wrong", playerId: action.playerId, text: action.text, near: action.near });
    }
    case "CORRECT": {
      const next = { ...view, solved: view.solved || action.playerId === view.myId, room: withScore(view.room, action.playerId, action.total) };
      return addFeed(next, { kind: "correct", playerId: action.playerId, text: null, score: action.score });
    }
    case "CHAT":
      return addFeed(
        { ...view, lastWords: { ...view.lastWords, [action.playerId]: action.text }, lastSpeaker: action.playerId },
        { kind: "chat", playerId: action.playerId, text: action.text },
      );
    case "REACTION":
      return addFeed(view, { kind: "reaction", playerId: action.playerId, text: action.text });
    case "REVEAL":
      return { ...view, screen: "reveal", reveal: action, lastSpeaker: null };
    case "FINISHED":
      return { ...view, screen: "result", finished: action, prepare: null, play: null, solved: false, triesLeft: 0 };
    case "SAVED":
      return { ...view, shareCode: action.shareCode };
    case "CLOSE_RESULT":
      return { ...view, screen: "lobby", finished: null, reveal: null, feed: [], lastWords: {} };
    case "ERROR":
    case "CLOSED":
    case "TIME":
      return view;
  }
}

function addFeed(view: RoomView, item: Omit<FeedItem, "id">): RoomView {
  return { ...view, feed: [...view.feed, { ...item, id: view.nextFeedId }].slice(-MAX_FEED), nextFeedId: view.nextFeedId + 1 };
}

function withScore(room: RoomState | null, playerId: number, score: number): RoomState | null {
  return room && { ...room, players: room.players.map((player) => (player.id === playerId ? { ...player, score, solved: true } : player)) };
}

export const findPlayer = (view: RoomView, id: number | null): Player | undefined => view.room?.players.find((player) => player.id === id);
