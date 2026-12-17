//20241476-김도훈-(2026-12-17)
import { useCallback, useEffect, useRef, useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import { actSolo, ApiError, getSolo, startSolo, type Solo, type SoloAction } from "../../api/client";
import { shownNickname } from "../../components/ProfileForm";
import { sound } from "../../game/sound";
import { loadProfile, loadSolo, saveSolo } from "../../game/storage";

export interface SoloControls {
  /** undefined 는 하던 연습이 있는지 물어보는 중, null 은 아직 시작하지 않은 것이다. */
  game: Solo | null | undefined;
  /** 이 단계의 답할 시간이 시작된 때(내 시계). */
  startAt: number | null;
  /** 마지막으로 소리를 튼 때. */
  soundAt: number | null;
  error: ApiError | null;
  busy: boolean;
  start: () => void;
  act: (action: SoloAction) => void;
  replay: () => void;
}

/** 혼자 연습 한 판. 서버에 물어보고 답을 그대로 화면으로 넘긴다. */
export function useSolo(setCode: string): SoloControls {
  const [game, setGame] = useState<Solo | null | undefined>(undefined);
  const [startAt, setStartAt] = useState<number | null>(null);
  const [soundAt, setSoundAt] = useState<number | null>(null);
  const [error, setError] = useState<ApiError | null>(null);
  const [busy, setBusy] = useState(false);
  const pending = useRef(false);
  const navigate = useNavigate();
  const wanted = (useLocation().state as { start?: boolean } | null)?.start === true;

  const show = useCallback((next: Solo) => {
    setGame(next);
    setStartAt(next.elapsedMs === null ? null : Date.now() - next.elapsedMs);
    setError(null);
  }, []);

  /** 한 번에 하나씩만 보낸다. 실패하면 화면은 그대로 두고 까닭을 보여 준다. */
  const run = useCallback(async (work: () => Promise<Solo>): Promise<Solo | null> => {
    if (pending.current) return null;
    pending.current = true;
    setBusy(true);
    try {
      const next = await work();
      show(next);
      return next;
    } catch (failure) {
      setError(failure as ApiError);
      return null;
    } finally {
      pending.current = false;
      setBusy(false);
    }
  }, [show]);

  const start = useCallback(() => {
    const profile = loadProfile();
    setSoundAt(null);
    void run(async () => {
      const made = await startSolo(setCode, { nickname: shownNickname(profile), characterCode: profile.characterCode });
      saveSolo(setCode, made.id);
      return made;
    });
  }, [run, setCode]);

  useEffect(() => {
    const id = loadSolo(setCode);
    const resume = id ? getSolo(id).catch(() => null) : Promise.resolve(null);
    void resume.then((found) => {
      if (found && !(wanted && found.phase === "FINISHED")) show(found);
      else {
        setGame(null);
        if (wanted) start();
      }
      // 새로고침했을 때 또 새로 시작하지 않게 표시를 지운다
      if (wanted) navigate(".", { replace: true, state: null });
    });
    return () => sound.stop();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [setCode]);

  const play = useCallback((solo: Solo, at: number) => {
    setSoundAt(at);
    sound.playAt(solo.previewUrl, solo.startMs, at, (solo.stage ?? 0) * 1000).catch(() => setError(new ApiError(0, "노래를 받지 못했어요. 다시 듣기를 눌러 주세요")));
  }, []);

  const act = useCallback((action: SoloAction) => {
    if (!game) return;
    sound.unlock();
    if (action.name === "reveal" || action.name === "next") sound.stop();
    void run(async () => {
      if (action.name === "listen") await sound.load(game.previewUrl).catch(() => Promise.reject(new ApiError(0, "노래를 받지 못했어요. 다시 눌러 주세요")));
      return actSolo(game.id, game.round, action);
    }).then((next) => {
      if (next && action.name === "listen" && next.elapsedMs !== null) play(next, Date.now() - next.elapsedMs);
    });
  }, [game, play, run]);

  // 소리를 낼 수 있으면 곡이 바뀔 때 1초를 바로 들려준다. 새로고침한 뒤에는 버튼을 한 번 눌러야 한다
  const round = game?.phase === "READY" ? game.round : null;
  const id = game?.id;
  useEffect(() => {
    if (round !== null && sound.isReady()) act({ name: "listen", seconds: 1 });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [id, round]);

  const replay = () => {
    if (!game) return;
    sound.unlock();
    setError(null);
    play(game, Date.now() + 80);
  };
  return { game, startAt, soundAt, error, busy, start, act, replay };
}
