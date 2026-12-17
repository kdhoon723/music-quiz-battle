//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { deleteSet, getSet, MIN_SONGS, type ApiError, type Difficulty, type SetDetail } from "../api/client";
import { Avatar, Dialog, formatScore, Mosaic, TopBar } from "../components/parts";
import { useShare } from "../share";

const LEVELS: [Difficulty, string, string][] = [["EASY", "쉬움", "#8fe3bd"], ["NORMAL", "보통", "var(--yel)"], ["HARD", "어려움", "#ff8a80"]];

/** 11 세트 상세. 담긴 제목은 보여 주지 않는다. */
export function SetPage() {
  const { code = "" } = useParams();
  const navigate = useNavigate();
  const { copied, share } = useShare();
  const [set, setSet] = useState<SetDetail | null>(null);
  const [error, setError] = useState<ApiError | null>(null);
  const [deleting, setDeleting] = useState(false);
  useEffect(() => {
    getSet(code).then(setSet, setError);
  }, [code]);

  if (!set) {
    return (
      <main className="scr">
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
        setDeleting(false);
        setError(failure);
      },
    );
  // 아직 아무도 안 해 본 세트는 모두 보통이라 보여 줄 것이 없다
  const known = set.difficulty.EASY + set.difficulty.HARD > 0;
  return (
    <main className="scr">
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
      {set.mine && (
        <div className="acts">
          <Link to={`/sets/${code}/edit`}>고치기</Link>
          <button type="button" onClick={() => setDeleting(true)}>지우기</button>
        </div>
      )}
      {known && (
        <>
          <div className="sec"><b>난이도</b><span>1초 정답률로 계산</span></div>
          <div className="bars">
            {LEVELS.filter(([level]) => set.difficulty[level] > 0).map(([level, name, color]) => <i key={level} style={{ flex: set.difficulty[level], background: color }}>{name} {set.difficulty[level]}</i>)}
          </div>
        </>
      )}
      {error && <p className="msgline err" role="alert">{error.message}</p>}
      <div className="push">
        {!set.playable && <p className="fine">{MIN_SONGS}곡이 있어야 방을 만들 수 있어요</p>}
        <button type="button" className="btn blue wide" disabled={!set.playable} onClick={() => navigate("/rooms/new", { state: { set: card } })}>이 세트로 방 만들기</button>
      </div>
      {deleting && (
        <Dialog title="세트를 지울까요?">
          <p><b>{card.title}</b> 세트를 지우면 되돌릴 수 없어요.</p>
          <div className="row2 wide">
            <button type="button" className="btn ghost" onClick={() => setDeleting(false)}>그냥 두기</button>
            <button type="button" className="btn red" onClick={remove}>지우기</button>
          </div>
        </Dialog>
      )}
    </main>
  );
}
