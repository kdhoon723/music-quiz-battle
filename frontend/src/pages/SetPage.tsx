//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { useAccount } from "../account";
import { copySet, deleteSet, getRanking, getSet, likeSet, MIN_SONGS, type ApiError, type Difficulty, type SetDetail, type RankRow, type SoloRanking } from "../api/client";
import { Avatar, Dialog, formatScore, Mosaic, TopBar } from "../components/parts";
import { ReportSheet } from "../components/ReportSheet";
import { sound } from "../game/sound";
import { useShare } from "../share";

const LEVELS: [Difficulty, string, string][] = [["EASY", "쉬움", "#8fe3bd"], ["NORMAL", "보통", "var(--yel)"], ["HARD", "어려움", "#ff8a80"]];

/** 11 세트 상세. 담긴 제목은 보여 주지 않는다. */
export function SetPage() {
  const { code = "" } = useParams();
  const navigate = useNavigate();
  const { copied, share } = useShare();
  const [set, setSet] = useState<SetDetail | null>(null);
  const [error, setError] = useState<ApiError | null>(null);
  const [ranking, setRanking] = useState<SoloRanking | null>(null);
  const [asking, setAsking] = useState<"delete" | "copy" | "report" | null>(null);
  const [reported, setReported] = useState(false);
  const { me } = useAccount();
  useEffect(() => {
    getSet(code).then(setSet, setError);
    getRanking(code).then(setRanking, () => undefined);
  }, [code]);

  if (!set) {
    return (
      <main className="scr roomy">
        <TopBar title="세트" onBack={() => navigate("/sets")} />
        {error && <div className="middle"><Avatar code="mallang" size="xl" /><h1 className="ttl">{error.status === 404 ? "없는 세트예요" : error.message}</h1><Link to="/sets" className="btn ghost wide">다른 세트 보기</Link></div>}
      </main>
    );
  }
  const { card } = set;
  const remove = () =>
    deleteSet(code).then(
      () => navigate("/sets?tab=mine", { replace: true }),
      (failure: ApiError) => {
        setAsking(null);
        setError(failure);
      },
    );
  /** 손님은 로그인하고 이 화면으로 돌아온다. */
  const asMember = (action: () => void) => (me ? action() : navigate("/login", { state: { back: `/sets/${code}` } }));
  const like = () =>
    likeSet(code, !set.liked).then(({ liked, likeCount }) => setSet({ ...set, liked, card: { ...card, likeCount } }), setError);
  const copy = () =>
    copySet(code).then(
      (made) => navigate(`/sets/${made.code}/edit`),
      (failure: ApiError) => {
        setAsking(null);
        setError(failure);
      },
    );
  const practice = () => {
    sound.unlock();
    navigate(`/solo/${code}`, { state: { start: true } });
  };
  // 아직 아무도 안 해 본 세트는 모두 보통이라 보여 줄 것이 없다
  const known = set.difficulty.EASY + set.difficulty.HARD > 0;
  return (
    <main className="scr roomy">
      <TopBar title="" onBack={() => navigate(-1)}>
        <button type="button" className="share" onClick={() => share(`${card.title} · ${card.songCount}곡, 1초 듣고 맞혀 봐`, `/sets/${code}`)}>{copied ? "복사했어요" : "링크 보내기"}</button>
      </TopBar>
      <div className="setbig">
        <Mosaic covers={card.covers} />
        <div>
          <h1>{card.title}</h1>
          <div className="by"><Avatar code={card.ownerCharacter} size="t" />{card.ownerNickname} · {card.songCount}곡</div>
          <div className="by mut">{card.playCount > 0 ? `${formatScore(card.playCount)} 판 했어요` : "아직 아무도 안 해 봤어요"}</div>
        </div>
      </div>
      {set.description && <p className="lead">{set.description}</p>}
      {set.tags.length > 0 && <div className="chips left">{set.tags.map((tag) => <span key={tag}>#{tag}</span>)}</div>}
      <div className="acts">
        <button type="button" className={set.liked ? "on" : ""} aria-pressed={set.liked} aria-label={`좋아요 ${card.likeCount}`} onClick={() => asMember(like)}>{set.liked ? "♥" : "♡"} {formatScore(card.likeCount)}</button>
        {set.mine ? (
          <>
            <Link to={`/sets/${code}/edit`}>고치기</Link>
            <button type="button" onClick={() => setAsking("delete")}>지우기</button>
          </>
        ) : (
          <>
            <button type="button" onClick={() => asMember(() => setAsking("copy"))}>복사해서 고치기</button>
            <button type="button" disabled={reported} onClick={() => asMember(() => setAsking("report"))}>{reported ? "신고했어요" : "신고"}</button>
          </>
        )}
      </div>
      {known && (
        <>
          <div className="sec"><b>난이도</b><span>1초 정답률로 계산</span></div>
          <div className="bars">
            {LEVELS.filter(([level]) => set.difficulty[level] > 0).map(([level, name, color]) => <i key={level} style={{ flex: set.difficulty[level], background: color }}>{name} {set.difficulty[level]}</i>)}
          </div>
        </>
      )}
      {ranking && set.playable && (
        <>
          <div className="sec"><b>혼자 연습 순위</b><span>{ranking.songCount}곡 최고 점수</span></div>
          {ranking.top.length === 0 && <p className="empty">아직 아무도 없어요. 첫 1등이 되어 보세요</p>}
          {ranking.top.map((row) => <RankLine key={`${row.rank} ${row.nickname} ${row.score}`} row={row} />)}
          {ranking.mine && !ranking.top.some((row) => row.me) && <RankLine row={ranking.mine} />}
          {me === null && <p className="fine">로그인하고 하면 순위에 올라요</p>}
        </>
      )}
      {error && <p className="msgline err" role="alert">{error.message}</p>}
      <div className="push">
        {!set.playable && <p className="fine">{MIN_SONGS}곡이 있어야 할 수 있어요</p>}
        <div className="row2">
          <button type="button" className="btn ghost" disabled={!set.playable} onClick={practice}>혼자 연습</button>
          <button type="button" className="btn blue" disabled={!set.playable} onClick={() => navigate("/rooms/new", { state: { set: card } })}>방 만들기</button>
        </div>
      </div>
      {asking === "delete" && (
        <Dialog title="세트를 지울까요?">
          <p><b>{card.title}</b> 세트를 지우면 되돌릴 수 없어요.</p>
          <div className="row2 wide">
            <button type="button" className="btn ghost" onClick={() => setAsking(null)}>그냥 두기</button>
            <button type="button" className="btn red" onClick={remove}>지우기</button>
          </div>
        </Dialog>
      )}
      {asking === "copy" && (
        <Dialog title="내 세트로 복사할까요?">
          <p>고치는 화면에서 담긴 노래가 모두 보여요. 아직 안 해 봤다면 먼저 맞혀 보세요.</p>
          <div className="row2 wide">
            <button type="button" className="btn ghost" onClick={() => setAsking(null)}>그냥 두기</button>
            <button type="button" className="btn blue" onClick={copy}>복사하기</button>
          </div>
        </Dialog>
      )}
      {asking === "report" && <ReportSheet code={code} onClose={() => setAsking(null)} onDone={() => { setAsking(null); setReported(true); }} />}
    </main>
  );
}

function RankLine({ row }: { row: RankRow }) {
  return (
    <div className={`rank ${row.me ? "mine" : ""}`}>
      <span className="no">{row.rank}</span><Avatar code={row.characterCode} size="s" /><b>{row.me ? "나" : row.nickname}</b><span className="pt">{formatScore(row.score)}</span>
    </div>
  );
}
