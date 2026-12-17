//20241476-김도훈-(2026-12-17)
import type { RoomSettings } from "../game/messages";
import { Choice } from "./parts";

/** 방 만들기와 대기실의 방 설정이 같이 쓴다. */
export function SettingsForm({ settings, setSize, onChange }: { settings: RoomSettings; setSize: number; onChange: (settings: RoomSettings) => void }) {
  const counts = [5, 10, 20, 30].filter((count, index, all) => count <= setSize || (all[index - 1] ?? 0) < setSize);
  return (
    <>
      <Choice
        label="몇 곡 할까"
        value={settings.songCount}
        onChange={(songCount) => onChange({ ...settings, songCount })}
        options={counts.map((count) => ({ value: count, text: `${Math.min(count, setSize)}곡`, note: `약 ${Math.round((Math.min(count, setSize) * 36) / 60)}분` }))}
      />
      <Choice label="들려주는 길이" value={settings.stageMode} onChange={(stageMode) => onChange({ ...settings, stageMode })} options={[{ value: "FULL", text: "1초 → 2초 → 4초", note: "못 맞히면 더 길게" }, { value: "ONE", text: "1초만", note: "고수용" }]} />
      <Choice label="답하는 방법" value={settings.answerMode} onChange={(answerMode) => onChange({ ...settings, answerMode })} options={[{ value: "TEXT", text: "직접 쓰기", note: "제목만 맞으면 정답" }, { value: "CHOICE", text: "4개 중 고르기", note: "쉬운 모드" }]} />
      <div className="tg">
        <div>
          <b>틀린 답 같이 보기</b>
          <span>끄면 누가 뭘 썼는지 안 보여요</span>
        </div>
        <button type="button" className={`sw ${settings.showWrong ? "" : "no"}`} role="switch" aria-checked={settings.showWrong} aria-label="틀린 답 같이 보기" onClick={() => onChange({ ...settings, showWrong: !settings.showWrong })} />
      </div>
    </>
  );
}
