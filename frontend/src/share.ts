//20241476-김도훈-(2026-12-17)
import { useState } from "react";
import { APP_ROOT } from "./api/client";

/** 휴대폰은 카톡 같은 앱을 고르는 창을 띄우고, PC 는 글과 주소를 복사한다. */
export function useShare() {
  const [copied, setCopied] = useState(false);
  const share = async (text: string, path: string) => {
    const url = `${location.origin}${APP_ROOT}${path}`;
    if (navigator.share) {
      // 고르는 창을 그냥 닫아도 오류가 온다
      await navigator.share({ title: "음잘알", text, url }).catch(() => undefined);
      return;
    }
    try {
      await navigator.clipboard.writeText(`${text}\n${url}`);
      setCopied(true);
      window.setTimeout(() => setCopied(false), 2_000);
    } catch {
      window.prompt("이 주소를 복사해 보내 주세요", url);
    }
  };
  return { copied, share };
}
