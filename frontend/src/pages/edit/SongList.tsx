//20241476-김도훈-(2026-12-17)
import { useState, type KeyboardEvent, type PointerEvent } from "react";
import type { DraftItem } from "../../api/client";
import { Icon } from "../../components/parts";
import { formatStart, move, needsKorean, shownTitle } from "../../sets/draft";

const EDGE = 80;

/** 담은 노래. 손잡이를 끌거나, 손잡이에서 위아래 화살표를 눌러 순서를 바꾼다. */
export function SongList({ items, onOpen, onMove }: { items: DraftItem[]; onOpen: (trackId: number) => void; onMove: (items: DraftItem[]) => void }) {
  const [drag, setDrag] = useState<{ from: number; startY: number; height: number; dy: number } | null>(null);
  const target = drag ? Math.max(0, Math.min(items.length - 1, drag.from + Math.round(drag.dy / drag.height))) : 0;

  const down = (event: PointerEvent<HTMLButtonElement>, from: number) => {
    event.currentTarget.setPointerCapture(event.pointerId);
    const row = event.currentTarget.parentElement as HTMLElement;
    setDrag({ from, startY: event.pageY, height: row.offsetHeight, dy: 0 });
  };
  const drags = (event: PointerEvent) => {
    if (!drag) return;
    if (event.clientY < EDGE) window.scrollBy(0, -14);
    else if (event.clientY > window.innerHeight - EDGE) window.scrollBy(0, 14);
    setDrag({ ...drag, dy: event.clientY + window.scrollY - drag.startY });
  };
  const drop = () => {
    if (drag && target !== drag.from) onMove(move(items, drag.from, target));
    setDrag(null);
  };
  const onKey = (event: KeyboardEvent, from: number) => {
    const to = from + (event.key === "ArrowUp" ? -1 : event.key === "ArrowDown" ? 1 : 0);
    if (to === from) return;
    event.preventDefault();
    if (to >= 0 && to < items.length) onMove(move(items, from, to));
  };
  const shift = (index: number) => {
    if (!drag) return 0;
    if (index === drag.from) return drag.dy;
    if (index > drag.from && index <= target) return -drag.height;
    if (index < drag.from && index >= target) return drag.height;
    return 0;
  };
  return (
    <div className={drag ? "dragging" : ""}>
      {items.map((item, index) => {
        const title = shownTitle(item);
        const missing = needsKorean(item);
        return (
          <div key={item.trackId} className={`songrow ${drag?.from === index ? "held" : ""}`} style={{ transform: shift(index) ? `translateY(${shift(index)}px)` : undefined }}>
            <button type="button" className="drag" aria-label={`${title} 순서 바꾸기. 위아래 화살표로 옮겨요`} onPointerDown={(event) => down(event, index)} onPointerMove={drags} onPointerUp={drop} onPointerCancel={() => setDrag(null)} onKeyDown={(event) => onKey(event, index)}><Icon name="drag" size={20} /></button>
            <img src={item.artworkUrl} alt="" draggable={false} />
            <div>
              <b>{title}</b>
              {!item.active ? <span className="warn">지금은 쓸 수 없는 노래예요</span> : missing ? <span className="warn">한글 정답이 없어요</span> : <span>{formatStart(item.startMs)}부터 · 정답 {item.commonAliases.length + item.aliases.length}개</span>}
            </div>
            <button type="button" className={`pill ${missing ? "y" : ""}`} aria-label={`${title} ${missing ? "한글 정답 넣기" : "고치기"}`} onClick={() => onOpen(item.trackId)}>{missing ? "넣기" : "고치기"}</button>
          </div>
        );
      })}
    </div>
  );
}
