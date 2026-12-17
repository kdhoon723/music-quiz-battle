//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { getBots, type BotCard } from "../api/client";
import type { RoomSettings } from "../game/messages";
import { Avatar, Choice, Sheet } from "./parts";

const MAX_BOTS = 3;

interface Props {
  botIds: number[];
  level: RoomSettings["botLevel"];
  full?: boolean;
  onToggle: (botId: number, add: boolean) => void;
  onLevel: (level: RoomSettings["botLevel"]) => void;
  onClose: () => void;
}

export function BotSheet({ botIds, level, full = false, onToggle, onLevel, onClose }: Props) {
  const [bots, setBots] = useState<BotCard[]>([]);
  const [failed, setFailed] = useState(false);
  useEffect(() => {
    getBots().then(setBots, () => setFailed(true));
  }, []);
  return (
    <Sheet title="봇 넣기" sub={`${MAX_BOTS}명까지 넣을 수 있어요. 지금 ${botIds.length}명.`} onClose={onClose}>
      {failed && <p className="msgline err">봇을 불러오지 못했어요. 닫고 다시 열어 주세요</p>}
      {bots.map((bot) => {
        const inside = botIds.includes(bot.id);
        return (
          <div key={bot.id} className={`bot ${inside ? "in" : ""}`}>
            <Avatar code={bot.characterCode} />
            <div>
              <b>{bot.name}</b>
              <p>{bot.persona}</p>
            </div>
            <button type="button" className="plus" aria-label={`${bot.name} ${inside ? "빼기" : "넣기"}`} disabled={!inside && (full || botIds.length >= MAX_BOTS)} onClick={() => onToggle(bot.id, !inside)}>
              {inside ? "빼기" : "넣기"}
            </button>
          </div>
        );
      })}
      <Choice label="봇 실력" value={level} onChange={onLevel} options={[{ value: "EASY", text: "쉬움" }, { value: "NORMAL", text: "보통" }, { value: "HARD", text: "어려움" }]} />
      <button type="button" className="btn yellow wide" onClick={onClose}>다 골랐어</button>
    </Sheet>
  );
}
