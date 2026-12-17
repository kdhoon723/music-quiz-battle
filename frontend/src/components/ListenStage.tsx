//20241476-김도훈-(2026-12-17)
import { useEffect, useRef, useState, type ReactNode } from "react";

const ANSWER_MS = 10_000;

interface Props {
  cover: string | null;
  /** 답할 시간이 시작된 때. */
  startAt: number | null;
  /** 소리가 나기 시작한 때. 다시 들으면 startAt 과 달라진다. */
  soundAt?: number | null;
  durationMs: number;
  compact: boolean;
  /** 남은 시간 대신 보여 줄 글. */
  label?: string;
  children: ReactNode;
}

/** 남은 시간 링과 흐린 표지. 매 화면마다 다시 그리는 값은 React 를 거치지 않고 직접 바꾼다. */
export function ListenStage({ cover, startAt, soundAt = startAt, durationMs, compact, label, children }: Props) {
  const ring = useRef<HTMLDivElement>(null);
  const clock = useRef<HTMLSpanElement>(null);
  const [sounding, setSounding] = useState(false);

  useEffect(() => {
    let frame = 0;
    const draw = () => {
      const passed = startAt === null ? 0 : Date.now() - startAt;
      const left = Math.min(ANSWER_MS, Math.max(0, ANSWER_MS - passed));
      ring.current?.style.setProperty("--left", `${(left / ANSWER_MS) * 100}%`);
      if (clock.current) clock.current.textContent = label ?? (startAt === null || passed < 0 ? "준비" : `0:${String(Math.ceil(left / 1000)).padStart(2, "0")}`);
      const heard = soundAt === null ? -1 : Date.now() - soundAt;
      setSounding(heard >= 0 && heard < durationMs);
      frame = requestAnimationFrame(draw);
    };
    draw();
    return () => cancelAnimationFrame(frame);
  }, [startAt, soundAt, durationMs, label]);

  return (
    <div className={compact ? "mini-stage" : "stage-box"}>
      <div className="stage">
        <div className="ring" ref={ring}>
          <div className="mystery">
            {cover && <img className="blur" src={cover} alt="" />}
            <span className="qm">?</span>
            <span className={`eq ${sounding ? "" : "still"}`}>{Array.from({ length: 7 }, (_, index) => <i key={index} />)}</span>
          </div>
        </div>
        <span className={`clock ${label ? "fix" : ""}`} ref={clock} role="timer" />
      </div>
      {children}
    </div>
  );
}
