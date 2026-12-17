//20241476-김도훈-(2026-12-17)
import { useCallback, useEffect, useRef, useState } from "react";
import { ApiError, getDraft, saveSet, type SetContents } from "../api/client";
import { EMPTY_SET, takeFacts } from "./draft";

const SAVE_AFTER_MS = 700;

export type SaveState = "untouched" | "saving" | "saved" | "failed";

/**
 * 고치면 잠시 뒤 저절로 저장된다. 처음 저장할 때 세트가 만들어져 코드가 생긴다.
 * 저장은 한 번에 하나만 보내고, 보내는 사이에 고친 것은 끝난 뒤 이어서 저장한다.
 */
export function useSetDraft(wanted: string | null, fallbackTitle: string) {
  const [draft, setDraft] = useState<SetContents | null>(wanted === null ? EMPTY_SET : null);
  const [code, setCode] = useState(wanted);
  const [state, setState] = useState<SaveState>("untouched");
  const [error, setError] = useState<ApiError | null>(null);
  const latest = useRef(draft ?? EMPTY_SET);
  const savedCode = useRef(wanted);
  const changes = useRef({ made: 0, saved: 0 });
  const sending = useRef(false);
  const timer = useRef(0);

  const put = useCallback((next: SetContents) => {
    latest.current = next;
    setDraft(next);
  }, []);

  useEffect(() => {
    if (savedCode.current !== null) {
      getDraft(savedCode.current).then(put, setError);
    }
  }, [put]);

  const save = useCallback(async () => {
    window.clearTimeout(timer.current);
    if (sending.current) return;
    sending.current = true;
    try {
      while (changes.current.saved < changes.current.made) {
        const sent = changes.current.made;
        setState("saving");
        const { current } = latest;
        const saved = await saveSet(savedCode.current, { ...current, title: current.title.trim() || fallbackTitle });
        changes.current.saved = sent;
        savedCode.current = saved.code;
        setCode(saved.code);
        put(takeFacts(latest.current, saved));
      }
      setState("saved");
      setError(null);
    } catch (failure) {
      setState("failed");
      setError(failure as ApiError);
    } finally {
      sending.current = false;
    }
  }, [fallbackTitle, put]);

  const edit = (change: (set: SetContents) => SetContents) => {
    put(change(latest.current));
    changes.current.made++;
    setState("saving");
    window.clearTimeout(timer.current);
    timer.current = window.setTimeout(save, SAVE_AFTER_MS);
  };

  useEffect(() => {
    // 화면을 떠나거나 창을 닫을 때 기다리던 저장을 바로 보낸다
    const flush = () => void save();
    window.addEventListener("pagehide", flush);
    return () => {
      window.removeEventListener("pagehide", flush);
      flush();
    };
  }, [save]);

  return { draft, code, state, error, edit, save };
}
