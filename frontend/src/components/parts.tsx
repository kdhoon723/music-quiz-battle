//20241476-김도훈-(2026-12-17)
import { useEffect, type InputHTMLAttributes, type ReactNode } from "react";
import { characterOf, type CharacterCode } from "../game/characters";

/** 여러 화면이 함께 쓰는 작은 부품. 모양은 styles/sticker.css 에 있다. */

export function Avatar({ code, size = "", round = false }: { code: CharacterCode; size?: "" | "t" | "s" | "m" | "lg" | "xl" | "pk"; round?: boolean }) {
  const character = characterOf(code);
  return (
    <span className={`av ${size} ${round ? "r" : ""}`}>
      <img src={character.image} alt={character.name} />
    </span>
  );
}

/** 앞 4곡의 표지를 2×2 로 붙인다. */
export function Mosaic({ covers, big = false }: { covers: string[]; big?: boolean }) {
  return (
    <span className={`mos ${big ? "big" : ""}`}>
      {covers.slice(0, 4).map((cover) => (
        <img key={cover} src={cover} alt="" />
      ))}
    </span>
  );
}

export const Logo = () => <span className="logo">음잘알</span>;

const ICONS = {
  dice: "M5 5h14v14H5zM9 9h.01M15 15h.01M15 9h.01M9 15h.01M12 12h.01",
  speaker: "M4 9.5v5h3.5L12 18.5v-13L7.5 9.5zM15.5 9a4 4 0 0 1 0 6M18 6.5a8 8 0 0 1 0 11",
  crown: "M4 17V7.5l4.5 4L12 5l3.5 6.5 4.500-4V17z",
  send: "M12 19V5.500M6 11l6-6 6 6",
  back: "M15 5l-7 7 7 7",
  search: "M10.500 4.500a6 6 0 1 0 0 12 6 6 0 0 0 0-12zM15 15l5 5",
  drag: "M5 8h14M5 12h14M5 16h14",
  play: "M8 5.500v13l10.500-6.500z",
  stop: "M7 7h10v10H7z",
} as const;

export function Icon({ name, size = 22, fill = "none" }: { name: keyof typeof ICONS; size?: number; fill?: string }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill={fill} stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d={ICONS[name]} />
    </svg>
  );
}

export function TopBar({ title, onBack, children }: { title: string; onBack: () => void; children?: ReactNode }) {
  return (
    <div className="topbar">
      <button type="button" className="back" aria-label="뒤로" onClick={onBack}><Icon name="back" /></button>
      <b>{title}</b>
      {children}
    </div>
  );
}

/** 이름, 입력칸, 그 칸의 안내나 잘못된 까닭. */
export function Field({ id, label, hint, error, ok, ...input }: { id: string; label: string; hint?: string; error?: string | null; ok?: string | null } & InputHTMLAttributes<HTMLInputElement>) {
  return (
    <div className="field">
      <label htmlFor={id}>{label}{hint && <em>{hint}</em>}</label>
      <input id={id} className={`input ${error ? "bad" : ""}`} aria-invalid={Boolean(error)} aria-describedby={`${id}-note`} {...input} />
      <p id={`${id}-note`} className={`msgline ${error ? "err" : "ok"}`} role="status">{error ?? ok}</p>
    </div>
  );
}

/** 아래에서 올라오는 시트. 바깥을 누르거나 Esc 로 닫는다. */
export function Sheet({ title, sub, onClose, children }: { title: string; sub?: ReactNode; onClose: () => void; children: ReactNode }) {
  useEffect(() => {
    const close = (event: KeyboardEvent) => event.key === "Escape" && onClose();
    window.addEventListener("keydown", close);
    return () => window.removeEventListener("keydown", close);
  }, [onClose]);
  return (
    <div className="shade" onClick={(event) => event.target === event.currentTarget && onClose()}>
      <section className="sheet" role="dialog" aria-modal="true" aria-label={title}>
        <i className="grab" />
        <h2>{title}</h2>
        {sub && <p className="sub">{sub}</p>}
        {children}
      </section>
    </div>
  );
}

export function Dialog({ title, children }: { title: string; children: ReactNode }) {
  return (
    <div className="veil">
      <div className="dlg" role="alertdialog" aria-label={title}>
        <h2>{title}</h2>
        {children}
      </div>
    </div>
  );
}

/** 여럿 중 하나 고르기. */
export function Choice<T extends string | number>({ label, value, options, onChange }: { label: string; value: T; options: { value: T; text: string; note?: string }[]; onChange: (value: T) => void }) {
  return (
    <div className="opt" role="radiogroup" aria-label={label}>
      <b>{label}</b>
      <div className="seg">
        {options.map((option) => (
          <button key={option.value} type="button" role="radio" aria-checked={option.value === value} className={option.value === value ? "on" : ""} onClick={() => onChange(option.value)}>
            {option.text}
            {option.note && <small>{option.note}</small>}
          </button>
        ))}
      </div>
    </div>
  );
}

export const formatScore = (score: number) => score.toLocaleString("ko-KR");
