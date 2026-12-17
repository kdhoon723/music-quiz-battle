//20241476-김도훈-(2026-12-17)
import { APP_ROOT } from "../api/client";
import type { ClientMessage, ServerMessage } from "./messages";

export type JoinRequest = Omit<Extract<ClientMessage, { type: "JOIN" }>, "type">;

interface Handlers {
  onMessage: (message: ServerMessage) => void;
  onReconnecting: () => void;
  /** 들어가지 못했다. 없는 방이거나 가득 찼거나 열쇠가 맞지 않는다. */
  onRefused: (message: string) => void;
}

const TIME_EVERY_MS = 20_000;
const SILENT_LIMIT_MS = 45_000;

/** 방 연결 하나. 끊기면 받아 둔 열쇠로 같은 자리에 다시 들어가고, 서버와 시계 차이를 잰다. */
export class RoomSocket {
  private socket: WebSocket | null = null;
  private joined = false;
  private ended = false;
  private attempt = 0;
  private retryTimer = 0;
  private timeTimer = 0;
  private lastHeardAt = 0;
  private offset = 0;
  private bestRoundTrip = Infinity;

  constructor(private readonly code: string, private join: JoinRequest, private readonly handlers: Handlers) {
    window.addEventListener("online", this.retryNow);
    document.addEventListener("visibilitychange", this.onVisible);
    this.open();
  }

  /** 서버 시각을 이 기기 시각으로 바꾼다. */
  toLocal(serverTime: number): number {
    return serverTime - this.offset;
  }

  send(message: ClientMessage): void {
    if (this.socket?.readyState === WebSocket.OPEN) {
      this.socket.send(JSON.stringify(message));
    }
  }

  end(): void {
    this.ended = true;
    window.removeEventListener("online", this.retryNow);
    document.removeEventListener("visibilitychange", this.onVisible);
    window.clearTimeout(this.retryTimer);
    window.clearInterval(this.timeTimer);
    this.socket?.close();
  }

  retryNow = (): void => {
    if (!this.ended && (this.socket === null || this.socket.readyState === WebSocket.CLOSED)) {
      this.open();
    }
  };

  private onVisible = (): void => {
    if (document.visibilityState === "visible") {
      this.retryNow();
      this.measure();
    }
  };

  private open(): void {
    window.clearTimeout(this.retryTimer);
    const scheme = location.protocol === "https:" ? "wss" : "ws";
    const socket = new WebSocket(`${scheme}://${location.host}${APP_ROOT}/ws/room/${this.code}`);
    this.socket = socket;
    socket.onopen = () => {
      this.lastHeardAt = Date.now();
      this.measure();
      this.send({ type: "JOIN", ...this.join });
      this.timeTimer = window.setInterval(this.keepAlive, TIME_EVERY_MS);
    };
    socket.onmessage = (event: MessageEvent<string>) => this.receive(JSON.parse(event.data) as ServerMessage);
    socket.onclose = () => this.closed(socket);
  }

  private receive(message: ServerMessage): void {
    this.lastHeardAt = Date.now();
    if (message.type === "TIME") {
      this.adjustClock(message.clientTime, message.serverTime);
      return;
    }
    if (message.type === "JOINED") {
      this.joined = true;
      this.attempt = 0;
      this.join = { token: message.token };
    }
    if (message.type === "ERROR" && !this.joined) {
      this.end();
      this.handlers.onRefused(message.message);
      return;
    }
    if (message.type === "CLOSED") {
      this.end();
    }
    this.handlers.onMessage(message);
  }

  private closed(socket: WebSocket): void {
    if (this.ended || socket !== this.socket) {
      return;
    }
    window.clearInterval(this.timeTimer);
    this.joined = false;
    this.bestRoundTrip = Infinity;
    this.handlers.onReconnecting();
    this.retryTimer = window.setTimeout(this.retryNow, Math.min(5_000, 400 * 2 ** this.attempt++));
  }

  private keepAlive = (): void => {
    if (Date.now() - this.lastHeardAt > SILENT_LIMIT_MS) {
      // 와이파이가 바뀌면 끊긴 줄 모르고 열려 있는 척할 때가 있다
      this.socket?.close();
      return;
    }
    this.send({ type: "TIME", clientTime: Date.now() });
  };

  /** 다섯 번 재서 가장 빨리 다녀온 값을 쓴다. 느린 왕복은 오차가 크다. */
  private measure(): void {
    for (let i = 0; i < 5; i++) {
      window.setTimeout(() => this.send({ type: "TIME", clientTime: Date.now() }), i * 120);
    }
  }

  private adjustClock(sentAt: number, serverTime: number): void {
    const now = Date.now();
    const roundTrip = now - sentAt;
    if (roundTrip <= this.bestRoundTrip) {
      this.bestRoundTrip = roundTrip;
      this.offset = serverTime - (sentAt + now) / 2;
    }
  }
}
