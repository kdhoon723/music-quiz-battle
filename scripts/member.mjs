//20241476-김도훈-(2026-12-17)
// 확인용 회원을 만들고, 그 회원으로 API 를 부르는 함수를 돌려준다.
import assert from "node:assert/strict";

export async function member(base, nickname) {
  let cookie = "";
  const call = async (method, path, body) => {
    const response = await fetch(`${base}/api${path}`, {
      method,
      headers: { "Content-Type": "application/json", Cookie: cookie },
      body: body && JSON.stringify(body),
    });
    for (const header of response.headers.getSetCookie()) cookie = header.split(";")[0];
    const text = await response.text();
    return { status: response.status, body: text ? JSON.parse(text) : null };
  };
  const loginId = `chk${Date.now().toString(36)}${Math.floor(Math.random() * 1e6).toString(36)}`;
  const joined = await call("POST", "/auth/signup", { loginId, password: "password1", nickname, characterCode: "drum" });
  assert.equal(joined.status, 201);
  return Object.assign(call, { cookie: () => cookie });
}
