//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { ApiError, createRoom, getSets, type SetCard } from "../api/client";
import { CodeForm } from "../components/CodeForm";
import { Avatar, Logo, Mosaic } from "../components/parts";
import { shownNickname } from "../components/ProfileForm";
import { SET_COLORS } from "../components/SetSheet";
import { DEFAULT_SETTINGS } from "../game/messages";
import { sound } from "../game/sound";
import { loadProfile, saveProfile, saveSeat } from "../game/storage";

const QUICK_BOTS = [1, 2];

export function HomePage() {
  const [sets, setSets] = useState<SetCard[]>([]);
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  const navigate = useNavigate();

  useEffect(() => {
    getSets("popular").then(setSets, (error: ApiError) => setMessage(error.message));
  }, []);

  const playWithBots = async () => {
    sound.unlock();
    const set = sets[Math.floor(Math.random() * Math.min(sets.length, 4))];
    if (!set) return;
    setBusy(true);
    try {
      const profile = loadProfile();
      saveProfile(profile);
      const nickname = shownNickname(profile);
      const room = await createRoom({ nickname, characterCode: profile.characterCode, setCode: set.code, settings: DEFAULT_SETTINGS, botIds: QUICK_BOTS });
      saveSeat(room.code, { token: room.token, nickname });
      navigate(`/r/${room.code}`, { state: { startNow: true } });
    } catch (error) {
      setMessage((error as ApiError).message);
      setBusy(false);
    }
  };

  return (
    <main className="scr">
      <div className="brandrow"><Logo /></div>
      <h1 className="hero">1초 듣고<br />맞혀 봐</h1>
      <CodeForm label="친구가 준 방 코드" />
      <button type="button" className="door yellow quick" disabled={busy || sets.length === 0} onClick={playWithBots}>
        <span className="stack"><Avatar code="boombox" size="s" /><Avatar code="mallang" size="s" /></span>
        <b>봇이랑 한 판</b>
        <span className="d">친구 없어도 바로 시작</span>
      </button>
      {message && <p className="msgline err" role="alert">{message}</p>}
      <div className="sec"><b>지금 많이 하는 세트</b></div>
      <div className="hrow">
        {sets.map((set, index) => (
          <Link key={set.code} to="/rooms/new" state={{ set }} className={`sc ${SET_COLORS[index % SET_COLORS.length]}`}>
            <Mosaic covers={set.covers} big />
            <b>{set.title}</b>
          </Link>
        ))}
      </div>
      <Link to="/rooms/new" className="btn blue push">방 만들기</Link>
    </main>
  );
}
