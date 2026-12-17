# 20241476-김도훈-(2026-12-17)
"""화면 시안 HTML 두 개를 만든다. 실행: python3 docs/design/src/build_mockups.py (Pillow 필요)

캐릭터 PNG는 작게 줄여 base64로 넣으므로 결과 HTML은 파일 하나로 열린다.
"""
import base64
import io
import math
from pathlib import Path

from PIL import Image

SRC = Path(__file__).resolve().parent
OUT = SRC.parent
CHARS = ["cassette", "lp", "keys", "headphones", "speaker", "note", "tambourine", "drum", "boombox", "mallang"]
ART = "https://is1-ssl.mzstatic.com/image/thumb/"
# (한글 제목, 원래 제목, 가수, 발매 연도, 표지)
SONGS = {
    "bam": ("밤편지", "Through the Night", "아이유", 2017, "Music123/v4/94/ec/24/94ec2442-5add-d1ca-5eba-37f1298abfbc/cover_KM0005225_1.jpg"),
    "bom": ("봄날", "Spring Day", "방탄소년단", 2017, "Music116/v4/ce/fb/eb/cefbebd4-d53b-8d6c-33cf-2ee55408bd79/8804775077494_Cover.jpg"),
    "haru": ("하루하루", "Haru Haru", "빅뱅", 2008, "Music114/v4/b9/9e/94/b99e9493-030c-5f73-b5c8-e69de5b04a6d/edit_3rd.jpg"),
    "akmu": ("200%", "200%", "악뮤", 2014, "Music124/v4/0d/fc/aa/0dfcaa7f-c686-e945-85e1-73aece780869/AKMU-PLAY_DS_cover.jpg"),
    "yang": ("밤양갱", "Bam Yang Gang", "비비", 2024, "Music116/v4/ba/31/d6/ba31d644-bb34-1e4c-5600-c403b83159ef/cover_KM0019491_1.png"),
    "ditto": ("Ditto", "Ditto", "뉴진스", 2022, "Music112/v4/f6/29/42/f629426e-92fe-535c-cbe4-76e70850819b/196922287107_Cover.jpg"),
    "dive": ("LOVE DIVE", "LOVE DIVE", "아이브", 2022, "Music112/v4/67/f8/16/67f8164a-bfc2-f29b-e241-800426a968ef/cover_KM0015013_1.jpg"),
    "beot": ("벚꽃 엔딩", "Cherry Blossom Ending", "버스커 버스커", 2012, "Music115/v4/43/d8/6f/43d86fe5-632a-8226-be7c-7b5dee99a461/08809309174588_Cover.jpg"),
    "event": ("사건의 지평선", "Event Horizon", "윤하", 2022, "Music122/v4/43/cd/c8/43cdc862-d91b-de64-9d21-e6f6a16fbf61/cover_KM0014976_1.jpg"),
    "good": ("좋은 날", "Good Day", "아이유", 2010, "Music125/v4/6d/2e/c9/6d2ec954-d8d8-b26a-1a8f-def6026815c5/mzi.orccormf.jpg"),
    "eight": ("에잇", "eight (feat. SUGA)", "아이유", 2020, "Music125/v4/6b/65/4d/6b654d71-ed85-c6c4-8fe2-ef3d8e9f2ee0/cover_-.jpg"),
    "day6": ("예뻤어", "You Were Beautiful", "DAY6", 2017, "Music116/v4/b2/11/b3/b211b378-5de3-46e4-2344-c5eda8bc8276/738676856637_Cover.jpg"),
    "snow": ("첫눈처럼 너에게 가겠다", "I Will Go To You Like the First Snow", "에일리", 2017, "Music115/v4/3f/3d/d0/3f3dd00d-4bd1-8e71-1300-9387c7a319d3/8809534461859_Cover.jpg"),
    "wins": ("Love wins all", "Love wins all", "아이유", 2024, "Music126/v4/e3/56/1e/e3561eb5-de12-790d-569b-53fa22e6b491/cover_KM0019422_1.jpg"),
    "paul": ("모든 날, 모든 순간", "Every Day, Every Moment", "폴킴", 2018, "Music115/v4/fb/45/a5/fb45a5f3-e172-f3c7-05df-733d16c8fc31/OST3_A_Fin.jpg"),
}
NORAE = ["bom", "bam", "haru", "beot"]
BALLAD = ["snow", "paul", "bam", "event"]
IDOL = ["ditto", "dive", "akmu", "bom"]
MT = ["beot", "akmu", "day6", "haru"]


def cover(key, cls=""):
    return f'<img class="{cls}" src="{ART}{SONGS[key][4]}/300x300bb.jpg" alt="">'


def mosaic(keys, cls="", style=""):
    return f'<span class="mos {cls}" style="{style}">{"".join(cover(k) for k in keys)}</span>'


def av(char, size=""):
    return f'<span class="av ch {size} c-{char}"></span>'


def char_css():
    rules = []
    for name in CHARS:
        buf = io.BytesIO()
        Image.open(OUT / "characters" / f"{name}.png").convert("RGB").resize((192, 192), Image.LANCZOS).save(buf, "PNG", optimize=True)
        rules.append(f".c-{name}{{background-image:url(data:image/png;base64,{base64.b64encode(buf.getvalue()).decode()})}}")
    return "\n".join(rules)


def page(title, head, body, css_files):
    css = "\n".join((SRC / f).read_text(encoding="utf-8") for f in css_files)
    return f"""<!-- 20241476-김도훈-(2026-12-17) -->
<!DOCTYPE html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title}</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/static/pretendard.min.css">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Do+Hyeon&display=swap">
<style>
{css}
{char_css()}
</style></head><body>
{head}
{body}
</body></html>
"""


def cell(no, title, why, inner, cls="", frame=True):
    if frame:
        inner = f'<div class="phone"><div class="scr {cls}"><div class="sb"><b>9:41</b><span>▂▄▆ ◔ ▮</span></div>{inner}</div></div>'
    return f'<div class="cell" id="s{no}">{inner}<h3><i>{no}</i>{title}</h3><p class="why">{why}</p></div>'


def group(title, desc, cells):
    return f'<div class="group"><h2>{title}</h2><p>{desc}</p></div><div class="wall">{"".join(cells)}</div>'


def top(title, right=""):
    return f'<div class="topbar"><span class="back">‹</span><b>{title}</b>{right}</div>'


def field(label, value, hint="", cls="", msg=""):
    return f'<div class="field"><label>{label}<em>{hint}</em></label><div class="input {cls}">{value}</div>{msg}</div>'


def songrow(key, sub, right, lead=""):
    title, _, artist, year, _ = SONGS[key]
    return f'<div class="songrow">{lead}{cover(key)}<div><b>{title}</b><span>{sub or f"{artist} · {year}"}</span></div>{right}</div>'


def steps(on):
    return '<div class="steps">' + "".join(f'<span class="{"on" if s == on else ""}">{s}초</span>' for s in (1, 2, 4)) + "</div>"


def progress(done, total, score, segs=10):
    now = "".join('<i class="d"></i>' if i < done - 1 else '<i class="now"></i>' if i == done - 1 else "<i></i>" for i in range(segs))
    return f'<div class="prog"><span>{done}<small>/{total}</small></span><div class="segs">{now}</div><b>{score}점</b></div>'


def mystery(key):
    return f'<div class="ring"><div class="mystery">{cover(key, "blur")}<span class="qm">?</span></div></div>'


def wave():
    bars = []
    for i in range(60):
        h = 26 + 60 * abs(math.sin(i * .55) * math.cos(i * .17)) + (i % 3) * 4
        bars.append(f'<i class="{"on" if 24 <= i < 26 else ""}" style="height:{h:.0f}%"></i>')
    return f'<div class="wave">{"".join(bars)}<span class="knob" style="left:calc(40% - 20px)"></span></div>'


# ---------- 사용자 화면 ----------

def home():
    return f"""
 <div class="brandrow sp"><span class="logo">음잘알</span><span class="pill">로그인</span></div>
 <h1 class="hero">1초 듣고<br>맞혀 봐</h1>
 <div class="codein"><div><small>친구가 준 방 코드</small><b>K7Q2</b></div><span class="btn blue small">들어가기</span></div>
 <div class="two">
  <div class="door yellow"><span class="stack">{av("boombox","s")}{av("mallang","s")}{av("lp","s")}</span><b>봇이랑 한 판</b><span class="d">친구 없어도 바로 시작</span></div>
  <div class="door"><span class="stack">{av("headphones","s")}</span><b>혼자 연습</b><span class="d">내 속도로 한 곡씩</span></div>
 </div>
 <div class="sec"><b>지금 많이 하는 세트</b><span>모두 보기</span></div>
 <div class="hrow">
  <div class="sc yellow">{mosaic(NORAE,"big")}<b>그 시절 노래방 띵곡</b></div>
  <div class="sc pink">{mosaic(IDOL,"big")}<b>4세대 걸그룹 대전</b></div>
  <div class="sc blue">{mosaic(BALLAD,"big")}<b>겨울엔 발라드</b></div>
 </div>
 <div class="btn blue push">방 만들기</div>"""


def login():
    return f"""
 {top("로그인")}
 <div style="display:flex;justify-content:center;margin:26px 0 6px">{av("cassette","xl")}</div>
 <h1 class="ttl" style="font-size:32px">또 왔네</h1>
 {field("아이디", "junseo99")}
 {field("비밀번호", "••••••••", cls="bad", msg='<p class="msgline err">아이디나 비밀번호가 달라요</p>')}
 <div class="btn blue" style="margin-top:22px">로그인</div>
 <p class="ctr" style="margin-top:18px;font-size:14px">처음이면 <span class="link">회원가입</span></p>
 <p class="fine push">친구 방에는 로그인 없이 들어갈 수 있어요.<br>로그인하면 전적과 내 세트가 남아요.</p>"""


def signup():
    return f"""
 {top("회원가입")}
 <div class="me" style="margin:6px 0 0;padding:0">{av("drum","xl")}
  <div class="mefield"><label>닉네임</label><div class="input">준서<i></i></div><span class="swap">캐릭터 바꾸기 ↻</span></div></div>
 {field("아이디", "junseo99", "영문 소문자·숫자 4~20자", msg='<p class="msgline ok">쓸 수 있는 아이디예요</p>')}
 {field("비밀번호", "••••••••••", "8자 이상")}
 {field("비밀번호 한 번 더", "•••••••", cls="bad", msg='<p class="msgline err">위에 쓴 비밀번호와 달라요</p>')}
 <div class="btn off push">가입하기</div>
 <p class="fine">비밀번호는 암호화해서 저장하고, 이메일은 받지 않아요.</p>"""


def set_detail():
    ranks = [("1", "tambourine", "민지", "11,840", ""), ("2", "cassette", "현우", "11,260", ""), ("3", "headphones", "서연", "10,900", "")]
    rows = "".join(f'<div class="rank {c}"><span class="no">{n}</span>{av(ch,"s")}<b>{nm}</b><span class="pt">{p}</span></div>' for n, ch, nm, p, c in ranks)
    return f"""
 {top("", '<span class="share">링크 보내기</span>')}
 <div class="setbig">{mosaic(NORAE)}<div><h1>그 시절 노래방 띵곡</h1><div class="by" style="margin-top:8px">{av("tambourine","t")}민지 · 30곡</div><div class="by" style="margin-top:4px;color:var(--mut)">1.2천 판 했어요</div></div></div>
 <p class="lead" style="margin-top:12px">2000년대 후반부터 2010년대까지, 노래방에서 꼭 부르던 노래만 모았어요.</p>
 <div class="acts"><span class="on">♥ 248</span><span>복사해서 고치기</span><span>신고</span></div>
 <div class="sec"><b>난이도</b><span>1초 정답률로 계산</span></div>
 <div class="bars"><i style="width:43%;background:#8fe3bd">쉬움 13</i><i style="width:37%;background:var(--yel)">보통 11</i><i style="width:20%;background:var(--red)">어려움 6</i></div>
 <div class="sec"><b>혼자 연습 순위</b><span>10곡 최고 점수</span></div>
 {rows}
 <div class="rank me"><span class="no" style="width:24px">14</span>{av("drum","s")}<b>나</b><span class="pt">7,730</span></div>
 <div class="row2 end" style="padding-top:12px"><div class="btn ghost">혼자 연습</div><div class="btn blue">방 만들기</div></div>"""


def room_make():
    return f"""
 {top("방 만들기")}
 <div class="setcard">{mosaic(NORAE)}<div><b class="st">그 시절 노래방 띵곡</b><span class="sm">30곡 들어 있음</span><span class="chg">세트 바꾸기</span></div></div>
 <div class="opt"><b>몇 곡 할까</b><div class="seg"><span>5곡<small>약 3분</small></span><span class="on">10곡<small>약 6분</small></span><span>20곡<small>약 12분</small></span><span>30곡<small>약 18분</small></span></div></div>
 <div class="opt"><b>들려주는 길이</b><div class="seg"><span class="on">1초 → 2초 → 4초<small>못 맞히면 더 길게</small></span><span>1초만<small>고수용</small></span></div></div>
 <div class="opt"><b>답하는 방법</b><div class="seg"><span class="on">직접 쓰기<small>제목만 맞으면 정답</small></span><span>4개 중 고르기<small>쉬운 모드</small></span></div></div>
 <div class="tg"><div><b>틀린 답 같이 보기</b><span>끄면 누가 뭘 썼는지 안 보여요</span></div><span class="sw"></span></div>
 <div class="addbot" style="margin-top:16px"><span class="stack">{av("boombox","t")}{av("mallang","t")}</span>봇 2명 · 보통<span class="link" style="margin-left:auto">바꾸기</span></div>
 <div class="btn blue push">방 열기</div>"""


def bot_sheet():
    bots = [("boombox", "허세왕", "빨리 치고 자주 틀려요. “이거 모르면 간첩ㅋ”", 1), ("mallang", "소심이", "늦지만 4초에선 거의 맞혀요. “…이거 아닐까요?”", 1),
            ("lp", "발라드 장인", "발라드만 나오면 강해요. “아 이 감성 뭔지 알지”", 0), ("speaker", "아이돌 고인물", "K-Pop만 빨라요. “이건 내 장르 아님”", 0)]
    rows = "".join(f'<div class="bot {"in" if i else ""}">{av(c)}<div><b>{n}</b><p>{d}</p></div><span class="plus">{"빼기" if i else "넣기"}</span></div>' for c, n, d, i in bots)
    return f"""
 <div class="dim">{top("대기실")}</div>
 <div class="sheet"><i class="grab"></i><h2>봇 넣기</h2><p class="sub">3명까지 넣을 수 있어요. 지금 2명.</p>
 {rows}
 <div class="opt"><b>봇 실력</b><div class="seg"><span>쉬움</span><span class="on">보통</span><span>어려움</span></div></div>
 <div class="btn yellow" style="margin-top:18px">다 골랐어</div></div>"""


def round_kbd():
    return f"""
 {progress(7, 10, "3,240")}
 <div class="mini-stage">{mystery("bam")}<div><div class="t">0:06</div>{steps(2)}</div></div>
 <div class="feed"><div class="msg">{av("headphones","m")}<div><small>서연</small><p class="bub wrong">좋은 날</p></div></div>
 <div class="sys">{av("tambourine","m")} <b>민지</b> 정답! <em>+1,180</em></div></div>
 <div class="ibar">{av("drum","m")}<span class="ph" style="color:var(--ink);font-size:16px">밤편<span style="color:var(--blue)">|</span></span><span class="go">↑</span></div>
 <div class="kbd">휴대폰 키보드 자리</div>"""


def round_choice():
    return f"""
 {progress(3, 10, "1,960")}
 <div class="stage">{mystery("event")}<span class="clock">0:05</span></div>
 {steps(2)}
 <div class="feed"><div class="msg">{av("speaker","m")}<div><small>아이돌 고인물</small><p class="bub">이건 내 장르 아님</p></div></div></div>
 <div class="quiz4"><span>오르트구름</span><span class="x">혜성</span><span>사건의 지평선</span><span>비밀번호 486</span></div>
 <p class="fine">한 단계에 한 번만 고를 수 있어요</p>"""


def solo_play():
    return f"""
 {progress(4, 10, "2,380")}
 <div class="stage">{mystery("yang")}<span class="clock" style="background:var(--yel);color:var(--ink)">2초</span></div>
 {steps(2)}
 <div class="row2" style="margin:8px 0 0"><div class="btn yellow small">▶ 다시 듣기</div><div class="btn ghost small">4초로 넘기기</div></div>
 <div class="sec" style="margin-top:20px"><b>내가 쓴 답</b><span>이 단계 2번 남음</span></div>
 <div class="alias" style="margin-top:0"><span style="background:#ffe3df;text-decoration:line-through">밤편지</span></div>
 <p class="gave push">모르겠어, 정답 보기</p>
 <div class="ibar">{av("drum","m")}<span class="ph">제목만 쳐도 돼요</span><span class="go">↑</span></div>"""


def solo_result():
    rows = songrow("bom", "방탄소년단 · 1초에 정답", '<span class="rank" style="border:0;padding:0"><span class="pt">+1,140</span></span>') \
        + songrow("yang", "비비 · 4초에 정답", '<span class="rank" style="border:0;padding:0"><span class="pt">+310</span></span>') \
        + songrow("event", '<span class="warn">못 맞힘</span> · 윤하', '<span class="pill">듣기</span>') \
        + songrow("day6", "DAY6 · 2초에 정답", '<span class="rank" style="border:0;padding:0"><span class="pt">+700</span></span>')
    return f"""
 {top("혼자 연습 결과")}
 <p class="ctr" style="font-weight:700;font-size:14px">그 시절 노래방 띵곡 · 10곡</p>
 <div class="score">7,730</div>
 <p class="ctr" style="margin-top:8px"><span class="tag" style="background:var(--yel);border:2px solid var(--ink);border-radius:9px;font-weight:800;font-size:13px;padding:4px 10px">내 최고 점수! 14위</span></p>
 <div class="stat3"><div><b>8</b><span>맞힌 곡</span></div><div><b>6</b><span>1초 정답</span></div><div><b>+34</b><span>실력 점수</span></div></div>
 <div class="sec"><b>곡별 결과</b><span>10곡 모두 보기</span></div>
 {rows}
 <div class="row2 end" style="padding-top:12px"><div class="btn ghost">이 세트로 방 열기</div><div class="btn blue">다시 하기</div></div>"""


def set_edit():
    rows = songrow("beot", "0:12부터 · 정답 3개", '<span class="pill">고치기</span>', '<span class="drag">≡</span>') \
        + songrow("akmu", "0:04부터 · 정답 4개", '<span class="pill">고치기</span>', '<span class="drag">≡</span>') \
        + songrow("day6", '<span class="warn">한글 정답이 없어요</span>', '<span class="pill y">넣기</span>', '<span class="drag">≡</span>') \
        + songrow("haru", "0:00부터 · 정답 2개", '<span class="pill">고치기</span>', '<span class="drag">≡</span>')
    return f"""
 {top("내 세트 만들기", '<span class="sm">저장됨</span>')}
 <div class="setbig">{mosaic(MT, style="width:84px;height:84px")}<div style="flex:1"><div class="input" style="font-size:17px">우리 과 MT 노래</div><span class="sm">표지는 앞 4곡으로 자동</span></div></div>
 <div class="chips" style="justify-content:flex-start;margin-top:12px"><span>#2010년대 ×</span><span>#떼창 ×</span><span style="border-style:dashed">+ 태그</span></div>
 <div class="tg"><div><b>모두에게 공개</b><span>끄면 링크를 받은 친구만 할 수 있어요</span></div><span class="sw no"></span></div>
 <div class="sec"><b>담은 노래</b><span>12곡 · 5곡부터 할 수 있어요</span></div>
 {rows}
 <div class="addbot" style="justify-content:center">+ 노래 찾아서 담기</div>
 <div class="row2 end"><div class="btn ghost">친구에게 보내기</div><div class="btn blue">방 만들기</div></div>"""


def song_search():
    rows = songrow("good", "", '<span class="pill k">담음 ✓</span>') + songrow("bam", "", '<span class="pill y">담기</span>') \
        + songrow("eight", "", '<span class="pill y">담기</span>') + songrow("wins", "", '<span class="pill y">담기</span>')
    return f"""
 {top("노래 찾기", '<span class="sm">12곡 담음</span>')}
 <div class="ibar"><span class="ph" style="color:var(--ink);padding-left:8px;font-size:16px">아이유</span><span class="go">⌕</span></div>
 <p class="fine" style="text-align:left;margin:10px 0 4px">표지를 누르면 미리 들을 수 있어요.</p>
 {rows}
 <div class="addbot" style="display:block;font-weight:600;line-height:1.5;margin-top:16px"><b>찾는 노래가 없나요?</b><br>영어 제목으로도 찾아보세요. 밤편지는 Through the Night로 나와요. Apple Music에 없는 노래는 담을 수 없어요.</div>
 <div class="btn blue push">다 담았어</div>"""


def song_edit():
    return f"""
 <div class="dim">{top("내 세트 만들기")}</div>
 <div class="sheet"><i class="grab"></i>
 <div class="songrow" style="border:0;padding:0">{cover("day6")}<div><b style="font-size:17px">You Were Beautiful</b><span>DAY6 · 2017</span></div></div>
 <div class="sec"><b>어디부터 들려줄까</b><span>0:12부터</span></div>
 {wave()}
 <div class="ticks"><span>0:00</span><span>미리듣기 30초 안에서 골라요</span><span>0:30</span></div>
 <div class="seg" style="margin-top:12px"><span class="on">▶ 1초</span><span>▶ 2초</span><span>▶ 4초</span></div>
 <div class="sec"><b>정답으로 인정할 제목</b><span>띄어쓰기·대소문자 무시</span></div>
 <div class="alias" style="margin-top:0"><span>예뻤어 ×</span><span>You Were Beautiful ×</span><span class="a">+ 추가</span></div>
 <p class="msgline ok">화면에는 “예뻤어”로 보여요</p>
 <div class="row2" style="margin-top:18px"><div class="btn ghost">빼기</div><div class="btn blue">저장</div></div></div>"""


def my_page():
    def hist(keys, t, sub, rk, small):
        return f'<div class="hist">{mosaic(keys)}<div><b>{t}</b><span>{sub}</span></div><span class="rk">{rk}<small>{small}</small></span></div>'
    return f"""
 {top("내 정보", '<span class="sm">설정</span>')}
 <div class="prof">{av("drum","xl")}<div><h1>준서</h1><span class="sm">@junseo99</span><br><span class="link">닉네임·캐릭터 바꾸기</span></div></div>
 <div class="skill"><div><small>실력 점수</small><b>1,284</b><small>최근 10판 +62</small></div>
 <svg viewBox="0 0 150 48" preserveAspectRatio="none"><polyline points="2,40 18,36 34,38 50,28 66,30 82,20 98,24 114,14 130,16 148,6" fill="none" stroke="#ffd43b" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"/></svg></div>
 <div class="stat3"><div><b>47판</b><span>1등 12번</span></div><div><b>68%</b><span>맞힌 비율</span></div><div><b>0.8초</b><span>가장 빠른 정답</span></div></div>
 <div class="sec"><b>몇 초에 맞혔나</b><span>맞힌 320곡</span></div>
 <div class="bars"><i style="width:38%;background:#8fe3bd">1초 38%</i><i style="width:36%;background:var(--yel)">2초 36%</i><i style="width:26%;background:var(--pink)">4초 26%</i></div>
 <div class="tabs" style="margin:16px 0 2px"><span class="on">지난 판</span><span>내 세트 3</span><span>좋아요</span></div>
 {hist(NORAE, "그 시절 노래방 띵곡", "오늘 · 민지, 서연, 현우와", "2등", "21,400점")}
 {hist(BALLAD, "겨울엔 발라드", "어제 · 혼자 연습", "8곡", "10곡 중")}
 {hist(MT, "우리 과 MT 노래", "12월 14일 · 7명", "1등", "9,320점")}
 """


def reconnect():
    return f"""
 {progress(7, 10, "3,240")}
 <div class="stage">{mystery("bam")}</div>{steps(1)}
 <div class="veil"><div class="dlg">{av("headphones","xl")}<h2>다시 연결하는 중</h2><p>자리와 점수는 그대로 있어요.<br>돌아오면 다음 곡부터 같이 들어요.</p><div class="btn yellow">지금 다시 연결</div></div></div>"""


def no_room():
    return f"""
 <div class="brandrow"><span class="logo">음잘알</span></div>
 <div style="margin:auto 0;display:flex;flex-direction:column;align-items:center;text-align:center">
 {av("mallang","xl")}<h1 class="ttl" style="margin-top:20px">이 방은 끝났어요</h1>
 <p class="lead"><b>K7Q2</b> 방을 찾을 수 없어요.<br>코드를 다시 보거나, 친구에게 새 링크를 받아 주세요.</p></div>
 <div class="codein" style="margin-bottom:16px"><div><small>방 코드 다시 쓰기</small><b>&nbsp;</b></div><span class="btn blue small">들어가기</span></div>
 <div class="btn ghost">새 방 만들기</div>"""


def result_card():
    rows = "".join(f'<div class="rank"{s}><span class="no">{n}</span>{av(c,"s")}<b>{nm}</b><span class="pt">{p}</span></div>' for n, c, nm, p, s in
                   [(1, "tambourine", "민지", "24,120", ""), (2, "drum", "준서", "21,400", ""), (3, "boombox", "허세왕 (봇)", "18,060", ' style="border:0"')])
    return f"""<div class="card-out"><div class="top"><span class="logo" style="background:#fff">음잘알</span><span>2026.12.17</span></div>
 <h2>오늘의 음잘알은<br>민지</h2><p style="font-size:14px;font-weight:700">그 시절 노래방 띵곡 · 30곡</p>
 <div class="in">{rows}</div>
 <div class="best">{cover("bam")}<span>오늘의 명장면<br><b style="font-size:16px">민지, 밤편지를 0.8초 만에</b></span></div>
 <p class="url">music-quiz-battle.kdhoon.me</p></div>"""


def kakao():
    return f"""<div class="kt"><div class="og"><div class="ogi">{mosaic(NORAE)}<b>1초 듣고<br>맞혀 봐</b><span class="stack" style="position:absolute;right:10px;bottom:8px">{av("tambourine","t r")}{av("headphones","t r")}{av("cassette","t r")}</span></div>
 <div class="ogt"><b>민지가 같이 하재요</b>그 시절 노래방 띵곡 · 30곡<br>지금 4명이 기다리는 중<br><span>music-quiz-battle.kdhoon.me</span></div></div></div>"""


def user_page():
    head = """<div class="page-h"><h1><span>음잘알</span>추가 화면 시안 · 사용자</h1>
<p>C안 v2의 01~07번에 이어지는 화면입니다. 색, 글꼴, 테두리, 캐릭터는 C안 v2의 CSS를 그대로 가져와 썼습니다. 번호는 docs/design/design-spec.md 의 화면 번호와 같습니다.</p></div>"""
    body = group("시작과 계정", "들어와서 바로 놀 수 있고, 기록을 남기고 싶을 때만 가입한다.", [
        cell("08", "첫 화면", "방 코드 입력이 맨 위. 친구가 없으면 봇이랑 한 판, 천천히 해 보고 싶으면 혼자 연습으로 한 번에 간다.", home()),
        cell("09", "로그인", "아이디와 비밀번호 중 무엇이 틀렸는지는 알려 주지 않는다.", login()),
        cell("10", "회원가입", "닉네임과 캐릭터를 먼저 고르고, 안 맞는 칸은 그 칸 아래에서 바로 알려 준다.", signup()),
    ]) + group("세트와 방", "07 세트 고르기에서 이어진다.", [
        cell("11", "세트 상세", "담긴 노래 제목은 보여 주지 않는다. 보이면 시작하기 전에 정답을 알게 된다.", set_detail()),
        cell("12", "방 만들기", "바꾸지 않으면 기본값으로 바로 열린다. 곡 수 옆에 걸리는 시간을 같이 적었다.", room_make()),
        cell("13", "봇 넣기", "대기실에서 올라오는 시트. 실력 대신 말투와 버릇으로 고르게 한다.", bot_sheet(), "s-pick"),
    ]) + group("게임 중", "04 라운드 진행의 변형과 혼자 연습.", [
        cell("14", "라운드 · 키보드 올라옴", "키보드가 화면 절반을 가리므로 링을 작게 접어 왼쪽 위로 옮긴다. 시간, 단계, 입력창은 늘 보인다.", round_kbd(), "s-kbd"),
        cell("15", "라운드 · 쉬운 모드", "입력창 자리에 보기 4개. 고른 보기가 틀리면 지워지고 다음 단계에서 다시 고른다.", round_choice()),
        cell("16", "혼자 연습", "시간이 지나도 끊기지 않는다. 링은 빠르기 보너스가 남은 시간이고, 다 닳으면 보너스만 0점이 된다.", solo_play()),
        cell("17", "혼자 연습 결과", "점수를 크게, 틀린 곡은 바로 들어 볼 수 있게.", solo_result()),
    ]) + group("세트 만들기", "회원만. 저장은 자동으로 된다.", [
        cell("18", "내 세트 만들기", "한글 정답이 빠진 곡은 목록에서 바로 보이게 한다. 정답 개수가 적으면 맞혀도 오답이 되기 때문이다.", set_edit()),
        cell("19", "노래 찾기", "iTunes 검색 결과. 한국 노래가 영어 제목으로 나오는 점을 미리 알려 준다.", song_search()),
        cell("20", "들려줄 곳과 정답", "미리듣기 30초의 파형에서 시작 지점을 끌어 고르고, 1·2·4초로 들어 본다.", song_edit(), "s-pick"),
    ]) + group("기록과 안내", "", [
        cell("21", "내 정보", "실력 점수와 지난 판. 이긴 기록만 모으지 않고 혼자 연습도 같은 목록에 둔다.", my_page()),
        cell("22", "다시 연결하는 중", "끊겨도 자리와 점수가 남는다는 것을 먼저 말한다.", reconnect()),
        cell("23", "없는 방", "막다른 화면이 되지 않게 코드 다시 쓰기와 새 방 만들기를 둔다.", no_room()),
    ]) + group("밖으로 나가는 그림", "단톡방에 올라가는 것들.", [
        cell("24", "결과 카드", "06 결과의 ‘결과 카드 공유’로 저장되는 이미지.", result_card(), frame=False),
        cell("25", "링크 미리보기", "카톡에 방 링크를 붙였을 때 뜨는 카드. JSP가 og 태그로 만든다.", kakao(), frame=False),
    ])
    return page("음잘알 추가 화면 시안 · 사용자", head, body, ["sticker.css", "extra.css"])


# ---------- 관리자 화면(JSP) ----------

MENU = ["현황", "곡", "세트", "신고", "봇", "회원"]


def admin(no, title, why, on, main):
    items = "".join(f'<a class="{"on" if m == on else ""}">{m}{"<em>3</em>" if m == "신고" else ""}</a>' for m in MENU)
    side = f'<nav class="side"><span class="logo">음잘알</span>{items}<div class="who2">김도훈 · 관리자<br>로그아웃</div></nav>'
    return f'<div class="adm" id="a{no}">{side}<main class="main">{main}</main></div>{caption(no, title, why)}'


def caption(no, title, why):
    return f'<div class="adcap"><h3><i>A{no}</i>{title}</h3><p>{why}</p></div>'


def mh(title, right=""):
    return f'<div class="mh"><h1>{title}</h1>{right}</div>'


def song_td(key):
    t, o, a, y, _ = SONGS[key]
    return f'<td style="width:56px">{cover(key)}</td><td><b>{t}</b><span class="sub">{o if o != t else "원래 제목 같음"}</span></td><td>{a}<span class="sub">{y}</span></td>'


def table(heads, rows):
    ths = "".join(f'<th class="{"n" if h.startswith(">") else ""}">{h.lstrip(">")}</th>' for h in heads)
    return f"<table><thead><tr>{ths}</tr></thead><tbody>{''.join(f'<tr>{r}</tr>' for r in rows)}</tbody></table>"


def pct(v, good=False):
    return f'<td class="n"><span class="pct {"g" if good else ""}"><i style="width:{v * 1.2:.0f}px"></i>{v}%</span></td>'


def adm_login():
    return f"""<div class="adm" id="a1" style="min-height:460px;display:grid;place-items:center"><div class="form" style="width:340px">
 <span class="logo">음잘알</span><h1 style="font-family:'Do Hyeon';font-weight:400;font-size:30px;margin-top:16px">관리자 로그인</h1>
 <label>아이디</label><div class="inp">admin</div><label>비밀번호</label><div class="inp">••••••••</div>
 <div class="btn blue" style="margin-top:20px">로그인</div><p class="tip">관리자 권한이 있는 계정만 들어올 수 있습니다.</p></div></div>""" + caption(1, "관리자 로그인", "회원과 같은 users 표를 쓰고 role이 ADMIN인 계정만 통과한다.")


def adm_dash():
    hard = [("event", 12), ("day6", 18), ("paul", 22), ("haru", 27)]
    easy = [("bom", 88), ("ditto", 84), ("beot", 81), ("akmu", 76)]
    rows = lambda xs, g: [f'<td style="width:56px">{cover(k)}</td><td><b>{SONGS[k][0]}</b><span class="sub">{SONGS[k][2]}</span></td>{pct(v, g)}' for k, v in xs]
    return admin(2, "현황", "들어오면 처음 보는 화면. 처리할 신고와 한글 정답이 빠진 곡이 숫자로 먼저 보인다.", "현황", mh("현황", '<span class="sm">12월 17일 기준</span>') + f"""
 <div class="kp"><div><span>오늘 열린 방</span><b>18</b><small>어제 11</small></div><div><span>오늘 한 판</span><b>43</b><small>혼자 연습 25 포함</small></div><div><span>처리할 신고</span><b>3</b><small>가장 오래된 것 2일 전</small></div><div><span>한글 정답 없는 곡</span><b>7</b><small>전체 112곡 중</small></div></div>
 <div class="cols"><div><h2>1초에 잘 못 맞히는 곡</h2>{table(["", "곡", ">1초 정답률"], rows(hard, False))}</div><div><h2>1초면 다 맞히는 곡</h2>{table(["", "곡", ">1초 정답률"], rows(easy, True))}</div></div>""")


def adm_songs():
    g, y, n = '<span class="tag g">사용</span>', '<span class="tag y">한글 정답 없음</span>', '<span class="tag n">꺼짐</span>'
    data = [("bam", 2, 61, "보통", g), ("beot", 3, 81, "쉬움", g), ("day6", 1, 18, "어려움", y), ("ditto", 3, 84, "쉬움", g), ("snow", 5, 44, "보통", g), ("haru", 2, 27, "어려움", n)]
    rows = [f'{song_td(k)}<td class="n">{a}</td>{pct(p, p >= 70)}<td>{d}</td><td>{s}</td><td><span class="link">고치기</span></td>' for k, a, p, d, s in data]
    return admin(3, "곡 목록", "제목은 한글로, 원래 제목은 아래에. 미리듣기가 사라진 곡은 지우지 않고 꺼서 지난 기록을 남긴다.", "곡", mh("곡", '<span class="btn blue small">iTunes에서 불러오기</span>') + f"""
 <div class="bar"><span class="in grow">제목, 가수, 정답으로 찾기</span><span class="in v">상태: 전체 ▾</span><span class="in v">난이도: 전체 ▾</span></div>
 {table(["", "곡", "가수", ">정답 수", ">1초 정답률", "난이도", "상태", ""], rows)}
 <div class="pager"><span class="on">1</span><span>2</span><span>3</span><span>›</span></div>""")


def adm_import():
    def row(k, st):
        new = st == "new"
        right = '<td><div class="in" style="border:2px solid var(--ink);border-radius:9px;padding:6px 10px;background:#fff;font-weight:600">' + (SONGS[k][0] if new else "") + "</div></td>" if new else '<td><span class="sub">이미 있는 곡</span></td>'
        return f'<td style="width:34px"><b>{"☑" if new else "–"}</b></td><td style="width:56px">{cover(k)}</td><td><b>{SONGS[k][1]}</b><span class="sub">{SONGS[k][2]} · {SONGS[k][3]} · K-Pop</span></td><td><span class="link">▶ 듣기</span></td>{right}'
    return admin(4, "iTunes에서 불러오기", "한국 스토어는 검색 결과가 없어 미국·일본 스토어에서 찾는다. 불러올 때 한글 정답을 같이 적는다.", "곡", mh("iTunes에서 불러오기") + f"""
 <div class="bar"><span class="in v">미국 스토어 ▾</span><span class="in v grow">IU</span><span class="btn small">찾기</span></div>
 {table(["", "", "곡", "", "한글 정답"], [row("bam", "new"), row("good", "new"), row("eight", "new"), row("wins", "have")])}
 <div class="bar" style="margin-top:20px;justify-content:flex-end"><span class="sm">3곡 고름</span><span class="btn blue small">3곡 저장</span></div>""")


def adm_song():
    return admin(5, "곡 고치기", "정답 추가가 이 화면의 주된 일이다. 왼쪽에서 들으며 오른쪽에 적고, 입력해 본 답이 맞는지 바로 시험한다.", "곡", mh("밤편지", '<span class="btn small">끄기</span><span class="btn blue small">저장</span>') + f"""
 <div class="cols"><div><div style="display:flex;gap:16px"><span class="mos" style="display:block;width:150px;height:150px">{cover("bam")}</span><div><b style="font-size:16px">Through the Night</b><p class="sub" style="color:var(--mut);font-weight:600;line-height:1.7">IU · 2017 · K-Pop<br>미국 스토어 · 1229073406</p><p style="margin-top:12px"><span class="btn small yellow">▶ 미리듣기</span></p></div></div>
 <div class="form"><label>화면에 보일 제목</label><div class="inp">밤편지</div><label>화면에 보일 가수</label><div class="inp">아이유</div><label>분류(봇 취향에 씀)</label><div class="inp">발라드 ▾</div></div></div>
 <div><h2>정답으로 인정할 제목</h2><div class="alias"><span>밤편지 ×</span><span>through the night ×</span></div>
 <div class="bar" style="margin-top:12px"><span class="in grow">새 정답</span><span class="btn small">추가</span></div><p class="tip">띄어쓰기, 대소문자, 특수문자는 지우고 비교하므로 “밤 편지”는 따로 넣지 않아도 됩니다.</p>
 <h2 style="margin-top:22px">시험해 보기</h2><div class="bar"><span class="in v grow">Through the night!!</span><span class="tag g">정답</span></div>
 <h2 style="margin-top:22px">사람들이 쓴 틀린 답</h2>{table(["입력", ">횟수", ""], ['<td><b>밤편찌</b></td><td class="n">9</td><td><span class="link">정답에 추가</span></td>', '<td><b>밤양갱</b></td><td class="n">6</td><td><span class="sub">다른 곡 제목</span></td>'])}</div></div>""")


def adm_bots():
    bots = [("boombox", "허세왕", 1), ("mallang", "소심이", 0), ("lp", "발라드 장인", 0), ("speaker", "아이돌 고인물", 0)]
    left = "".join(f'<tr><td class="{"sel" if s else ""}" style="width:56px">{av(c)}</td><td class="{"sel" if s else ""}"><b>{n}</b></td></tr>' for c, n, s in bots)
    rng = lambda label, v: f'<label style="display:flex;justify-content:space-between">{label}<span>{v}%</span></label><div class="range" style="--v:{v}%"><i style="width:{v}%"></i></div>'
    lines = [("문제 시작", "이거 모르면 간첩ㅋ"), ("틀림", "방금 손 미끄러짐"), ("남이 먼저 맞힘", "이거 알았는데"), ("아무도 못 맞힘", "이거 누가 넣었냐")]
    return admin(6, "봇", "실력과 대사를 고치고, 고른 곡에서 이 봇이 뭐라고 틀릴지 미리 본다.", "봇", mh("봇", '<span class="btn blue small">저장</span>') + f"""
 <div style="display:grid;grid-template-columns:190px 1fr 1.15fr;gap:28px"><table style="align-self:start">{left}</table>
 <div class="form"><h2>실력</h2>{rng("1초에 맞힐 확률", 25)}{rng("2초에 맞힐 확률", 50)}{rng("4초에 맞힐 확률", 70)}
 <label>답을 치는 속도</label><div class="inp">1.2초 ~ 4.5초</div><label>좋아하는 분류</label><div class="inp">없음 ▾</div></div>
 <div><h2>대사</h2>{table(["언제", "대사", ""], [f'<td style="white-space:nowrap">{a}</td><td><b>{b}</b></td><td><span class="link">고치기</span></td>' for a, b in lines])}
 <div class="bar" style="margin-top:12px"><span class="in v">틀림 ▾</span><span class="in grow">새 대사</span><span class="btn small">추가</span></div>
 <h2 style="margin-top:20px">틀린 답 미리 보기</h2><div class="bar"><span class="in v grow">밤편지 · 아이유 ▾</span></div>
 <div class="alias"><span>좋은 날 · 같은 가수</span><span>에잇 · 같은 가수</span><span>밤양갱 · 비슷한 제목</span></div></div></div>""")


def adm_reports():
    new = '<span class="tag r">새 신고</span>'
    data = [(NORAE, "19금 노래 모음집", "익명이", "제목이 불쾌해요", "2일 전", new), (IDOL, "정답이 다 틀린 세트", "현우", "정답이 틀려요", "어제", new), (MT, "ㅋㅋㅋㅋㅋ", "테스트", "장난으로 만든 세트", "오늘", new)]
    act = '<td style="white-space:nowrap"><span class="btn small red">숨기기</span>&nbsp;&nbsp;&nbsp;<span class="btn small">문제 없음</span></td>'
    rows = [f'<td style="width:62px">{mosaic(m, style="width:46px;height:46px;border-width:2px")}</td><td><b>{t}</b><span class="sub">{o} 만듦</span></td><td>{r}</td><td>{d}</td><td>{s}</td>{act}' for m, t, o, r, d, s in data]
    return admin(7, "신고", "새 신고가 위로. 숨긴 세트는 목록과 검색에서 빠지고, 되돌릴 수 있다.", "신고", mh("신고") + f"""
 <div class="tabs"><span class="on">새 신고 3</span><span>처리한 신고</span><span>숨긴 세트</span></div>{table(["", "세트", "이유", "언제", "상태", ""], rows)}""")


def adm_users():
    data = [("tambourine", "민지", "minji_01", "1,452", 61, 4, "오늘", '<span class="tag g">정상</span>'), ("drum", "준서", "junseo99", "1,284", 47, 3, "오늘", '<span class="tag g">정상</span>'), ("cassette", "현우", "hyunwoo", "1,190", 39, 2, "어제", '<span class="tag g">정상</span>'), ("note", "도배왕", "dobae12", "1,000", 2, 14, "12월 11일", '<span class="tag r">정지</span>')]
    rows = [f'<td style="width:56px">{av(c)}</td><td><b>{n}</b><span class="sub">{i}</span></td><td class="n">{s}</td><td class="n">{g}</td><td class="n">{q}</td><td>{d}</td><td>{st}</td><td><span class="link">{"풀기" if "정지" in st else "정지"}</span></td>' for c, n, i, s, g, q, d, st in data]
    return admin(8, "회원", "정지하면 로그인과 세트 만들기가 막힌다. 지난 기록은 남는다.", "회원", mh("회원") + f"""
 <div class="bar"><span class="in grow">닉네임, 아이디로 찾기</span><span class="in v">상태: 전체 ▾</span></div>
 {table(["", "회원", ">실력 점수", ">판", ">만든 세트", "마지막 접속", "상태", ""], rows)}""")


def admin_page():
    head = """<div class="page-h" style="max-width:1180px"><h1><span>음잘알</span>화면 시안 · 관리자(JSP)</h1>
<p>관리자는 PC에서 표를 보며 일하므로 폭 1180을 기준으로 그렸습니다. 색과 글꼴은 사용자 화면과 같고, 그림자는 누르는 버튼에만 씁니다. 세트 메뉴는 신고 화면과 같은 표에 검색만 더한 모양이라 따로 그리지 않았습니다.</p></div>"""
    body = adm_login() + adm_dash() + adm_songs() + adm_import() + adm_song() + adm_bots() + adm_reports() + adm_users()
    return page("음잘알 화면 시안 · 관리자", head, body, ["sticker.css", "extra.css", "admin.css"])


if __name__ == "__main__":
    for name, html in (("mockup-user.html", user_page()), ("mockup-admin.html", admin_page())):
        (OUT / name).write_text(html, encoding="utf-8")
        print(name, f"{len(html.encode()) // 1024}KB")
