//20241476-김도훈-(2026-12-17)
// 잘못된 값과 끊김 같은 예외 상황을 실제 서버에서 일으켜 보고, 결과를 마크다운 표로 적는다.
// 계정(chk로 시작)과 방이 남으므로 빈 DB 를 쓰는 서버에서 돌린다.
// 사용법: node scripts/check-errors.mjs [서버 주소]
import assert from "node:assert/strict";
import { member } from "./member.mjs";

const base = process.argv[2] ?? "http://localhost:18490/eumjal";
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const rows = [];

const request = async (method, path, body, headers = {}) => {
  const response = await fetch(`${base}${path}`, {
    method, redirect: "manual",
    headers: { "Content-Type": "application/json", ...headers },
    body: typeof body === "string" ? body : body && JSON.stringify(body),
  });
  const text = await response.text();
  let parsed = null;
  try { parsed = JSON.parse(text); } catch { /* 화면(HTML)은 본문을 쓰지 않는다 */ }
  return { status: response.status, body: parsed };
};
const guest = (method, path, body, headers) => request(method, `/api${path}`, body, headers);

/** 기대한 상태 코드가 맞는지 보고 표에 한 줄 더한다. */
function row(item, how, { status, body }, expected) {
  assert.equal(status, expected, `${item}: ${JSON.stringify(body)}`);
  rows.push([item, how, `${status}${body?.message ? ` "${body.message}"` : ""}`]);
}

class Tab {
  static async open(code, join) {
    const tab = new Tab();
    tab.messages = [];
    tab.socket = new WebSocket(`${base.replace("http", "ws")}/ws/room/${code}`);
    tab.socket.onmessage = ({ data }) => tab.messages.push(JSON.parse(data));
    await new Promise((resolve, reject) => Object.assign(tab.socket, { onopen: resolve, onerror: reject }));
    tab.send({ type: "JOIN", characterCode: "lp", ...join });
    await sleep(250);
    return tab;
  }

  send(message) {
    this.socket.send(typeof message === "string" ? message : JSON.stringify(message));
  }

  last(type) {
    return this.messages.findLast((message) => message.type === type);
  }

  /** 보낸 메시지를 서버가 거절했는지 보고 표에 한 줄 더한다. */
  async refused(item, how, message) {
    const before = this.messages.length;
    this.send(message);
    await sleep(250);
    const error = this.messages.slice(before).find(({ type }) => type === "ERROR");
    assert.ok(error, `${item}: 거절하지 않음`);
    rows.push([item, how, `거절 "${error.message}"`]);
  }
}

const owner = await member(base, "만든이");
const other = await member(base, "다른이");
const signup = { loginId: `chk${Date.now().toString(36)}`, password: "password1", nickname: "새사람", characterCode: "lp" };
row("짧은 비밀번호", "7자로 가입", await guest("POST", "/auth/signup", { ...signup, password: "1234567" }), 400);
row("잘못된 아이디", "한글 아이디로 가입", await guest("POST", "/auth/signup", { ...signup, loginId: "한글아이디" }), 400);
await guest("POST", "/auth/signup", signup);
row("아이디 중복", "이미 있는 아이디로 가입", await guest("POST", "/auth/signup", signup), 409);
row("틀린 비밀번호", "비밀번호를 틀리게 넣고 로그인", await guest("POST", "/auth/login", { loginId: signup.loginId, password: "password2" }), 401);
row("SQL 문을 넣은 로그인", "아이디에 `' OR '1'='1`을 넣고 로그인", await guest("POST", "/auth/login", { loginId: "' OR '1'='1", password: "' OR '1'='1" }), 401);

let limited;
// 문서용으로 비워 둔 주소라 실제 사용자와 겹치지 않는다
for (let count = 1; count <= 31; count++) limited = await guest("POST", "/auth/login", { loginId: "nobody", password: "password2" }, { "X-Forwarded-For": "203.0.113.9" });
row("로그인 반복 시도", "한 주소에서 10분 안에 31번 시도", limited, 429);

row("로그인 안 하고 세트 저장", "쿠키 없이 요청", await guest("POST", "/sets", {}), 401);
row("JSON이 아닌 본문", "`{\"title\":`처럼 잘린 값을 보냄", await guest("POST", "/auth/login", '{"title":'), 400);
row("너무 큰 본문", "1MB를 보냄", await guest("POST", "/auth/login", JSON.stringify({ loginId: "a".repeat(1_000_000) })), 413);

const { songs } = (await owner("GET", "/songs?q=IU")).body;
const items = songs.slice(0, 5).map(({ trackId }) => ({ trackId, startMs: 0, aliases: ["정답"] }));
const form = { title: "예외 확인", description: "", isPublic: false, tags: [], items };
row("빈 검색어", "검색어 없이 곡 찾기", await owner("GET", "/songs?q="), 400);
row("이름 없는 세트", "제목을 비우고 저장", await owner("POST", "/sets", { ...form, title: " " }), 400);
row("같은 곡 두 번", "한 곡을 두 번 담아 저장", await owner("POST", "/sets", { ...form, items: [...items, items[0]] }), 400);
row("없는 곡", "iTunes에 없는 곡 번호로 저장", await owner("POST", "/sets", { ...form, items: [...items, { trackId: 1, startMs: 0, aliases: [] }] }), 400);
row("미리듣기 범위 밖", "29초부터 들려주게 저장", await owner("POST", "/sets", { ...form, items: [{ ...items[0], startMs: 29_000 }] }), 400);
const { code: setCode } = (await owner("POST", "/sets", form)).body;
row("남의 세트 고치기", "다른 회원이 저장", await other("PUT", `/sets/${setCode}`, form), 403);
row("내 세트 신고", "만든 사람이 신고", await owner("POST", `/sets/${setCode}/report`, { reason: "SPAM", detail: "" }), 400);
row("없는 세트", "없는 주소 열기", await guest("GET", "/sets/zzzzzzzzzz"), 404);
const small = (await owner("POST", "/sets", { ...form, items: items.slice(0, 2) })).body.code;
const settings = { songCount: 5, stageMode: "FULL", answerMode: "TEXT", showWrong: true, botLevel: "NORMAL" };
const room = { nickname: "방장", characterCode: "drum", setCode, botIds: [], settings };
row("곡이 모자란 세트", "2곡짜리 세트로 방 만들기", await owner("POST", "/rooms", { ...room, setCode: small }), 409);
row("고를 수 없는 곡 수", "7곡으로 방 만들기", await owner("POST", "/rooms", { ...room, settings: { ...settings, songCount: 7 } }), 400);
row("없는 방", "없는 코드로 들어가기", await guest("GET", "/rooms/ZZZZ"), 404);

const { code, token } = (await owner("POST", "/rooms", room)).body;
const host = await Tab.open(code, { token });
const friend = await Tab.open(code, { nickname: "친구" });
const same = await Tab.open(code, { nickname: "친구" });
const names = same.last("STATE").players.map(({ nickname }) => nickname);
assert.equal(new Set(names).size, 3, names.join());
rows.push(["같은 닉네임", "두 명이 \"친구\"로 입장", `둘 다 입장하고 이름이 나뉨(${names.join(", ")})`]);
await friend.refused("방장이 아닌 사람이 시작", "손님이 시작 메시지를 보냄", { type: "START" });
await host.refused("준비 안 된 사람이 있는데 시작", "손님 둘이 준비하지 않은 채 시작", { type: "START" });
await friend.refused("빈 채팅", "공백만 보냄", { type: "CHAT", text: "  " });
await friend.refused("깨진 메시지", "JSON이 아닌 글자를 보냄", "{{{");
for (let i = 0; i < 5; i++) await Tab.open(code, { nickname: `손님${i}` });
const late = await Tab.open(code, { nickname: "아홉째" });
assert.ok(late.last("ERROR") && !late.last("JOINED"));
rows.push(["정원 초과", "8명이 있는 방에 한 명 더 입장", `거절 "${late.last("ERROR").message}"`]);
host.send({ type: "START", force: true });
while (!host.last("PLAY")) await sleep(50);
await sleep(Math.max(0, host.last("PLAY").startAt - Date.now() + 500));
for (let i = 0; i < 3; i++) { friend.send({ type: "ANSWER", text: `틀린 답 ${i}` }); await sleep(250); }
await friend.refused("기회를 다 쓰고 또 제출", "한 단계에서 네 번째 답을 보냄", { type: "ANSWER", text: "정답" });
const flood = host.messages.length;
for (let i = 0; i < 40; i++) host.send({ type: "CHAT", text: `도배 ${i}` });
await sleep(500);
const blocked = host.messages.slice(flood).find(({ type }) => type === "ERROR");
assert.ok(blocked);
rows.push(["채팅 도배", "한꺼번에 40번 보냄", `거절 "${blocked.message}"`]);
const seat = friend.last("JOINED");
friend.socket.close();
await sleep(300);
const back = await Tab.open(code, { token: seat.token });
assert.equal(back.last("JOINED").playerId, seat.playerId);
rows.push(["게임 도중 끊김", "연결을 끊었다가 같은 자리 열쇠로 다시 연결", `같은 자리로 돌아오고 쓴 기회도 그대로(남은 기회 ${back.last("JOINED").triesLeft})`]);

for (const [item, cookie] of [["로그인 안 하고 관리자 화면", ""], ["일반 회원이 관리자 화면", owner.cookie()]]) {
  const response = await fetch(`${base}/admin/users`, { redirect: "manual", headers: { Cookie: cookie } });
  assert.equal(response.status, 302);
  assert.match(response.headers.get("location"), /\/admin\/login/);
  rows.push([item, "`/admin/users`를 바로 열기", "302, 관리자 로그인 화면으로 보냄"]);
}
row("없는 주소", "`/sets/a/b/c` API 요청", await guest("GET", "/sets/a/b/c"), 404);

console.log("| 테스트 항목 | 테스트 방법 | 실행 결과 |\n|---|---|---|");
for (const cells of rows) console.log(`| ${cells.join(" | ")} |`);
process.exit(0);
