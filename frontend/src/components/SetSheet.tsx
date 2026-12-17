//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { getSets, type SetCard } from "../api/client";
import { Avatar, Mosaic, Sheet } from "./parts";

export const SET_COLORS = ["yellow", "pink", "blue", "green"] as const;

export function SetSheet({ onPick, onClose }: { onPick: (set: SetCard) => void; onClose: () => void }) {
  const [tab, setTab] = useState<"popular" | "recent">("popular");
  const [sets, setSets] = useState<SetCard[] | null>(null);
  const [failed, setFailed] = useState(false);
  useEffect(() => {
    let current = true;
    getSets(tab).then((found) => current && setSets(found), () => current && setFailed(true));
    return () => {
      current = false;
    };
  }, [tab]);
  return (
    <Sheet title="세트 고르기" onClose={onClose}>
      <div className="tabs" role="tablist">
        <button type="button" role="tab" aria-selected={tab === "popular"} className={tab === "popular" ? "on" : ""} onClick={() => setTab("popular")}>인기</button>
        <button type="button" role="tab" aria-selected={tab === "recent"} className={tab === "recent" ? "on" : ""} onClick={() => setTab("recent")}>최신</button>
      </div>
      {failed && <p className="msgline err">세트를 불러오지 못했어요. 닫고 다시 열어 주세요</p>}
      <div className="sgrid scroll">
        {sets?.map((set, index) => (
          <button key={set.code} type="button" className={`sc ${SET_COLORS[index % SET_COLORS.length]}`} onClick={() => onPick(set)}>
            <Mosaic covers={set.covers} big />
            <b>{set.title}</b>
            <span className="by"><Avatar code={set.ownerCharacter} size="t" round />{set.ownerNickname} · {set.songCount}곡</span>
          </button>
        ))}
      </div>
    </Sheet>
  );
}
