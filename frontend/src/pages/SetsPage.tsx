//20241476-김도훈-(2026-12-17)
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { useAccount } from "../account";
import { TopBar } from "../components/parts";
import { SetBrowser } from "../components/SetBrowser";

/** 07 세트 고르기 */
export function SetsPage() {
  const { me } = useAccount();
  const navigate = useNavigate();
  const mine = useSearchParams()[0].get("tab") === "mine" && me !== null;
  if (me === undefined) return <main className="scr" />;
  return (
    <main className="scr">
      <TopBar title="세트" onBack={() => navigate("/")} />
      <h1 className="ttl2">오늘 뭐 맞혀볼까</h1>
      <SetBrowser initialTab={mine ? "mine" : "popular"} onPick={(set) => navigate(`/sets/${set.code}`)} />
      <Link to="/sets/new/edit" className="mk">
        <b>+ 내 세트 만들기</b>
        <span>곡 검색해서 담으면 표지가 자동으로 붙어요</span>
      </Link>
    </main>
  );
}
