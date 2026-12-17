//20241476-김도훈-(2026-12-17)
import { useState } from "react";
import { reportSet, type ApiError, type ReportReason } from "../api/client";
import { Sheet } from "./parts";

const REASONS: [ReportReason, string][] = [["TITLE", "제목이 불쾌해요"], ["WRONG_ANSWER", "정답이 틀려요"], ["SPAM", "장난으로 만든 세트"], ["ETC", "다른 이유"]];

export function ReportSheet({ code, onClose, onDone }: { code: string; onClose: () => void; onDone: () => void }) {
  const [reason, setReason] = useState<ReportReason | null>(null);
  const [detail, setDetail] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const submit = () => {
    if (reason === null) return;
    setBusy(true);
    reportSet(code, reason, detail).then(onDone, (failure: ApiError) => {
      setError(failure.message);
      setBusy(false);
    });
  };
  return (
    <Sheet title="왜 신고하나요?" sub="관리자가 보고 처리해요. 누가 신고했는지는 만든 사람에게 보이지 않아요." onClose={onClose}>
      <div className="reasons" role="radiogroup" aria-label="신고하는 이유">
        {REASONS.map(([value, text]) => <button key={value} type="button" role="radio" aria-checked={reason === value} className={reason === value ? "on" : ""} onClick={() => setReason(value)}>{text}</button>)}
      </div>
      <textarea className="input" rows={2} maxLength={200} placeholder="더 알려 줄 것이 있으면 써 주세요" aria-label="자세한 내용" value={detail} onChange={(event) => setDetail(event.target.value)} />
      {error && <p className="msgline err" role="alert">{error}</p>}
      <div className="row2">
        <button type="button" className="btn ghost" onClick={onClose}>그만두기</button>
        <button type="button" className="btn red" disabled={reason === null || busy} onClick={submit}>신고하기</button>
      </div>
    </Sheet>
  );
}
