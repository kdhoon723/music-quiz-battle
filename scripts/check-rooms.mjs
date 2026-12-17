//20241476-김도훈-(2026-12-17)
// 방 대결을 실제 서버에서 여러 명이 동시에 해 본다. Node 22 이상.
// 사용법: node scripts/check-rooms.mjs [방 수] [서버 주소]      여러 방 동시 진행
//         node scripts/check-rooms.mjs talk [서버 주소]         봇 셋과 한 판을 하며 대화를 찍는다
//         node scripts/check-rooms.mjs again [서버 주소]        회원이 방을 열고 두 판을 이어서 한다
import assert from "node:assert/strict";
import { member } from "./member.mjs";

const mode = process.argv[2] ?? "10";
const roomCount = Number(mode);
const base = process.argv[3] ?? "http://localhost:18490/eumjal";
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

const SONGS = [
  ["아이유 밤편지", "Through the Night", "밤편지"], ["DAY6 예뻤어", "You Were Beautiful", "예뻤어"],
  ["뉴진스 ditto", "Ditto", "디토"], ["아이유 좋은 날", "Good Day", "좋은 날"], ["에잇 아이유", "eight", "에잇"],
  ["뉴진스 hype boy", "Hype Boy", "하입보이"], ["ive love dive", "LOVE DIVE", "러브 다이브"],
  ["bts spring day", "Spring Day", "봄날"], ["아이유 celebrity", "Celebrity", "셀러브리티"],
];

/** 방에 들어온 브라우저 하나. onPlay 에서 어떻게 답할지 정한다. */
class Player {
  constructor(code, titles) {
    Object.assign(this, { code, titles, messages: [], errors: [], total: 0, round: 0, solved: false });
  }

  async join(join) {
    this.socket = new WebSocket(`${base.replace("http", "ws")}/ws/room/${this.code}`, { headers: { Cookie: this.cookie ?? "" } });
    this.socket.onmessage = ({ data }) => this.receive(JSON.parse(data));
    await new Promise((resolve, reject) => {
      this.socket.onopen = resolve;
      this.socket.onerror = () => reject(new Error("연결 실패"));
    });
    const before = this.errors.length;
    this.send({ type: "JOIN", ...join });
    while (!this.last("JOINED") && this.errors.length === before) await sleep(10);
    return this.last("JOINED") !== undefined;
  }

  send(message) {
    this.socket.send(JSON.stringify(message));
  }

  last(type) {
    return this.messages.findLast((message) => message.type === type);
  }

  receive(message) {
    message.at = Date.now();
    this.messages.push(message);
    if (message.type === "ERROR") this.errors.push(message.message);
    if (message.type === "JOINED") this.id = message.playerId;
    if (message.type === "PREPARE") {
      this.round = message.round;
      this.solved = false;
      this.answer = this.titles.get(message.previewUrl);
      setTimeout(() => this.send({ type: "LOADED", round: message.round }), Math.random() * 400);
    }
    if (message.type === "CORRECT" && message.playerId === this.id) {
      this.solved = true;
      this.total = message.total;
    }
    const choosing = message.type === "PREPARE" && message.choices.length > 0;
    if (!this.solved && !choosing && ["CHAT", "PREPARE", "STATE"].includes(message.type) && message.playerId !== this.id) {
      const inRound = this.last("PREPARE") && !(this.last("REVEAL")?.round === this.round);
      if (inRound && this.answer && JSON.stringify(message).includes(this.answer)) this.leaked = message;
    }
    if (message.type === "PLAY") this.onPlay?.(message);
  }

  /** 소리가 난 뒤 ms 만에 답한다. */
  answerAt(play, ms, text) {
    setTimeout(() => !this.solved && this.round === play.round && this.send({ type: "ANSWER", text }), play.startAt - Date.now() + ms);
  }
}

const owner = await member(base, "세트주인");
const items = [];
for (const [query, want, alias] of SONGS) {
  const { body } = await owner("GET", `/songs?q=${encodeURIComponent(query)}`);
  const song = body.songs?.find((row) => row.title.startsWith(want) || row.title === alias);
  if (song) items.push({ trackId: song.trackId, startMs: 0, aliases: [alias] });
  else console.log("검색에 없음:", query);
}
assert.ok(items.length >= 5);
const made = await owner("POST", "/sets", { title: "동시 접속 확인", description: "", isPublic: false, tags: ["아이돌"], items });
assert.equal(made.status, 201, JSON.stringify(made.body));
const titles = new Map(made.body.items.map((item) => [item.previewUrl, item.title]));

async function openRoom(botIds, settings, cookie = "") {
  const response = await fetch(`${base}/api/rooms`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Cookie: cookie },
    body: JSON.stringify({ nickname: "방장", characterCode: "drum", setCode: made.body.code, botIds, settings: { songCount: 5, stageMode: "FULL", answerMode: "TEXT", showWrong: true, botLevel: "NORMAL", ...settings } }),
  });
  assert.equal(response.status, 201, await response.clone().text());
  const { code, token } = await response.json();
  const host = new Player(code, titles);
  host.cookie = cookie;
  assert.ok(await host.join({ token }));
  return host;
}

if (mode === "again") {
  const host = await openRoom([3], { stageMode: "ONE" }, owner.cookie());
  host.onPlay = (play) => host.answerAt(play, 600, play.round === 5 ? "모르겠다" : host.answer);
  for (let game = 1; game <= 2; game++) {
    host.send({ type: "START" });
    while (host.messages.filter((message) => message.type === "SAVED").length < game) await sleep(100);
    const mine = host.last("FINISHED").ranking.find((row) => row.playerId === host.id);
    assert.equal(mine.playerType, "USER");
    assert.equal(mine.correctCount, 4);
    console.log(`${game}번째 판 저장 ${host.last("SAVED").shareCode}, 실력 점수 ${mine.skillDelta}`);
    host.send({ type: "AGAIN" });
    await sleep(200);
  }
  process.exit(0);
}

if (mode === "talk") {
  const host = await openRoom([1, 2, 4]);
  const names = () => new Map(host.last("STATE").players.map((player) => [player.id, player.nickname]));
  let shown = 0;
  let playAt = Date.now();
  const print = setInterval(() => {
    for (; shown < host.messages.length; shown++) {
      const m = host.messages[shown];
      const who = names().get(m.playerId);
      const time = `${((m.at - playAt) / 1000).toFixed(1).padStart(5)}초`;
      if (m.type === "PREPARE") console.log(`\n── ${m.round}번째 곡 (정답: ${titles.get(m.previewUrl)}, 표지 ${m.blurCover ? "있음" : "없음"})`);
      if (m.type === "PLAY") { playAt = m.startAt; console.log(`   [${m.stage}초 듣기]`); }
      if (m.type === "CHAT") console.log(`${time}  ${who}: ${m.text}`);
      if (m.type === "WRONG") console.log(`${time}  ${who} ✗ ${m.text ?? "(가려진 답)"}`);
      if (m.type === "CORRECT") console.log(`${time}  ${who} 정답! +${m.score}`);
      if (m.type === "FINISHED") console.log("\n순위:", m.ranking.map((r) => `${r.rank}. ${r.nickname} ${r.score}`).join(", "));
    }
  }, 50);
  setTimeout(() => host.send({ type: "CHAT", text: "안녕 다들" }), 3_000);
  await sleep(9_000);
  host.onPlay = (play) => {
    if (play.stage === 4 || (play.round % 2 === 0 && play.stage === 2)) host.answerAt(play, 5_500, host.answer);
    if (play.round === 2 && play.stage === 1) setTimeout(() => host.send({ type: "CHAT", text: "허세왕 너 이거 모르지" }), 3_000);
    if (play.round === 3 && play.stage === 1) setTimeout(() => host.send({ type: "CHAT", text: "ㅋㅋㅋㅋ 뭐야 이거" }), 4_000);
  };
  host.send({ type: "START", force: true });
  while (!host.last("SAVED")) await sleep(200);
  await sleep(5_000);
  clearInterval(print);
  process.exit(0);
}

const started = Date.now();
const results = await Promise.all(Array.from({ length: roomCount }, async (_, index) => {
  const choice = index % 4 === 3;
  const host = await openRoom(index % 2 ? [1, 2] : [], { answerMode: choice ? "CHOICE" : "TEXT" });
  const seats = 8 - (index % 2 ? 2 : 0);
  // 빈자리보다 많은 사람이 한꺼번에 들어온다
  const guests = Array.from({ length: index === 0 ? 20 : seats - 1 }, () => new Player(host.code, titles));
  const entered = await Promise.all(guests.map((guest, i) => guest.join({ nickname: `손님${i}`, characterCode: "lp" })));
  const players = [host, ...guests.filter((_, i) => entered[i])];
  assert.equal(players.length, seats, "정원만큼만 들어온다");
  players.forEach((player, i) => {
    player.onPlay = (play) => {
      if (player.solved) return;
      if (i % 3 === 2 && play.stage === 1) {
        player.answerAt(play, 500, choice ? "없는 보기" : `틀린 답 ${i}`);
        // 첫 곡만 2초 단계까지 간다
        if (play.round === 1) return;
      }
      player.answerAt(play, 700 + Math.random() * 2_500, player.answer);
      if (play.round % 2) setTimeout(() => player.send({ type: "CHAT", text: `이거 ${player.answer} 맞지?` }), play.startAt - Date.now() + 400);
    };
  });
  players.slice(1).forEach((player) => player.send({ type: "READY", ready: true }));
  await sleep(200);
  host.send({ type: "START" });

  // 두 번째 곡에서 한 명이 끊겼다가 같은 열쇠로 돌아온다
  const dropped = players.at(-1);
  while (dropped.round < 2) await sleep(50);
  const { id, total } = dropped;
  const { token } = dropped.last("JOINED");
  dropped.socket.close();
  await sleep(700);
  const back = new Player(host.code, titles);
  back.onPlay = dropped.onPlay && ((play) => back.answerAt(play, 1_500, back.answer));
  assert.ok(await back.join({ token }));
  await sleep(200);
  assert.equal(back.id, id, "같은 자리로 돌아온다");
  assert.ok(back.last("STATE").players.find((player) => player.id === id).score >= total);
  players[players.length - 1] = back;

  while (!host.last("SAVED")) {
    assert.ok(Date.now() - started < 240_000, `방 ${host.code} 이 멈춤: ${JSON.stringify(host.messages.at(-1))}`);
    await sleep(100);
  }
  await sleep(300);
  const finished = host.last("FINISHED");
  for (const player of players) {
    assert.equal(player.leaked, undefined, `정답이 샘: ${JSON.stringify(player.leaked)?.slice(0, 300)}`);
    assert.deepEqual(player.last("FINISHED").ranking, finished.ranking, "모두 같은 순위를 본다");
    assert.equal(finished.ranking.find((row) => row.playerId === player.id).score, player.total);
    assert.equal(player.messages.filter((message) => message.type === "SAVED").length, 1);
  }
  // 같은 재생 신호가 모두에게 얼마나 먼저 도착했나
  const leads = players.flatMap((player) => player.messages.filter((m) => m.type === "PLAY" && m.startAt > m.at - 900).map((m) => m.startAt - m.at));
  assert.ok(host.last("SAVED").shareCode);
  return { code: host.code, share: host.last("SAVED").shareCode, people: players.length, lead: Math.min(...leads.filter((lead) => lead > 0)), errors: players.flatMap((player) => player.errors) };
}));

const people = results.reduce((sum, result) => sum + result.people, 0);
console.log(`방 ${results.length}개, 동시에 사람 ${people}명, ${((Date.now() - started) / 1000).toFixed(0)}초. 모든 방이 끝까지 진행되고 저장됨`);
console.log(`재생 신호는 소리 나기 최소 ${Math.min(...results.map((result) => result.lead))}ms 전에 도착`);
const errors = new Map();
for (const error of results.flatMap((result) => result.errors)) errors.set(error, (errors.get(error) ?? 0) + 1);
console.log("거절한 요청:", Object.fromEntries(errors));
console.log("결과 코드:", results.map((result) => result.share).join(" "));
process.exit(0);
