//20241476-김도훈-(2026-12-17)
import { useEffect, useState, type FormEvent } from "react";
import { Link, Navigate, useNavigate } from "react-router-dom";
import { useAccount } from "../account";
import { ApiError, isIdAvailable, signup } from "../api/client";
import { Field, TopBar } from "../components/parts";
import { ProfileForm, shownNickname } from "../components/ProfileForm";
import { loadProfile } from "../game/storage";
import { useBack } from "./LoginPage";

const ID_RULE = /^[a-z0-9]{4,20}$/;
const MIN_PASSWORD = 8;
const CHECK_AFTER_MS = 400;

export function SignupPage() {
  const { me, enter } = useAccount();
  const back = useBack();
  const navigate = useNavigate();
  const [profile, setProfile] = useState(loadProfile);
  const [loginId, setLoginId] = useState("");
  const [free, setFree] = useState<boolean | null>(null);
  const [password, setPassword] = useState("");
  const [again, setAgain] = useState("");
  const [error, setError] = useState<ApiError | null>(null);
  const [busy, setBusy] = useState(false);
  const idOk = ID_RULE.test(loginId);

  useEffect(() => {
    setFree(null);
    if (!idOk) return;
    let current = true;
    const timer = window.setTimeout(() => isIdAvailable(loginId).then((result) => current && setFree(result), () => undefined), CHECK_AFTER_MS);
    return () => {
      current = false;
      window.clearTimeout(timer);
    };
  }, [loginId, idOk]);

  if (me) return <Navigate to={back} replace />;

  const serverError = (field: string) => (error?.field === field ? error.message : null);
  const idError = serverError("loginId") ?? (free === false ? "이미 있는 아이디예요" : loginId !== "" && !idOk ? "영문 소문자와 숫자로 4~20자예요" : null);
  const passwordError = serverError("password") ?? (password !== "" && password.length < MIN_PASSWORD ? `${MIN_PASSWORD}자 이상이어야 해요` : null);
  const againError = again !== "" && again !== password ? "위에 쓴 비밀번호와 달라요" : null;
  const ready = idOk && free !== false && password.length >= MIN_PASSWORD && again === password;

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    setBusy(true);
    try {
      enter(await signup({ loginId, password, nickname: shownNickname(profile), characterCode: profile.characterCode }));
    } catch (failure) {
      setError(failure as ApiError);
      setBusy(false);
    }
  };
  return (
    <main className="scr">
      <TopBar title="회원가입" onBack={() => navigate(-1)} />
      <ProfileForm profile={profile} onChange={setProfile} />
      <form className="fill" onSubmit={submit}>
        <Field id="loginId" label="아이디" hint="영문 소문자·숫자 4~20자" autoComplete="username" autoCapitalize="none" spellCheck={false} maxLength={20} value={loginId} error={idError} ok={free ? "쓸 수 있는 아이디예요" : null} onChange={(event) => { setLoginId(event.target.value.toLowerCase()); setError(null); }} />
        <Field id="password" label="비밀번호" hint={`${MIN_PASSWORD}자 이상`} type="password" autoComplete="new-password" value={password} error={passwordError} onChange={(event) => { setPassword(event.target.value); setError(null); }} />
        <Field id="again" label="비밀번호 한 번 더" type="password" autoComplete="new-password" value={again} error={againError} onChange={(event) => setAgain(event.target.value)} />
        {error && error.field !== "loginId" && error.field !== "password" && <p className="msgline err" role="alert">{error.message}</p>}
        <button type="submit" className="btn blue push" disabled={busy || !ready}>가입하기</button>
      </form>
      <p className="fine">비밀번호는 암호화해서 저장하고, 이메일은 받지 않아요.</p>
      <p className="ctr">이미 가입했으면 <Link className="link" to="/login" replace state={{ back }}>로그인</Link></p>
    </main>
  );
}
