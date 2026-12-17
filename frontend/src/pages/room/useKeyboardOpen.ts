//20241476-김도훈-(2026-12-17)
import { useEffect, useState } from "react";

/** 보이는 높이가 이보다 낮으면 큰 표지를 줄인다. 가장 작은 휴대폰(높이 568)도 키보드가 없으면 이보다 높다. */
const COMPACT_HEIGHT = 520;

/**
 * 휴대폰 키보드가 올라왔는지. 보이는 높이를 --app-height 에도 적어, 입력창이 키보드 바로 위에 붙게 한다.
 * 아이폰은 키보드가 화면 높이를 줄이지 않고 덮기 때문에 visualViewport 를 봐야 한다.
 */
export function useKeyboardOpen(): boolean {
  const [open, setOpen] = useState(false);
  useEffect(() => {
    const viewport = window.visualViewport;
    if (!viewport) return;
    const root = document.documentElement;
    const update = () => {
      root.style.setProperty("--app-height", `${viewport.height}px`);
      setOpen(viewport.height < COMPACT_HEIGHT);
      window.scrollTo(0, 0);
    };
    update();
    viewport.addEventListener("resize", update);
    return () => {
      viewport.removeEventListener("resize", update);
      root.style.removeProperty("--app-height");
    };
  }, []);
  return open;
}
