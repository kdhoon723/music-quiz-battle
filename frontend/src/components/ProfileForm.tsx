//20241476-김도훈-(2026-12-17)
import { useState } from "react";
import { characterOf, type CharacterCode } from "../game/characters";
import type { Profile } from "../game/storage";
import { CharacterSheet } from "./CharacterSheet";
import { Avatar } from "./parts";

/** 닉네임과 캐릭터. 닉네임을 비우면 캐릭터 이름을 쓴다. */
export function ProfileForm({ profile, taken = {}, onChange }: { profile: Profile; taken?: Partial<Record<CharacterCode, string>>; onChange: (profile: Profile) => void }) {
  const [choosing, setChoosing] = useState(false);
  return (
    <div className="me">
      <button type="button" className="bare" onClick={() => setChoosing(true)} aria-label="캐릭터 바꾸기">
        <Avatar code={profile.characterCode} size="xl" />
      </button>
      <div className="mefield">
        <label htmlFor="nickname">닉네임</label>
        <input id="nickname" className="input" maxLength={12} autoComplete="off" placeholder={characterOf(profile.characterCode).name} value={profile.nickname} onChange={(event) => onChange({ ...profile, nickname: event.target.value })} />
        <button type="button" className="swap" onClick={() => setChoosing(true)}>캐릭터 바꾸기 ↻</button>
      </div>
      {choosing && (
        <CharacterSheet
          value={profile.characterCode}
          taken={taken}
          onClose={() => setChoosing(false)}
          onPick={(characterCode) => {
            onChange({ ...profile, characterCode });
            setChoosing(false);
          }}
        />
      )}
    </div>
  );
}

export const shownNickname = (profile: Profile) => profile.nickname.trim() || characterOf(profile.characterCode).name;
