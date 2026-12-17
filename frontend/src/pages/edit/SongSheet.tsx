//20241476-김도훈-(2026-12-17)
import { useEffect, useState, type FormEvent } from "react";
import type { DraftItem } from "../../api/client";
import { Sheet } from "../../components/parts";
import { sound } from "../../game/sound";
import { formatStart, needsKorean, normalize, shownTitle } from "../../sets/draft";

const PREVIEW_MS = 30_000;
/** 서버의 SetForm.MAX_START_MS 와 같다. 4초까지 들려줄 수 있는 마지막 자리다. */
const MAX_START_MS = 26_000;
const BARS = 60;
const MAX_ALIASES = 10;

interface Props {
  item: DraftItem;
  onSave: (item: DraftItem) => void;
  onRemove: () => void;
  onClose: () => void;
}

/** 20 들려줄 곳과 정답 */
export function SongSheet({ item, onSave, onRemove, onClose }: Props) {
  const [startMs, setStartMs] = useState(item.startMs);
  const [aliases, setAliases] = useState(item.aliases);
  const [text, setText] = useState("");
  const [seconds, setSeconds] = useState(1);
  const [bars, setBars] = useState<number[] | null>(null);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    let current = true;
    sound.load(item.previewUrl).then((buffer) => current && setBars(peaks(buffer)), () => current && setFailed(true));
    return () => {
      current = false;
      sound.stop();
    };
  }, [item.previewUrl]);

  const listen = (length: number) => {
    sound.unlock();
    setSeconds(length);
    sound.playAt(item.previewUrl, startMs, Date.now(), length * 1000).catch(() => setFailed(true));
  };
  const withTyped = () => {
    const known = [...item.commonAliases, ...aliases].map(normalize);
    const alias = text.trim();
    return normalize(alias) === "" || known.includes(normalize(alias)) ? aliases : [...aliases, alias];
  };
  const add = (event: FormEvent) => {
    event.preventDefault();
    setAliases(withTyped());
    setText("");
  };
  const changed = { ...item, startMs, aliases: withTyped() };
  const isOn = (index: number) => {
    const at = (index / BARS) * PREVIEW_MS;
    return at >= startMs - PREVIEW_MS / BARS / 2 && at < startMs + seconds * 1000 - PREVIEW_MS / BARS / 2;
  };
  return (
    <Sheet title={shownTitle(changed)} sub={`${item.artist}${item.releaseYear ? ` · ${item.releaseYear}` : ""}`} onClose={onClose}>
      <div className="sec"><b>어디부터 들려줄까</b><span>{formatStart(startMs)}부터</span></div>
      <div className="wave">
        {(bars ?? Array.from({ length: BARS }, () => 0.15)).map((height, index) => <i key={index} className={isOn(index) ? "on" : ""} style={{ height: `${height * 100}%` }} />)}
        <span className="knob" style={{ left: `${(startMs / PREVIEW_MS) * 100}%` }} />
        <input type="range" min={0} max={MAX_START_MS} step={100} value={startMs} aria-label="들려줄 곳" aria-valuetext={`${startMs / 1000}초부터`} onChange={(event) => setStartMs(Number(event.target.value))} />
      </div>
      <div className="ticks"><span>0:00</span><span>미리듣기 30초 안에서 골라요</span><span>0:30</span></div>
      {failed && <p className="msgline err" role="alert">미리듣기를 불러오지 못했어요</p>}
      <div className="seg listen3">
        {[1, 2, 4].map((length) => <button key={length} type="button" className={length === seconds ? "on" : ""} onClick={() => listen(length)}>▶ {length}초</button>)}
      </div>
      <div className="sec"><b>정답으로 인정할 제목</b><span>띄어쓰기·대소문자 무시</span></div>
      <form className="alias" onSubmit={add}>
        {item.commonAliases.map((alias) => <span key={alias}>{alias}</span>)}
        {aliases.map((alias) => <button key={alias} type="button" aria-label={`정답 ${alias} 빼기`} onClick={() => setAliases(aliases.filter((other) => other !== alias))}>{alias} ×</button>)}
        {aliases.length < MAX_ALIASES && <input aria-label="정답 추가" placeholder={needsKorean({ ...item, aliases }) ? "+ 한글 제목" : "+ 추가"} maxLength={100} autoComplete="off" enterKeyHint="done" value={text} onChange={(event) => setText(event.target.value)} />}
      </form>
      <p className={`msgline ${needsKorean(changed) ? "err" : "ok"}`} role="status">{needsKorean(changed) ? "한글 제목을 넣어야 한글로 쓴 답도 맞아요" : `화면에는 “${shownTitle(changed)}”로 보여요`}</p>
      <div className="row2">
        <button type="button" className="btn ghost" onClick={onRemove}>빼기</button>
        <button type="button" className="btn blue" onClick={() => onSave(changed)}>저장</button>
      </div>
    </Sheet>
  );
}

/** 소리 크기를 막대 60개로 줄인다. 가장 큰 막대가 꽉 차게 맞춘다. */
function peaks(buffer: AudioBuffer): number[] {
  const samples = buffer.getChannelData(0);
  const size = Math.floor(samples.length / BARS);
  const loud = Array.from({ length: BARS }, (_, bar) => {
    let sum = 0;
    for (let i = bar * size; i < (bar + 1) * size; i += 16) sum += (samples[i] ?? 0) ** 2;
    return Math.sqrt(sum / (size / 16));
  });
  const top = Math.max(...loud, 0.001);
  return loud.map((value) => Math.max(0.08, value / top));
}
