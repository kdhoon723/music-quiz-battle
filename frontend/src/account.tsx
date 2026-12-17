//20241476-김도훈-(2026-12-17)
import { createContext, use, useCallback, useEffect, useMemo, useState, type ReactNode } from "react";
import { Navigate, useLocation } from "react-router-dom";
import { getMe, type User } from "./api/client";
import { saveProfile } from "./game/storage";

interface Account {
  /** undefined 는 아직 서버에 물어보는 중이다. */
  me: User | null | undefined;
  /** 로그인하면 방에 들어갈 때 쓰는 닉네임과 캐릭터도 계정의 것으로 바꾼다. */
  enter: (user: User) => void;
  leave: () => void;
}

const AccountContext = createContext<Account>({ me: undefined, enter: () => undefined, leave: () => undefined });

export const useAccount = () => use(AccountContext);

export function AccountProvider({ children }: { children: ReactNode }) {
  const [me, setMe] = useState<User | null | undefined>(undefined);
  useEffect(() => {
    getMe().then(setMe, () => setMe(null));
  }, []);
  const enter = useCallback((user: User) => {
    saveProfile({ nickname: user.nickname, characterCode: user.characterCode });
    setMe(user);
  }, []);
  const leave = useCallback(() => setMe(null), []);
  const account = useMemo(() => ({ me, enter, leave }), [me, enter, leave]);
  return <AccountContext value={account}>{children}</AccountContext>;
}

/** 회원만 쓰는 화면. 손님은 로그인으로 보내고, 로그인하면 돌아온다. */
export function MembersOnly({ children }: { children: ReactNode }) {
  const { me } = useAccount();
  const { pathname, search } = useLocation();
  if (me === undefined) return <main className="scr" />;
  return me === null ? <Navigate to="/login" replace state={{ back: pathname + search }} /> : children;
}
