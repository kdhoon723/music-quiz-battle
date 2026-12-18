//20241476-김도훈-(2026-12-17)
import { useEffect, useState, type FormEvent } from "react";
import { Link, useNavigate } from "react-router-dom";
import { MembersOnly, useAccount } from "../account";
import { APP_ROOT, changePassword, changeProfile, getMyGames, getMyPage, getSets, logout, SET_PAGE, type ApiError, type MyStats, type PastGame, type SetCard, type User } from "../api/client";
import { Avatar, Field, formatScore, Mosaic, Sheet, TopBar } from "../components/parts";
import { ProfileForm, shownNickname } from "../components/ProfileForm";
import { SetGrid } from "../components/SetBrowser";
import { describeDay, describeOthers, skillHistory } from "../me/format";

type Tab = "games" | "mine" | "liked";
const TABS: [Tab, string][] = [["games", "지난 판"], ["mine", "내 세트"], ["liked", "좋아요"]];
const STAGE_COLORS: Record<string, string> = { 1: "#8fe3bd", 2: "var(--yel)", 4: "var(--pink)" };

export const MePage = () => <MembersOnly><Me /></MembersOnly>;

/** 21 내 정보 */
function Me() {
  const navigate = useNavigate();
  const { enter } = useAccount();
  const [page, setPage] = useState<{ user: User; stats: MyStats } | null>(null);
  const [error, setError] = useState("");
  const [tab, setTab] = useState<Tab>("games");
  const [opened, setOpened] = useState<"settings" | "profile" | null>(null);
  useEffect(() => {
    getMyPage().then(setPage, (failure: ApiError) => setError(failure.message));
  }, []);
  if (!page) return <main className="scr roomy"><TopBar title="내 정보" onBack={() => navigate("/")} />{error && <p className="msgline err" role="alert">{error}</p>}</main>;
  const { user, stats } = page;
  const solved = Object.values(stats.stages).reduce((sum, count) => sum + count, 0);
  return (
    <main className="scr roomy">
      <TopBar title="내 정보" onBack={() => navigate("/")}>
        <button type="button" className="sm act" onClick={() => setOpened("settings")}>설정</button>
      </TopBar>
      <div className="prof">
        <Avatar code={user.characterCode} size="xl" />
        <div>
          <h1>{user.nickname}</h1>
          <span className="sm">@{user.loginId}</span>
          <button type="button" className="link" onClick={() => setOpened("profile")}>닉네임·캐릭터 바꾸기</button>
        </div>
      </div>
      <Skill score={user.skillScore} deltas={stats.skillDeltas} />
      <div className="stat3">
        <div><b>{stats.games}판</b><span>1등 {stats.wins}번</span></div>
        <div><b>{stats.songs > 0 ? `${Math.round((stats.correct / stats.songs) * 100)}%` : "-"}</b><span>맞힌 비율</span></div>
        <div><b>{stats.fastestMs === null ? "-" : `${(stats.fastestMs / 1000).toFixed(1)}초`}</b><span>가장 빠른 정답</span></div>
      </div>
      {solved > 0 && (
        <>
          <div className="sec"><b>몇 초에 맞혔나</b><span>맞힌 {formatScore(solved)}곡</span></div>
          <div className="bars">
            {Object.entries(stats.stages).map(([seconds, count]) => <i key={seconds} style={{ flex: count, background: STAGE_COLORS[seconds] }}>{count / solved >= 0.15 && `${seconds}초 ${Math.round((count / solved) * 100)}%`}</i>)}
          </div>
        </>
      )}
      <div className="tabs spaced" role="tablist">
        {TABS.map(([value, text]) => <button key={value} type="button" role="tab" aria-selected={tab === value} className={tab === value ? "on" : ""} onClick={() => setTab(value)}>{text}</button>)}
      </div>
      {tab === "games" ? <Games /> : <MySets key={tab} tab={tab} />}
      {opened === "profile" && <ProfileSheet user={user} onClose={() => setOpened(null)} onSaved={(changed) => { enter(changed); setPage({ ...page, user: { ...user, ...changed } }); setOpened(null); }} />}
      {opened === "settings" && <SettingsSheet onClose={() => setOpened(null)} />}
    </main>
  );
}

function Skill({ score, deltas }: { score: number; deltas: number[] }) {
  const history = skillHistory(score, deltas);
  const low = Math.min(...history);
  const range = Math.max(1, Math.max(...history) - low);
  const points = history.map((value, index) => `${2 + (index / Math.max(1, history.length - 1)) * 146},${42 - ((value - low) / range) * 36}`).join(" ");
  const change = deltas.reduce((sum, delta) => sum + delta, 0);
  return (
    <div className="skill">
      <div><small>실력 점수</small><b>{formatScore(score)}</b><small>{deltas.length > 0 ? `최근 ${deltas.length}판 ${change >= 0 ? "+" : ""}${change}` : "한 판 하면 바뀌어요"}</small></div>
      {deltas.length > 0 && (
        <svg viewBox="0 0 150 48" preserveAspectRatio="none" aria-hidden="true">
          <polyline points={points} fill="none" stroke="#ffd43b" strokeWidth="4" strokeLinejoin="round" strokeLinecap="round" vectorEffect="non-scaling-stroke" />
        </svg>
      )}
    </div>
  );
}

function Games() {
  const [games, setGames] = useState<PastGame[] | null>(null);
  const [page, setPage] = useState(0);
  const [more, setMore] = useState(false);
  const [error, setError] = useState("");
  useEffect(() => {
    getMyGames(page).then(
      (found) => {
        setGames((before) => (page === 0 ? found : [...(before ?? []), ...found]));
        setMore(found.length === SET_PAGE);
      },
      (failure: ApiError) => setError(failure.message),
    );
  }, [page]);
  const now = Date.now();
  return (
    <>
      {error && <p className="msgline err" role="alert">{error}</p>}
      {games?.length === 0 && <p className="empty">아직 끝까지 한 판이 없어요</p>}
      <div className="hlist">
      {games?.map((game) => {
        const row = (
          <>
            <Mosaic covers={game.covers} />
            <div><b>{game.setTitle}</b><span>{describeDay(game.endedAt, now)} · {game.solo ? "혼자 연습" : describeOthers(game.others)}</span></div>
            {game.solo ? <span className="rk">{game.correctCount}곡<small>{game.songCount}곡 중</small></span> : <span className="rk">{game.rank}등<small>{formatScore(game.score)}점</small></span>}
          </>
        );
        return game.setCode ? <Link key={game.endedAt} to={`/sets/${game.setCode}`} className="hist">{row}</Link> : <div key={game.endedAt} className="hist">{row}</div>;
      })}
      </div>
      {more && <button type="button" className="btn ghost wide" onClick={() => setPage(page + 1)}>더 보기</button>}
    </>
  );
}

function MySets({ tab }: { tab: "mine" | "liked" }) {
  const navigate = useNavigate();
  const [sets, setSets] = useState<SetCard[] | null>(null);
  const [error, setError] = useState("");
  useEffect(() => {
    getSets(tab).then(setSets, (failure: ApiError) => setError(failure.message));
  }, [tab]);
  return (
    <div className="mysets">
      {error && <p className="msgline err" role="alert">{error}</p>}
      {sets?.length === 0 && <p className="empty">{tab === "mine" ? "아직 만든 세트가 없어요" : "아직 좋아요한 세트가 없어요"}</p>}
      {sets && <SetGrid sets={sets} mine={tab === "mine"} onPick={(set) => navigate(`/sets/${set.code}`)} />}
      {sets?.length === SET_PAGE && <Link to={`/sets?tab=${tab}`} className="btn ghost wide">모두 보기</Link>}
      {tab === "mine" && <Link to="/sets/new/edit" className="btn yellow wide">+ 내 세트 만들기</Link>}
    </div>
  );
}

function ProfileSheet({ user, onClose, onSaved }: { user: User; onClose: () => void; onSaved: (user: User) => void }) {
  const [profile, setProfile] = useState({ nickname: user.nickname, characterCode: user.characterCode });
  const [error, setError] = useState("");
  const save = () => changeProfile({ ...profile, nickname: shownNickname(profile) }).then(onSaved, (failure: ApiError) => setError(failure.message));
  return (
    <Sheet title="닉네임과 캐릭터" onClose={onClose}>
      <ProfileForm profile={profile} onChange={setProfile} />
      {error && <p className="msgline err" role="alert">{error}</p>}
      <button type="button" className="btn blue wide" onClick={save}>저장</button>
    </Sheet>
  );
}

function SettingsSheet({ onClose }: { onClose: () => void }) {
  const [current, setCurrent] = useState("");
  const [next, setNext] = useState("");
  const [error, setError] = useState<ApiError | null>(null);
  const [done, setDone] = useState(false);
  const submit = (event: FormEvent) => {
    event.preventDefault();
    changePassword(current, next).then(
      () => {
        setCurrent("");
        setNext("");
        setError(null);
        setDone(true);
      },
      (failure: ApiError) => {
        setDone(false);
        setError(failure);
      },
    );
  };
  // 회원 전용 화면이 로그인으로 보내기 전에 첫 화면을 새로 연다
  const signOut = () => logout().then(() => location.replace(`${APP_ROOT}/`), setError);
  const fieldError = (name: string) => (error?.field === name ? error.message : null);
  return (
    <Sheet title="설정" onClose={onClose}>
      <form onSubmit={submit}>
        <Field id="current" label="지금 비밀번호" type="password" autoComplete="current-password" value={current} error={fieldError("current")} onChange={(event) => { setCurrent(event.target.value); setDone(false); }} />
        <Field id="next" label="새 비밀번호" hint="8자 이상" type="password" autoComplete="new-password" value={next} error={fieldError("password")} ok={done ? "비밀번호를 바꿨어요" : null} onChange={(event) => { setNext(event.target.value); setDone(false); }} />
        {error && error.field === null && <p className="msgline err" role="alert">{error.message}</p>}
        <button type="submit" className="btn yellow wide" disabled={current === "" || next.length < 8}>비밀번호 바꾸기</button>
      </form>
      <button type="button" className="btn ghost wide" onClick={signOut}>로그아웃</button>
    </Sheet>
  );
}
