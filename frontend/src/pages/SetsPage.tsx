//20241476-김도훈-(2026-12-17)
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { useAccount } from "../account";
import type { SetTab } from "../api/client";
import { TopBar } from "../components/parts";
import { SetBrowser } from "../components/SetBrowser";
import { sound } from "../game/sound";

/** 07 세트 고르기. 첫 화면의 혼자 연습으로 오면(?solo) 고르는 대로 시작한다. */
export function SetsPage() {
  const { me } = useAccount();
  const navigate = useNavigate();
  const [params] = useSearchParams();
  const solo = params.has("solo");
  const tab = params.get("tab");
  const initialTab: SetTab = me && (tab === "mine" || tab === "liked") ? tab : "popular";
  if (me === undefined) return <main className="scr roomy" />;
  return (
    <main className="scr roomy">
      <TopBar title={solo ? "혼자 연습" : "세트"} onBack={() => navigate("/")} />
      <h1 className="ttl2">{solo ? "어떤 세트로 할까" : "오늘 뭐 맞혀볼까"}</h1>
      <SetBrowser
        initialTab={initialTab}
        playableOnly={solo}
        onPick={(set) => {
          if (solo) sound.unlock();
          navigate(solo ? `/solo/${set.code}` : `/sets/${set.code}`, solo ? { state: { start: true } } : undefined);
        }}
      />
      {!solo && (
        <Link to="/sets/new/edit" className="mk">
          <b>+ 내 세트 만들기</b>
          <span>곡 검색해서 담으면 표지가 자동으로 붙어요</span>
        </Link>
      )}
    </main>
  );
}
