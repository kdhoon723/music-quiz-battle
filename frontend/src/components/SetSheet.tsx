//20241476-김도훈-(2026-12-17)
import type { SetCard } from "../api/client";
import { Sheet } from "./parts";
import { SetBrowser } from "./SetBrowser";

export function SetSheet({ onPick, onClose }: { onPick: (set: SetCard) => void; onClose: () => void }) {
  return (
    <Sheet title="세트 고르기" onClose={onClose}>
      <SetBrowser playableOnly onPick={onPick} />
    </Sheet>
  );
}
