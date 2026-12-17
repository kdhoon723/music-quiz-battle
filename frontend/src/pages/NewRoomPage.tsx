//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import { ApiError, createRoom, getBots, getSets, type BotCard, type SetCard } from "../api/client";
import { BotSheet } from "../components/BotSheet";
import { Avatar, Icon, Mosaic } from "../components/parts";
import { ProfileForm, shownNickname } from "../components/ProfileForm";
import { SetSheet } from "../components/SetSheet";
import { SettingsForm } from "../components/SettingsForm";
import { DEFAULT_SETTINGS } from "../game/messages";
import { sound } from "../game/sound";
import { loadProfile, saveProfile, saveSeat } from "../game/storage";

const LEVELS = { EASY: "쉬움", NORMAL: "보통", HARD: "어려움" } as const;

export function NewRoomPage() {
  const chosen = (useLocation().state as { set?: SetCard } | null)?.set;
  const navigate = useNavigate();
  const [set, setSet] = useState<SetCard | null>(chosen ?? null);
  const [settings, setSettings] = useState(DEFAULT_SETTINGS);
  const [botIds, setBotIds] = useState<number[]>([]);
  const [bots, setBots] = useState<BotCard[]>([]);
  const [profile, setProfile] = useState(loadProfile);
  const [sheet, setSheet] = useState<"set" | "bot" | null>(null);
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    const failed = (error: ApiError) => setMessage(error.message);
    getBots().then(setBots, failed);
    if (!chosen) getSets("popular").then((sets) => setSet(sets[0] ?? null), failed);
  }, [chosen]);

  const open = async () => {
    if (!set) return;
    sound.unlock();
    setBusy(true);
    try {
      saveProfile(profile);
      const nickname = shownNickname(profile);
      const room = await createRoom({ nickname, characterCode: profile.characterCode, setCode: set.code, settings, botIds });
      saveSeat(room.code, { token: room.token, nickname });
      navigate(`/r/${room.code}`, { replace: true });
    } catch (error) {
      setMessage((error as ApiError).message);
      setBusy(false);
    }
  };

  return (
    <main className="scr">
      <div className="topbar">
        <button type="button" className="back" aria-label="뒤로" onClick={() => navigate("/")}><Icon name="back" /></button>
        <b>방 만들기</b>
      </div>
      {set && (
        <div className="setcard">
          <Mosaic covers={set.covers} />
          <div>
            <b className="st">{set.title}</b>
            <span className="sm">{set.songCount}곡 들어 있음</span>
            <button type="button" className="chg" onClick={() => setSheet("set")}>세트 바꾸기</button>
          </div>
        </div>
      )}
      <SettingsForm settings={settings} setSize={set?.songCount ?? 30} onChange={setSettings} />
      <button type="button" className="addbot" onClick={() => setSheet("bot")}>
        <span className="stack">{bots.filter((bot) => botIds.length === 0 || botIds.includes(bot.id)).slice(0, 3).map((bot) => <Avatar key={bot.id} code={bot.characterCode} size="t" />)}</span>
        {botIds.length > 0 ? `봇 ${botIds.length}명 · ${LEVELS[settings.botLevel]}` : "봇 없이"}
        <span className="link">바꾸기</span>
      </button>
      <ProfileForm profile={profile} onChange={setProfile} />
      {message && <p className="msgline err" role="alert">{message}</p>}
      <button type="button" className="btn blue" disabled={busy || !set} onClick={open}>방 열기</button>
      {sheet === "set" && (
        <SetSheet
          onClose={() => setSheet(null)}
          onPick={(picked) => {
            setSet(picked);
            setSheet(null);
          }}
        />
      )}
      {sheet === "bot" && (
        <BotSheet
          botIds={botIds}
          level={settings.botLevel}
          onClose={() => setSheet(null)}
          onLevel={(botLevel) => setSettings({ ...settings, botLevel })}
          onToggle={(id, add) => setBotIds(add ? [...botIds, id] : botIds.filter((other) => other !== id))}
        />
      )}
    </main>
  );
}
