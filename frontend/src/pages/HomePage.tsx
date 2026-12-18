//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { useAccount } from "../account";
import { ApiError, createRoom, getSets, type SetCard } from "../api/client";
import { CodeForm } from "../components/CodeForm";
import { Avatar, Logo, Mosaic } from "../components/parts";
import { shownNickname } from "../components/ProfileForm";
import { setColor } from "../components/SetBrowser";
import { DEFAULT_SETTINGS } from "../game/messages";
import { sound } from "../game/sound";
import { loadProfile, saveProfile, saveSeat } from "../game/storage";

const QUICK_BOTS = [1, 2];

export function HomePage() {
  const [sets, setSets] = useState<SetCard[]>([]);
  const [message, setMessage] = useState("");
  const [busy, setBusy] = useState(false);
  const { me } = useAccount();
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
        <button type="button" className="door yellow" disabled={busy || sets.length === 0} onClick={playWithBots}>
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
      <Link to="/rooms/new" className="btn blue mkroom">방 만들기</Link>
    </main>
  );
}
