//20241476-김도훈-(2026-12-17)
// 혼자 연습, 순위, 좋아요, 복사, 신고, 내 정보 API 를 실제 서버와 DB 로 확인한다. 계정(chk로 시작)과 세트는 남는다.
// 사용법: node scripts/check-solo.mjs [서버 주소]
import assert from "node:assert/strict";
import { member } from "./member.mjs";

const base = process.argv[2] ?? "http://localhost:18490/eumjal";
const ANSWER = "내가 넣은 정답";
const [owner, first, second] = [await member(base, "만든이"), await member(base, "일등이"), await member(base, "이등이")];
const guest = async (method, path, body) => {
  const response = await fetch(`${base}/api${path}`, { method, headers: { "Content-Type": "application/json" }, body: body && JSON.stringify(body) });
  return { status: response.status, body: response.status === 204 ? null : await response.json() };
};

const { songs } = (await owner("GET", "/songs?q=IU")).body;
const items = songs.slice(0, 6).map((song) => ({ trackId: song.trackId, startMs: 3000, aliases: [ANSWER] }));
const set = (await owner("POST", "/sets", { title: "확인용 ".repeat(8), description: "설명", isPublic: false, tags: ["발라드"], items })).body;
const path = `/sets/${set.code}`;

/** 앞에서부터 solve 곡은 1초에 맞히고 나머지는 정답을 본다. */
async function play(who, solve) {
  let view = (await who("POST", "/solo", { setCode: set.code, nickname: "손님", characterCode: "lp" })).body;
  const act = async (name, body) => (view = (await who("POST", `/solo/${view.id}/${name}`, { round: view.round, ...body })).body);
  while (view.phase !== "FINISHED") {
    assert.ok(!JSON.stringify(view).includes(ANSWER), "정답이 미리 보임");
    if (view.round <= solve) {
      await act("listen", { seconds: 1 });
      await act("answer", { text: "모르는 노래" });
      assert.equal(view.triesLeft, 2);
      await act("answer", { text: "내가넣은 정답!" });
    } else {
      await act("reveal");
    }
    assert.equal(view.phase, "REVEAL");
    // 두 번 눌러도 한 곡만 넘어간다
    const { id, round } = view;
    const both = await Promise.all([1, 2].map(() => who("POST", `/solo/${id}/next`, { round })));
    assert.ok(both.every(({ status }) => status === 200));
    view = (await who("GET", `/solo/${id}`)).body;
    assert.equal(view.round, Math.min(round + 1, view.total));
  }
  return view;
}

const [a, b, c] = await Promise.all([play(first, 5), play(second, 3), play(guest, 6)]);
assert.deepEqual([a, b, c].map(({ result }) => [result.saved, result.correctCount, result.member]), [[true, 5, true], [true, 3, true], [true, 6, false]]);
// 맞히면 난이도에 따라 5, 10, 20점이라 곡 통계가 쌓이면 값이 달라진다. 정확한 규칙은 JUnit 이 본다
assert.ok(a.result.skillDelta >= 5 * 5 - 3 && a.result.skillDelta <= 5 * 20 - 3, `실력 점수 ${a.result.skillDelta}`);
// 같은 세트를 여럿이 한꺼번에 끝내도 모두 저장되어야 한다
const crowd = await Promise.all(Array.from({ length: 12 }, () => play(guest, 1)));
assert.ok(crowd.every(({ result }) => result.saved), "동시에 끝난 판이 저장되지 않음");
const worse = await play(first, 1);
assert.equal(worse.result.best, false);
const ranking = (await second("GET", `${path}/ranking`)).body;
assert.deepEqual(ranking.top.map((row) => [row.rank, row.nickname, row.score]), [[1, "일등이", a.score], [2, "이등이", b.score]]);
assert.equal(ranking.mine.rank, 2);
assert.equal((await guest("GET", `${path}/ranking`)).body.mine, null);
console.log("혼자 연습과 순위: 최고 점수로 겨룸, 손님은 순위에 없음, 정답이 미리 보이지 않음");

assert.equal((await guest("PUT", `${path}/like`, {})).status, 401);
const likes = await Promise.all([first, first, first, second].map((who) => who("PUT", `${path}/like`, {})));
assert.ok(likes.every(({ status }) => status === 200));
assert.equal((await first("GET", path)).body.card.likeCount, 2);
assert.equal((await first("GET", "/sets?tab=liked")).body.sets[0].code, set.code);
assert.deepEqual((await first("DELETE", `${path}/like`, {})).body, { liked: false, likeCount: 1 });
assert.deepEqual((await first("DELETE", `${path}/like`, {})).body, { liked: false, likeCount: 1 });
assert.equal((await guest("GET", "/sets?tab=liked")).status, 401);
console.log("좋아요: 여러 번 눌러도 한 번, 취소, 좋아요한 세트 목록");

const copied = await first("POST", `${path}/copy`, {});
assert.equal(copied.status, 201);
const original = (await owner("GET", `${path}/edit`)).body;
assert.ok(copied.body.title.length <= 40 && copied.body.title.endsWith(" 복사"), copied.body.title);
assert.equal(copied.body.isPublic, false);
assert.deepEqual([copied.body.items, copied.body.tags, copied.body.description], [original.items, original.tags, "설명"]);
assert.equal((await first("PUT", `/sets/${copied.body.code}`, { title: "고친 복사본", items: [] })).status, 200);
assert.equal((await owner("GET", `${path}/edit`)).body.items.length, 6);
console.log("복사: 곡·시작 지점·정답·태그가 같고, 고쳐도 원본은 그대로");

assert.equal((await first("POST", `${path}/report`, { reason: "SPAM", detail: "장난" })).status, 204);
assert.equal((await first("POST", `${path}/report`, { reason: "ETC" })).status, 204);
assert.equal((await first("POST", `${path}/report`, { reason: "없는 이유" })).status, 400);
assert.equal((await owner("POST", `${path}/report`, { reason: "SPAM" })).status, 400);
assert.equal((await guest("POST", `${path}/report`, { reason: "SPAM" })).status, 401);
console.log("신고: 저장, 내 세트와 없는 이유 거절");

const me = (await first("GET", "/me")).body;
assert.equal(me.stats.games, 2);
assert.equal(me.stats.wins, 0);
assert.deepEqual([me.stats.correct, me.stats.songs, me.stats.stages], [6, 12, { 1: 6 }]);
assert.deepEqual(me.stats.skillDeltas, [worse.result.skillDelta, a.result.skillDelta]);
assert.equal((await first("GET", "/auth/me")).body.user.skillScore, 1000 + worse.result.skillDelta + a.result.skillDelta);
const games = (await first("GET", "/me/games")).body.games;
assert.deepEqual(games.map((game) => [game.solo, game.correctCount, game.songCount, game.setCode]), [[true, 1, 6, set.code], [true, 5, 6, set.code]]);
assert.equal((await first("PUT", "/me/profile", { nickname: "새이름", characterCode: "lp" })).body.nickname, "새이름");
assert.equal((await first("GET", "/auth/me")).body.user.characterCode, "lp");
assert.equal((await first("PUT", "/me/password", { current: "틀린것", next: "password2" })).status, 400);
assert.equal((await first("PUT", "/me/password", { current: "password1", next: "password2" })).status, 204);
const login = (password) => guest("POST", "/auth/login", { loginId: me.user.loginId, password });
assert.deepEqual([(await login("password1")).status, (await login("password2")).status], [401, 200]);
assert.equal((await guest("GET", "/me")).status, 401);
console.log("내 정보: 전적, 지난 판, 닉네임과 비밀번호 바꾸기. 모두 통과");
