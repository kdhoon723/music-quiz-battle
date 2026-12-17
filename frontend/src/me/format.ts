//20241476-김도훈-(2026-12-17)
/** 받침이 있으면 과, 없으면 와. 한글이 아니면 와를 쓴다. */
function withParticle(name: string): string {
  const last = name.charCodeAt(name.length - 1) - 0xac00;
  return `${name}${last >= 0 && last < 11_172 && last % 28 > 0 ? "과" : "와"}`;
}

/** 같이 한 사람들. 셋보다 많으면 사람 수로 줄인다. */
export function describeOthers(others: string[]): string {
  if (others.length === 0) return "혼자";
  return others.length > 3 ? `${others.length + 1}명` : withParticle(others.join(", "));
}

const dayOf = (time: number) => new Date(time).setHours(0, 0, 0, 0);

export function describeDay(time: number, now: number): string {
  const days = Math.round((dayOf(now) - dayOf(time)) / 86_400_000);
  if (days === 0) return "오늘";
  if (days === 1) return "어제";
  const date = new Date(time);
  return `${date.getMonth() + 1}월 ${date.getDate()}일`;
}

/** 지금 점수에서 거꾸로 빼 가며 판마다의 점수를 오래된 것부터 돌려준다. deltas 는 새 것부터다. */
export function skillHistory(current: number, deltas: number[]): number[] {
  const scores = [current];
  for (const delta of deltas) scores.unshift((scores[0] ?? current) - delta);
  return scores;
}
