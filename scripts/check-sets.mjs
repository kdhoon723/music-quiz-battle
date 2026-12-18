//20241476-김도훈-(2026-12-17)
// 세트 API 를 실제 서버, DB, iTunes 로 확인한다. 만든 세트는 지우고, 계정(chk로 시작)은 남는다.
// 사용법: node scripts/check-sets.mjs [서버 주소]
import assert from "node:assert/strict";
import { member } from "./member.mjs";

const base = process.argv[2] ?? "http://localhost:18490/eumjal";

const owner = await member(base, "만든이");
const other = await member(base, "다른이");
const guest = (path) => fetch(`${base}/api${path}`);

assert.equal((await guest("/songs?q=아이유")).status, 401);
// 기본 세트(db/seed-sets.sql, seed-sets-more.sql)에 없는 곡만 쓴다. 있는 곡은 이미 한글 정답이 있어 결과가 달라진다
const pick = async (query, want) => {
  const { status, body } = await owner("GET", `/songs?q=${encodeURIComponent(query)}`);
  assert.equal(status, 200, query);
  const song = body.songs.find((row) => row.title.startsWith(want)) ?? assert.fail(`${query}: ${want} 없음`);
  return { trackId: song.trackId, startMs: 0, aliases: [] };
};
const items = [];
for (const [query, want] of [["아이유 가을 아침", "Autumn Morning"], ["DAY6 zombie", "Zombie"], ["뉴진스 attention", "Attention"], ["아이유 strawberry moon", "strawberry moon"], ["헤이즈 and july", "And July"]]) {
  items.push(await pick(query, want));
}
items[0].aliases = ["가을 아침"];
items[0].startMs = 12_000;
items[3].aliases = ["스트로베리 문"];

const form = { title: "확인용 세트", description: "", isPublic: false, tags: ["발라드"], items };
const made = await owner("POST", "/sets", form);
assert.equal(made.status, 201, JSON.stringify(made.body));
const { code } = made.body;
assert.equal(made.body.items[0].title, "가을 아침");
assert.equal(made.body.items[0].originalTitle, "Autumn Morning");
assert.deepEqual(made.body.items.map((item) => item.needsKorean), [false, true, true, false, true]);
assert.ok(made.body.items[4].commonAliases.includes("And July"));
console.log("만들기: 한글 정답, 한글 정답 없는 곡 표시, feat 를 뺀 정답 확인");

const detail = await (await guest(`/sets/${code}`)).text();
for (const leak of ["가을 아침", "Autumn Morning", "Attention"]) assert.ok(!detail.includes(leak), `상세에 ${leak}`);
assert.equal(JSON.parse(detail).playable, true);
assert.ok(!(await (await guest("/sets?tab=recent")).text()).includes(code), "비공개 세트가 목록에 보임");
console.log("상세: 제목이 새지 않음, 비공개는 목록에 없음");

assert.equal((await other("GET", `/sets/${code}/edit`)).status, 403);
assert.equal((await other("PUT", `/sets/${code}`, form)).status, 403);
assert.equal((await other("DELETE", `/sets/${code}`)).status, 403);
const saved = await owner("PUT", `/sets/${code}`, { ...form, isPublic: true, items: [...items].reverse() });
assert.equal(saved.body.items.at(-1).title, "가을 아침");
assert.equal(saved.body.items.at(-1).startMs, 12_000);
assert.ok((await (await guest("/sets?tab=recent&q=확인용")).text()).includes(code));
console.log("고치기: 순서와 시작 지점 저장, 남은 못 고침, 공개하면 목록에 보임");

const broken = await owner("PUT", `/sets/${code}`, { ...form, items: [...items, { trackId: 1, startMs: 0 }] });
assert.equal(broken.status, 400);
assert.equal((await owner("GET", `/sets/${code}/edit`)).body.items.length, 5);
const both = await Promise.all(Array.from({ length: 6 }, (_, i) => owner("PUT", `/sets/${code}`, { ...form, title: `동시 ${i}` })));
console.log("동시 저장 6번:", both.map((r) => r.status).join(" "));
assert.ok(both.every((r) => r.status === 200));
assert.equal((await owner("GET", `/sets/${code}/edit`)).body.items.length, 5);

assert.equal((await owner("DELETE", `/sets/${code}`)).status, 204);
assert.equal((await guest(`/sets/${code}`)).status, 404);
console.log("없는 곡 거절, 삭제 확인. 모두 통과");
