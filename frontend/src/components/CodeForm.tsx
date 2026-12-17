//20241476-김도훈-(2026-12-17)
import { useState, type FormEvent } from "react";
import { useNavigate } from "react-router-dom";

/** 방 코드 4자리를 쓰고 들어간다. */
export function CodeForm({ label }: { label: string }) {
  const [code, setCode] = useState("");
  const navigate = useNavigate();
  const submit = (event: FormEvent) => {
    event.preventDefault();
    if (code.length === 4) {
      navigate(`/r/${code}`);
    }
  };
  return (
    <form className="codein" onSubmit={submit}>
      <div>
        <label htmlFor="code">{label}</label>
        <input id="code" value={code} placeholder="K7Q2" autoComplete="off" autoCapitalize="characters" spellCheck={false} maxLength={4} onChange={(event) => setCode(event.target.value.toUpperCase().replace(/[^0-9A-Z]/g, ""))} />
      </div>
      <button type="submit" className="btn small" disabled={code.length !== 4}>들어가기</button>
    </form>
  );
}
