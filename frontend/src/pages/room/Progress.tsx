//20241476-김도훈-(2026-12-17)
import { formatScore } from "../../components/parts";

/** 위쪽 진행 칸과 내 점수. */
export function Progress({ round, total, done, score }: { round: number; total: number; done: boolean; score: number }) {
  return (
    <div className="prog">
      <span>{round}<small>/{total}</small></span>
      <div className="segs">
        {Array.from({ length: total }, (_, index) => (
          <i key={index} className={index + 1 < round || (done && index + 1 === round) ? "d" : index + 1 === round ? "now" : ""} />
        ))}
      </div>
      <b>{formatScore(score)}점</b>
    </div>
  );
}
