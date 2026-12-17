//20241476-김도훈-(2026-12-17)
import { useState } from "react";
import { CHARACTERS, characterOf, randomCharacter, type CharacterCode } from "../game/characters";
import { Avatar, Icon, Sheet } from "./parts";

interface Props {
  value: CharacterCode;
  /** 다른 사람이 쓰는 캐릭터와 그 사람 이름. */
  taken: Partial<Record<CharacterCode, string>>;
  onPick: (code: CharacterCode) => void;
  onClose: () => void;
}

export function CharacterSheet({ value, taken, onPick, onClose }: Props) {
  const [picked, setPicked] = useState(value);
  const shuffle = () => setPicked(randomCharacter([...(Object.keys(taken) as CharacterCode[]), picked]));
  return (
    <Sheet title="내 캐릭터" sub={<>지금은 <b>{characterOf(picked).name}</b>. 다른 걸로 바꿔도 돼요.</>} onClose={onClose}>
      <div className="grid">
        {CHARACTERS.map(({ code, name }) => (
          <button key={code} type="button" className={`pick ${code === picked ? "on" : ""} ${taken[code] ? "taken" : ""}`} disabled={taken[code] !== undefined} aria-pressed={code === picked} onClick={() => setPicked(code)}>
            <Avatar code={code} size="pk" />
            <span>{name}</span>
            {taken[code] && <em>{taken[code]}</em>}
            {code === picked && <b className="chk">✓</b>}
          </button>
        ))}
      </div>
      <div className="row2">
        <button type="button" className="btn ghost" onClick={shuffle}><Icon name="dice" size={20} /> 다시 랜덤</button>
        <button type="button" className="btn yellow" onClick={() => onPick(picked)}>이걸로 할래</button>
      </div>
    </Sheet>
  );
}
