//20241476-김도훈-(2026-12-17)
// 기본 세트를 iTunes 에서 찾아 db/seed-sets.sql 로 만든다. 곡이나 정답을 바꾸려면 아래 목록을 고치고 다시 돌린다.
// iTunes 가 1분에 20번쯤만 받아 줘서 3분 넘게 걸린다. 찾은 곡은 .run/itunes 에 남겨 두어 다음에는 바로 끝난다.
// 다섯 번째 세트부터는 more-sets.mjs 에 있고, 이미 쓰는 DB 에도 더할 수 있게 db/seed-sets-more.sql 로 따로 만든다.
// 사용법: node scripts/default-sets.mjs
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { MORE_SETS } from "./more-sets.mjs";

const IDOL = "IDOL", BALLAD = "BALLAD", ETC = "ETC";
// [보일 제목, 보일 가수, 영어 가수 이름(찾은 결과 확인용), 더 인정할 정답, iTunes 제목(한국어 제목과 다를 때 확인용)]
const SETS = [
  { code: "defaultse1", title: "노래방 떼창 모음", description: "다 같이 부르는 노래만 모았어요. 1초면 벌써 따라 부르게 돼요.", tags: ["떼창", "노래방"], category: ETC, songs: [
    ["말달리자", "크라잉넛", /crying nut|크라잉/i, []], ["붉은 노을", "빅뱅", /bigbang/i, ["sunset glow"]],
    ["넌 내게 반했어", "노브레인", /no ?brain|노브레인/i, []], ["낭만고양이", "체리필터", /cherry ?filter|체리/i, []],
    ["오리 날다", "체리필터", /cherry ?filter|체리/i, []], ["챔피언", "싸이", /psy/i, ["champion"]],
    ["강남스타일", "싸이", /psy/i, ["gangnam style", "강남 스타일"]], ["벚꽃 엔딩", "버스커 버스커", /busker/i, ["cherry blossom ending"]],
    ["한 페이지가 될 수 있게", "DAY6", /day6/i, ["time of our life", "한페이지"]], ["예뻤어", "DAY6", /day6/i, ["you were beautiful"]],
    ["사건의 지평선", "윤하", /younha|윤하/i, ["event horizon"]], ["아모르 파티", "김연자", /yon ?ja|yeon ?ja|김연자/i, ["amor fati"]],
    ["비행기", "거북이", /turtles|거북이|geobugi/i, ["airplane"]], ["여수 밤바다", "버스커 버스커", /busker/i, ["yeosu night sea"]],
    ["삐딱하게", "지드래곤", /g-?dragon/i, ["crooked"]], ["뱅뱅뱅", "빅뱅", /bigbang/i, ["bang bang bang"]],
  ] },
  { code: "defaultse2", title: "요즘 아이돌 대전", description: "4세대 중심으로 골랐어요. 아이돌 고인물 봇을 이겨 보세요.", tags: ["아이돌", "4세대"], category: IDOL, songs: [
    ["Ditto", "뉴진스", /newjeans/i, ["디토"]], ["Hype Boy", "뉴진스", /newjeans/i, ["하입보이", "하입 보이"]],
    ["Super Shy", "뉴진스", /newjeans/i, ["슈퍼샤이", "슈퍼 샤이"]], ["LOVE DIVE", "아이브", /ive/i, ["러브다이브", "러브 다이브"]],
    ["I AM", "아이브", /ive/i, ["아이엠", "아이 엠"]], ["ANTIFRAGILE", "르세라핌", /sserafim/i, ["안티프래자일", "안티프레자일"]],
    ["Supernova", "에스파", /aespa/i, ["슈퍼노바", "수퍼노바"]], ["Next Level", "에스파", /aespa/i, ["넥스트 레벨", "넥스트레벨"]],
    ["퀸카", "(여자)아이들", /i-dle|idle/i, ["queencard"]], ["TOMBOY", "(여자)아이들", /i-dle|idle/i, ["톰보이"]],
    ["How You Like That", "블랙핑크", /blackpink/i, ["하우 유 라이크 댓", "하우유라이크댓"]], ["Dynamite", "방탄소년단", /bts/i, ["다이너마이트"]],
    ["손오공", "세븐틴", /seventeen/i, ["super"]], ["Magnetic", "아일릿", /illit/i, ["마그네틱"]],
    ["첫 만남은 계획대로 되지 않아", "TWS", /tws/i, ["plot twist", "첫만남은 계획대로 되지않아", "첫만남"]], ["APT.", "로제, 브루노 마스", /ros/i, ["아파트"]],
  ] },
  { code: "defaultse3", title: "밤에 듣는 발라드", description: "첫 음만 들어도 아는 발라드예요. 발라드 장인 봇이 강해요.", tags: ["발라드", "감성"], category: BALLAD, songs: [
    ["밤편지", "아이유", /iu/i, ["through the night"]], ["모든 날, 모든 순간", "폴킴", /paul kim|폴킴/i, ["every day, every moment", "모든날모든순간"]],
    ["거리에서", "성시경", /sung si|성시경|シギョン/i, ["on the street"]], ["너의 모든 순간", "성시경", /sung si|성시경|シギョン/i, ["every moment of you"]],
    ["야생화", "박효신", /hyo ?shin|박효신/i, ["wild flower"]], ["첫눈처럼 너에게 가겠다", "에일리", /ailee/i, ["i will go to you like the first snow", "첫눈처럼"]],
    ["가시", "버즈", /buzz|버즈/i, ["thorn"]], ["응급실", "izi", /izi/i, ["emergency room"]],
    ["좋니", "윤종신", /jong ?shin|윤종신/i, ["like it"]], ["눈의 꽃", "박효신", /hyo ?shin|박효신/i, ["snow flower"]],
    ["너를 만나", "폴킴", /paul kim|폴킴/i, ["me after you"]], ["벌써 일년", "브라운 아이즈", /brown eyes/i, ["already one year", "벌써 1년"]],
    ["어떻게 이별까지 사랑하겠어, 널 사랑하는 거지", "악뮤", /akmu|akdong/i, ["어떻게 이별까지 사랑하겠어", "how can i love the heartbreak, you're the one i love", "어사널사"]],
    ["사랑앓이", "FTISLAND", /ft ?island/i, ["lovesick"]], ["기억의 습작", "전람회", /exhibition|전람회|jeon|동률/i, ["etude of memories"]],
    ["좋은 날", "아이유", /iu/i, ["good day"]],
  ] },
  { code: "defaultse4", title: "그 시절 2세대 아이돌", description: "교복 입고 따라 추던 노래들이에요.", tags: ["아이돌", "2세대"], category: IDOL, songs: [
    ["Gee", "소녀시대", /girls.? generation/i, ["지"]], ["다시 만난 세계", "소녀시대", /girls.? generation/i, ["into the new world", "다만세"]],
    ["Tell Me", "원더걸스", /wonder ?girls/i, ["텔미", "텔 미"]], ["Nobody", "원더걸스", /wonder ?girls/i, ["노바디"]],
    ["SORRY, SORRY", "슈퍼주니어", /super junior/i, ["쏘리쏘리", "쏘리 쏘리"]], ["거짓말", "빅뱅", /bigbang/i, ["lies", "lie"]],
    ["하루하루", "빅뱅", /bigbang/i, ["haru haru", "day by day"]], ["Ring Ding Dong", "샤이니", /shinee/i, ["링딩동"]],
    ["누난 너무 예뻐", "샤이니", /shinee/i, ["replay"]], ["내가 제일 잘 나가", "2NE1", /2ne1/i, ["i am the best"]],
    ["I Don't Care", "2NE1", /2ne1/i, ["아이 돈 케어", "아이돈케어"]], ["Abracadabra", "브라운 아이드 걸스", /brown eyed/i, ["아브라카다브라"]],
    ["Roly-Poly", "티아라", /t-?ara/i, ["롤리폴리"]], ["주문 - MIROTIC", "동방신기", /tvxq|tohoshinki|동방/i, ["mirotic", "미로틱", "주문"]],
    ["Heartbeat", "2PM", /2pm/i, ["하트비트", "하트 비트"]], ["Bad Girl Good Girl", "미쓰에이", /miss ?a/i, ["배드걸 굿걸", "배드걸굿걸"]],
  ] },
];

const cacheFile = ".run/itunes/search.json";
mkdirSync(".run/itunes", { recursive: true });
let cache = {};
try { cache = JSON.parse(readFileSync(cacheFile, "utf8")); } catch { /* 처음 돌릴 때는 없다 */ }
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const norm = (text) => text.normalize("NFKC").toLowerCase().replace(/[^\p{L}\p{N}]/gu, "");

async function search(term, country) {
  const key = `${country}:${term}`;
  for (let attempt = 0; !cache[key] && attempt < 4; attempt++) {
    await sleep(attempt ? 15_000 : 3_100);
    try {
      const url = `https://itunes.apple.com/search?media=music&entity=song&limit=25&country=${country}&term=${encodeURIComponent(term)}`;
      const response = await fetch(url);
      if (response.ok) cache[key] = (await response.json()).results;
    } catch { /* 연결이 끊기면 잠시 뒤 다시 한다 */ }
  }
  writeFileSync(cacheFile, JSON.stringify(cache));
  return (cache[key] ?? []).map((row) => ({ ...row, country }));
}

const BAD = /inst|remix|live|cover|karaoke|ver\.|version|acoustic|mr\b|piano|lullaby|sped|slowed|japanese|english|medley|orchestr|tribute|edit\b|mix\b/i;

async function find([title, artist, artistPattern, aliases]) {
  const wanted = [title, ...aliases].map(norm);
  for (const [term, country] of [[`${artist} ${title}`, "US"], [`${aliases.find((a) => /^[\x00-\x7f]+$/.test(a)) ?? title} ${artist}`, "US"], [`${artist} ${title}`, "JP"]]) {
    const rows = (await search(term, country)).filter((row) => row.previewUrl && artistPattern.test(row.artistName) && !BAD.test(row.trackName));
    const bare = (row) => norm(row.trackName.replace(/[([].*?[)\]]/g, ""));
    const hit = rows.find((row) => wanted.includes(bare(row)) || wanted.includes(norm(row.trackName)))
      ?? rows.find((row) => wanted.some((w) => w.length > 1 && norm(row.trackName).includes(w)));
    if (hit) return hit;
  }
  return null;
}

const LATE_YEARS = 1;
const BAD_ALBUM = /karaoke|tribute|cover|live|concert|instrumental|remake|re-?record|lullaby|piano|remix|archive|전설의 무대|노래방|커버|라이브|리메이크/i;

// 원곡을 고른다. 제목이 맞는 결과 가운데 처음 나온 해와 가장 가까운 것을 쓴다(같은 이름의 다른 곡을 피한다).
// 처음 나온 해보다 늦은 음원만 있으면 다시 녹음한 것으로 보고 버린다.
async function findOriginal([title, artist, artistPattern, aliases, year, term], countries) {
  const wanted = [title, ...aliases].map(norm);
  const english = aliases.find((a) => /^[\x00-\x7f]+$/.test(a));
  const terms = [term ?? `${artist} ${title}`, ...(english && !term ? [`${english} ${artist}`] : [])];
  const hits = [];
  for (const country of countries) {
    for (const text of terms) {
      const rows = (await search(text, country)).filter((row) => row.previewUrl && row.artworkUrl100 && artistPattern.test(row.artistName)
        && !BAD.test(row.trackName) && !BAD_ALBUM.test(row.collectionName ?? ""));
      const bare = (row) => norm(row.trackName.replace(/[([].*?[)\]]/g, ""));
      hits.push(...rows.filter((row) => wanted.includes(bare(row)) || wanted.includes(norm(row.trackName))));
    }
    if (hits.length) break;
  }
  const gap = (row) => Math.abs(Number(row.releaseDate.slice(0, 4)) - year);
  hits.sort((a, b) => gap(a) - gap(b) || a.releaseDate.localeCompare(b.releaseDate));
  const best = hits[0];
  if (!best) return { row: null, why: "못 찾음" };
  const found = Number(best.releaseDate.slice(0, 4));
  return found - year > LATE_YEARS ? { row: null, why: `${found}년 음원만 있음(원곡 ${year}년)` } : { row: best };
}

const q = (value) => (value == null ? "NULL" : typeof value === "number" ? value : `'${String(value).replace(/\\/g, "\\\\").replace(/'/g, "''")}'`);
const out = [`-- 20241476-김도훈-(2026-12-17)
-- 처음부터 들어 있는 세트. scripts/default-sets.mjs 가 만든 파일이라 직접 고치지 않는다.
-- 주인은 로그인할 수 없는 계정 eumjal 이다(어떤 비밀번호와도 맞지 않는 값을 넣었고, 정지 상태다).
USE eumjal;

INSERT INTO users (login_id, password_hash, nickname, character_code, status) VALUES
  ('eumjal', '$2a$10$NNNNNNNNNNNNNNNNNNNNNu0000000000000000000000000000000', '음잘알', 'headphones', 'SUSPENDED');
SET @owner = LAST_INSERT_ID();
`];
const list = [`<!-- 20241476-김도훈-(2026-12-17) -->
# 기본 세트 초안

scripts/default-sets.mjs 가 만든 목록이다. 띄어쓰기, 문장 부호, 대소문자는 달라도 정답이라서 "정답으로 치는 말"에는 따로 적지 않는다.
`];
const seen = new Set();
let missing = 0;
for (const set of SETS) {
  out.push(`\n-- ${set.title}\nINSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES (${q(set.code)}, @owner, ${q(set.title)}, ${q(set.description)}, TRUE);\nSET @set_id = LAST_INSERT_ID();`);
  for (const tag of set.tags) out.push(`INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, ${q(tag)});`);
  console.log(`\n${set.title}`);
  list.push(`\n## ${set.title}\n\n${set.description}\n\n| | 노래 | 가수 | 해 | 정답으로 치는 말 |\n|---|---|---|---|---|`);
  let order = 0;
  for (const song of set.songs) {
    const row = await find(song);
    const [title, artist, , aliases] = song;
    console.log(row ? `  ${title} - ${artist}  ←  ${row.trackName} / ${row.artistName} / ${row.releaseDate.slice(0, 4)} / ${row.country}` : `  ✗ ${title} - ${artist}`);
    if (!row || seen.has(row.trackId)) { missing++; continue; }
    seen.add(row.trackId);
    const names = [...new Map([title, ...aliases, row.trackName.replace(/\s*[([].*?[)\]]/g, "").trim()].filter((a) => norm(a)).map((a) => [norm(a), a])).entries()];
    list.push(`| ${order + 1} | [${title}](${row.trackViewUrl}) | ${artist} | ${row.releaseDate.slice(0, 4)} | ${names.map(([, alias]) => alias).join(", ")} |`);
    out.push(`INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (${[row.trackId, row.trackName, title, norm(title), row.artistName, artist, row.artistId, row.collectionName, row.primaryGenreName, set.category, Number(row.releaseDate.slice(0, 4)), row.previewUrl, row.artworkUrl100, row.trackViewUrl, row.country].map(q).join(", ")});
SET @song_id = LAST_INSERT_ID();
INSERT INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) VALUES ${names.map(([key, alias]) => `(@song_id, ${q(alias)}, ${q(key)})`).join(", ")};
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, ${order++}, 0);`);
  }
}
writeFileSync("db/seed-sets.sql", out.join("\n") + "\n");
console.log(`\n곡 ${seen.size}개, 못 찾은 곡 ${missing}개`);

// 이미 있는 곡은 그 행을 쓰고 정답도 그대로 둔다. 새로 넣은 곡에만 정답을 단다.
const more = [`-- 20241476-김도훈-(2026-12-18)
-- 다섯 번째부터의 기본 세트. scripts/default-sets.mjs 가 만든 파일이라 직접 고치지 않는다.
-- seed-sets.sql 다음에 넣는다. 이미 쓰고 있는 DB 에도 그대로 넣을 수 있다(기존 세트와 곡은 바꾸지 않는다).
-- 중간에 실패하면 반만 들어가지 않게 한 트랜잭션으로 넣는다. 두 번 넣으면 첫 세트에서 막힌다.
USE eumjal;
START TRANSACTION;

SET @owner = (SELECT id FROM users WHERE login_id = 'eumjal');
`];
const report = [];
for (const set of MORE_SETS) {
  more.push(`\n-- ${set.title}\nINSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES (${q(set.code)}, @owner, ${q(set.title)}, ${q(set.description)}, TRUE);\nSET @set_id = LAST_INSERT_ID();`);
  for (const tag of set.tags) more.push(`INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, ${q(tag)});`);
  console.log(`\n${set.title}`);
  list.push(`\n## ${set.title}\n\n${set.description}\n\n| | 노래 | 가수 | 해 | 정답으로 치는 말 |\n|---|---|---|---|---|`);
  const used = new Set();
  let order = 0;
  for (const song of set.songs) {
    const { row, why } = await findOriginal(song, set.countries ?? ["US", "JP"]);
    const [title, artist, , aliases] = song;
    console.log(row ? `  ${title} - ${artist}  ←  ${row.trackName} / ${row.artistName} / ${row.collectionName} / ${row.releaseDate.slice(0, 4)} / ${row.country}` : `  ✗ ${title} - ${artist}: ${why}`);
    if (!row || used.has(row.trackId)) { report.push(`${set.title}: ${title} - ${artist}: ${why ?? "같은 곡 두 번"}`); continue; }
    used.add(row.trackId);
    const names = [...new Map([title, ...aliases, row.trackName.replace(/\s*[([].*?[)\]]/g, "").trim()].filter((a) => norm(a)).map((a) => [norm(a), a])).entries()];
    list.push(`| ${order + 1} | [${title}](${row.trackViewUrl}) | ${artist} | ${row.releaseDate.slice(0, 4)} | ${names.map(([, alias]) => alias).join(", ")} |`);
    more.push(`INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (${[row.trackId, row.trackName, title, norm(title), row.artistName, artist, row.artistId, row.collectionName, row.primaryGenreName, set.category, Number(row.releaseDate.slice(0, 4)), row.previewUrl, row.artworkUrl100, row.trackViewUrl, row.country].map(q).join(", ")})
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (${names.map(([key, alias], i) => (i ? `SELECT @song_id, ${q(alias)}, ${q(key)}` : `SELECT @song_id AS song_id, ${q(alias)} AS alias, ${q(key)} AS normalized`)).join(" UNION ALL ")}) AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, ${order++}, 0);`);
  }
  console.log(`  → ${order}곡`);
}
writeFileSync("db/seed-sets-more.sql", more.join("\n") + "\nCOMMIT;\n");
writeFileSync("docs/default-sets.md", list.join("\n") + "\n");
writeFileSync(".run/itunes/more-missing.txt", report.join("\n") + "\n");
console.log(`\n못 넣은 곡 ${report.length}개 (.run/itunes/more-missing.txt)`);
