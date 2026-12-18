//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { useAccount } from "../account";
import { ApiError, createRoom, getOfficialSets, getSets, type SetCard } from "../api/client";
import { CodeForm } from "../components/CodeForm";
import { Avatar, Logo, Mosaic } from "../components/parts";
import { shownNickname } from "../components/ProfileForm";
import { setColor } from "../components/SetBrowser";
import { loadLastBotSet, pickBotSet, saveLastBotSet } from "../game/botSet";
import { DEFAULT_SETTINGS } from "../game/messages";
import { sound } from "../game/sound";
import { loadProfile, saveProfile, saveSeat } from "../game/storage";

const QUICK_BOTS = [1, 2];
/** 무슨 세트를 하는지 읽을 시간 */
const ANNOUNCE_MS = 1600;

export function HomePage() {
  const [sets, setSets] = useState<SetCard[]>([]);
  const [official, setOfficial] = useState<SetCard[]>([]);
  const [announced, setAnnounced] = useState<SetCard | null>(null);
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  const { me } = useAccount();
  const navigate = useNavigate();

  useEffect(() => {
    const failed = (error: ApiError) => setMessage(error.message);
    getSets("popular").then(setSets, failed);
    getOfficialSets().then(setOfficial, failed);
  }, []);

  const playWithBots = async () => {
    sound.unlock();
    const set = pickBotSet(official, loadLastBotSet());
    if (!set) return;
    saveLastBotSet(set.code);
    setBusy(true);
    setAnnounced(set);
    try {
      const profile = loadProfile();
      saveProfile(profile);
      const nickname = shownNickname(profile);
      const [room] = await Promise.all([
        createRoom({ nickname, characterCode: profile.characterCode, setCode: set.code, settings: DEFAULT_SETTINGS, botIds: QUICK_BOTS }),
        new Promise((done) => setTimeout(done, ANNOUNCE_MS)),
      ]);
      saveSeat(room.code, { token: room.token, nickname });
      navigate(`/r/${room.code}`, { state: { startNow: true } });
    } catch (error) {
      setMessage((error as ApiError).message);
      setAnnounced(null);
      setBusy(false);
    }
  };

  return (
    <main className="scr roomy">
      <div className="brandrow sp">
        <Logo />
        {me && <Link to="/me" className="mine" aria-label="내 정보"><Avatar code={me.characterCode} size="s" />{me.nickname}</Link>}
        {me === null && <Link to="/login" className="pill">로그인</Link>}
      </div>
      <div className="hometop">
      <h1 className="hero">1초 듣고<br />맞혀 봐</h1>
      <div>
      <CodeForm label="친구가 준 방 코드" />
      <div className="two">
        <button type="button" className="door yellow" disabled={busy || official.length === 0} onClick={playWithBots}>
          <span className="stack"><Avatar code="boombox" size="s" /><Avatar code="mallang" size="s" /></span>
          <b>봇이랑 한 판</b>
          <span className="d">친구 없어도 바로 시작</span>
        </button>
        <Link to="/sets?solo" className="door">
          <span className="stack"><Avatar code="headphones" size="s" /></span>
          <b>혼자 연습</b>
          <span className="d">내 속도로 한 곡씩</span>
        </Link>
      </div>
      </div>
      </div>
      {message && <p className="msgline err" role="alert">{message}</p>}
      <div className="sec"><b>지금 많이 하는 세트</b><Link to="/sets" className="link">모두 보기</Link></div>
      <div className="sgrid homesets">
        {sets.slice(0, 10).map((set, index) => (
          <Link key={set.code} to="/rooms/new" state={{ set }} className={`sc ${setColor(index)}`}>
            <Mosaic covers={set.covers} big />
            <b>{set.title}</b>
          </Link>
        ))}
      </div>
      {announced && (
        <div className="veil">
          <div className="dlg announce" role="status" aria-live="polite">
            <Mosaic covers={announced.covers} big />
            <small>이번 세트</small>
            <h2>{announced.title}</h2>
            <p>봇 둘이랑 {Math.min(DEFAULT_SETTINGS.songCount, announced.songCount)}곡, 곧 시작해요</p>
          </div>
        </div>
      )}
    </main>
  );
}
