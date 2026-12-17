//20241476-김도훈-(2026-12-17)
import { useState, type FormEvent } from "react";
import { Link, Navigate, useLocation, useNavigate } from "react-router-dom";
import { useAccount } from "../account";
import { ApiError, login } from "../api/client";
import { Avatar, Field, TopBar } from "../components/parts";

/** 로그인하고 돌아갈 화면. 로그인과 회원가입이 주고받는다. */
export const useBack = () => (useLocation().state as { back?: string } | null)?.back ?? "/";

export function LoginPage() {
  const { me, enter } = useAccount();
  const back = useBack();
  const navigate = useNavigate();
  const [loginId, setLoginId] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  if (me) return <Navigate to={back} replace />;

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    setBusy(true);
    try {
      enter(await login(loginId.trim().toLowerCase(), password));
    } catch (failure) {
      setError((failure as ApiError).message);
      setBusy(false);
    }
  };
  return (
    <main className="scr">
      <TopBar title="로그인" onBack={() => navigate(-1)} />
      <div className="face"><Avatar code="cassette" size="xl" /></div>
      <h1 className="ttl">또 왔네</h1>
      <form onSubmit={submit}>
        <Field id="loginId" label="아이디" autoComplete="username" autoCapitalize="none" spellCheck={false} value={loginId} onChange={(event) => setLoginId(event.target.value)} />
        <Field id="password" label="비밀번호" type="password" autoComplete="current-password" value={password} error={error} onChange={(event) => { setPassword(event.target.value); setError(null); }} />
        <button type="submit" className="btn blue wide" disabled={busy || loginId === "" || password === ""}>로그인</button>
      </form>
      <p className="ctr signup">처음이면 <Link className="link" to="/signup" replace state={{ back }}>회원가입</Link></p>
      <p className="fine push">친구 방에는 로그인 없이 들어갈 수 있어요.<br />로그인하면 내 세트를 만들 수 있어요.</p>
    </main>
  );
}
