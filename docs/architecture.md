<!-- 20241476-김도훈-(2026-12-17) -->
# 프로젝트 구조

이클립스 프로젝트 하나에 서버와 화면을 함께 둔다. 이클립스는 이 폴더를 그대로 열고, React는 `frontend/`에서 만든 결과를 `src/main/webapp/app/`에 넣는다.

```
eumjal/
├─ .project .classpath .settings/    이클립스 설정 (Dynamic Web 6.0, Java 17, Maven)
├─ pom.xml                           Java 라이브러리
├─ db/                               schema.sql, seed.sql, seed-sets.sql·seed-sets-more.sql(기본 세트), seed-demo.sql(제출용 덤프에만 넣는 체험 계정), build_erd.py
├─ docs/                             디자인 문서, ERD, 화면 캡처
├─ scripts/                          run-local.sh(Tomcat 11 로 띄우기), check-*.mjs(실제 서버 확인), make-submit.sh(제출 파일), default-sets.mjs(기본 세트 만들기), deploy/(운영 서버 설치)
├─ src/main/java/com/eumjal/
│   ├─ controller/                   Servlet. 요청을 읽고 JSON 이나 JSP 로 답한다
│   ├─ service/                      규칙 (가입, 세트 저장, 판 저장)
│   ├─ dao/                          SQL
│   ├─ model/                        User, Song, QuizSet …
│   ├─ game/                         점수, 채점, 한글 글쇠, 오답 후보. 서버 없이 테스트된다
│   ├─ solo/                         혼자 연습 진행(SoloGame)과 하고 있는 연습 목록
│   ├─ room/                         방 진행(Room)과 봇(BotBrain). DB와 웹소켓을 모른다
│   ├─ music/                        iTunes 검색, 흐린 표지
│   ├─ ws/                           방 실시간 연결
│   └─ util/                         DB 연결 풀, 공통 오류
├─ src/main/resources/               eumjal.env (저장소에는 빈 예시만)
├─ src/main/webapp/
│   ├─ WEB-INF/views/admin/*.jsp     관리자 화면. 겹치는 부분은 WEB-INF/tags/*.tag
│   ├─ assets/                       관리자 화면의 CSS, JS, 캐릭터 그림
│   ├─ WEB-INF/views/app.jsp         React 시작 페이지와 og 태그
│   └─ app/                          React 빌드 결과. 직접 고치지 않는다
├─ src/test/java/
└─ frontend/                         React + TypeScript + Vite
    └─ src/{pages,components,game,sets,me,api,styles,assets}/
```

## 이렇게 나눈 이유

- **React 빌드 결과를 저장소에 넣는다.** 이클립스의 Run on Server는 Node를 실행하지 않는다. 결과가 이미 들어 있어야 Node가 없는 PC에서도 화면이 뜬다. `node_modules`는 넣지 않는다.
- **개발할 때는 서버를 둘 띄운다.** Vite(5175)가 `/eumjal/api`와 `/eumjal/ws`를 Tomcat(18490)으로 넘긴다. 제출본은 Tomcat 하나만 쓴다.
- **방 링크 `/r/{코드}`는 JSP가 받는다.** 카톡은 JavaScript를 실행하지 않으므로, JSP가 og 태그를 넣은 React 시작 페이지를 바로 내준다. 주소가 바뀌지 않아 새로고침해도 된다.
- **이클립스 설정에 Tomcat 이름을 적지 않는다.** 이름이 PC마다 달라서 적어 두면 다른 PC에서 오류가 난다. 서블릿 API는 Maven이 준다.

## 화면을 만든 방법

- **방 안에서는 주소가 바뀌지 않는다.** `useRoom`이 서버 메시지를 모아 방 모습 하나로 만들고, `RoomPage`가 그 모습에 맞는 화면(대기실, 듣고 맞히기, 정답 공개, 결과)을 고른다. 새로고침해도 서버가 마지막 상태를 다시 보내 주어 같은 화면으로 돌아온다.
- **자리는 탭마다 따로 기억한다.** 탭의 `sessionStorage`에 있는 자리로는 바로 돌아가고, 탭을 닫았다가 다시 들어오면 `localStorage`를 보고 "돌아가기" 버튼을 보여 준다. 그래서 한 컴퓨터에서 탭 두 개로 두 사람이 될 수 있다.
- **소리는 Web Audio로 예약해 튼다.** 노래를 미리 다 받아 풀어 두고, 서버 시각을 내 시계로 바꿔 그 순간에 정확히 1초만 튼다. 브라우저는 사람이 한 번 누르기 전에는 소리를 막으므로 입장하기 버튼이 소리를 켠다. 막혀 있으면 위에 켜기 버튼이 나온다.
- **세트는 고치면 저절로 저장된다.** `useSetDraft`가 0.7초 뒤 세트 전체를 보낸다. 저장은 한 번에 하나만 보내고, 보내는 사이에 고친 것은 끝난 뒤 이어서 보낸다. 화면을 떠날 때는 기다리지 않고 바로 보낸다.
- **혼자 연습도 서버가 채점한다.** 순위에 오르는 점수라 브라우저가 계산한 값은 받지 않는다. 듣기, 답하기, 정답 보기, 다음 곡 중 무엇을 보내도 서버는 지금 모습 전체(`SoloView`)로 답하고, 정답은 공개할 때만 담는다. 화면은 그 모습을 그리기만 하므로 새로고침해도 이어진다. 요청에 곡 번호를 붙여서 두 번 누른 요청은 무시된다. 끝까지 한 판만 저장한다.
- **고칠 줄을 먼저 잠그고 기록을 넣는다.** 판을 저장할 때 기록부터 넣으면 외래 키 때문에 MySQL이 세트 줄을 읽기로 잠근다. 같은 세트를 동시에 끝낸 두 판이 서로를 기다리다 하나가 실패했다. 지금은 세트의 판 수를 먼저 고친다.
- **로그인은 7일 동안 이어진다.** 서버 세션을 쓰고, 쿠키는 JavaScript가 읽을 수 없다.

화면을 고치려면 `frontend/`에서 `npm install` 뒤 `npm run dev`로 보고(서버도 켜 둔다), 끝나면 `npm run build`로 결과를 `src/main/webapp/app/`에 넣는다. 화면 테스트는 `npm test`다.

## 이클립스에서 실행

제출용 압축으로 실행하는 방법은 [한 장짜리 안내](submit/실행방법.pdf)에 있다. 저장소를 그대로 열 때는 아래처럼 한다.

1. File → Import → Maven → Existing Maven Projects에서 이 폴더를 고른다.
2. `src/main/resources/eumjal.env.example`을 `eumjal.env`로 복사하고 MySQL 접속 정보를 적는다. 다른 곳에 둔 파일을 쓰려면 환경 변수 `EUMJAL_ENV`에 경로를 적는다.
3. MySQL에서 `db/schema.sql`, `db/seed.sql`, `db/seed-sets.sql`, `db/seed-sets-more.sql`을 차례로 실행한다.
4. 프로젝트를 우클릭해 Run As → Run on Server에서 Tomcat 11을 고른다.
5. `http://localhost:8080/eumjal/`을 연다(포트는 이클립스의 Tomcat 설정을 따른다).

2번과 3번을 하지 않아도 서버는 켜진다. DB가 필요한 요청만 503으로 답한다.

## 제출 파일

`scripts/make-submit.sh`가 `submit/`에 이클립스 프로젝트 압축, React 소스 압축, SQL 덤프, 실행 방법을 만든다. Docker가 필요하다. 덤프는 잠깐 띄운 빈 MySQL에 `db/*.sql`을 넣고 뽑아서 서비스의 회원 정보가 섞이지 않는다. 체험 계정(`db/seed-demo.sql`)은 이 덤프에만 들어간다. 압축에는 이클립스가 처음부터 오류 없이 열고 실행하게 하는 설정 두 개가 있다.

- `.settings/org.eclipse.wst.validation.prefs`: 빌드할 때 JSP 검사를 끈다. 가져온 직후에는 라이브러리가 아직 없어서 멀쩡한 JSP에도 오류가 남기 때문이다. 오른쪽 클릭 → Validate로는 검사할 수 있다.
- `.settings/Tomcat v11.0 Server at localhost.launch`: 톰캣 첫 실행이 클래스패스 없이 시작되는 이클립스 버그를 피한다.

보고서에 쓸 [테스트 표](report/테스트.md)와 [화면 캡처](report/화면.md)는 `docs/report/`에 있다.

## 배포

`1sec.kdhoon.me`로 들어온 요청을 터널이 `172.17.0.1:8797`로 넘긴다. 이 주소는 서버 안에서만 열린다. 예전 주소 `music-quiz-battle.kdhoon.me`로 들어오면 운영용 Tomcat이 같은 경로의 새 주소로 301 넘긴다(`scripts/deploy/rewrite.config`). 손님의 실제 주소(횟수 제한에 쓴다)와 https 여부는 터널 컨테이너 `cloudflared-kdhoon-me`가 보낸 헤더만 믿는다. 설치할 때 그 컨테이너 주소를 읽어 `scripts/deploy/ROOT.xml`에 넣으므로, 터널 컨테이너를 다시 만들어 주소가 바뀌면 설치를 다시 한다. 이클립스나 로컬 실행에서는 앱의 `META-INF/context.xml`이 쓰인다. 앱은 주소 맨 앞(`/`)에 놓여서 방 링크가 `/r/{코드}`로 짧다.

```
EUMJAL_ENV=<DB 접속 파일 경로> scripts/deploy/install.sh   설치하거나 새 버전으로 바꾸기
systemctl --user status eumjal                              상태
journalctl --user -u eumjal -f                              기록
```

- 설치 스크립트는 테스트를 먼저 돌린다. 실패하면 돌던 서버를 그대로 둔다.
- 죽거나 재부팅하면 systemd가 다시 켠다. 방은 메모리에만 있어서 **새 버전으로 바꾸거나 다시 켜면 하던 판이 사라진다.**
- 운영 폴더는 git이 무시하는 `.prod/`다. 개발 서버(18490)와 함께 켤 수 있지만 DB가 같다. 그래서 `run-local.sh`는 `EUMJAL_SHARED_DB=true`를 주어, 서버를 켤 때 남은 방을 닫는 일을 운영 서버만 하게 한다. 개발 서버에서 만든 계정과 판도 운영에 보이므로 확인 스크립트를 함부로 돌리지 않는다.

## 지금 있는 주소

| 주소 | 하는 일 |
|---|---|
| `GET /`, `/rooms/new`, `/r/{코드}`, `/login`, `/signup`, `/sets`, `/sets/{코드}`, `/sets/{코드}/edit`, `/solo/{세트 코드}`, `/me` | React 화면. 방과 세트 링크는 카톡 미리보기에 이름과 표지를 보여 준다. 새 세트는 `/sets/new/edit`에서 시작하고 처음 저장될 때 코드가 생긴다 |
| `/admin/login`, `/admin`, `/admin/songs`, `/songs/import`, `/songs/{번호}`, `/sets`, `/reports`, `/bots`, `/users`, `/users/{번호}` | 관리자 화면(JSP). 고치는 일은 같은 주소로 보내는 POST 폼의 `action` 값으로 나눈다 |
| `GET /api/health` | 서버와 DB 상태 |
| `POST /api/auth/signup`, `/login`, `/logout`, `GET /api/auth/me`, `/available?loginId=` | 회원가입(한 주소에서 1시간에 20번), 로그인(10분에 30번), 로그아웃, 내 정보, 아이디 중복 확인 |
| `GET /api/songs?q=` | 곡 찾기(회원). 이미 가진 곡을 먼저, 그다음 iTunes 결과 |
| `GET /api/sets?tab=popular·recent·mine·liked·official&q=&page=`, `POST /api/sets` | 세트 목록(official 은 봇 대결이 고르는 관리자 공식 세트 전체), 만들기(회원) |
| `GET·PUT·DELETE /api/sets/{코드}`, `GET /api/sets/{코드}/edit` | 세트 상세(담긴 제목은 보내지 않음), 저장, 지우기, 만든 사람만 보는 내용 |
| `GET /api/sets/{코드}/ranking` | 혼자 연습 순위 10위까지와 내 순위 |
| `PUT·DELETE /api/sets/{코드}/like`, `POST …/copy`, `POST …/report` | 좋아요, 내 세트로 복사, 신고(회원) |
| `POST /api/solo`, `GET /api/solo/{번호}`, `POST /api/solo/{번호}/listen·answer·reveal·next` | 혼자 연습(손님도 가능, 한 주소에서 10분에 40판까지) |
| `GET /api/me`, `/api/me/games?page=`, `PUT /api/me/profile`, `/api/me/password` | 내 정보와 전적, 지난 판, 닉네임·캐릭터와 비밀번호 바꾸기 |
| `GET /api/bots` | 봇 목록 |
| `POST /api/rooms`, `GET /api/rooms/{코드}` | 방 만들기(손님도 가능, 한 주소에서 10분에 10개까지), 들어가기 전 방 소개 |
| `WS /ws/room/{코드}` | 방 진행. 아래 표 |

## 방 실시간 메시지

모두 `type`이 있는 JSON이다. 시각은 서버 시계(ms)다.

| 브라우저 → 서버 | 내용 |
|---|---|
| `TIME` `clientTime` | 시계 맞추기. 20초마다 보내면 연결도 유지된다(90초 동안 아무것도 없으면 끊는다) |
| `JOIN` `token` 또는 `nickname`, `characterCode` | 들어가기. `token`이 맞으면 원래 자리와 점수로 돌아온다 |
| `READY` `ready`, `PROFILE` `nickname`·`characterCode` | 대기실에서 준비, 이름과 캐릭터 바꾸기 |
| `SETTINGS` `settings`, `SET` `setCode`, `BOT_ADD`·`BOT_REMOVE` `botId`, `START` `force` | 방장만. `force`가 없으면 준비 안 한 사람이 있을 때 거절한다 |
| `LOADED` `round` | 노래를 다 받았다. 모두 보내면 바로 시작하고, 늦어도 5초 뒤에는 시작한다 |
| `ANSWER`·`CHAT`·`REACTION` `text` | 답, 채팅, 반응 |
| `AGAIN`, `LEAVE` | 한 판 더, 나가기 |

| 서버 → 브라우저 | 내용 |
|---|---|
| `JOINED` `playerId`, `token` | 내 자리. `token`은 브라우저에 저장한다 |
| `STATE` | 방 전체 모습. 사람, 설정, 방장이 바뀔 때마다 온다 |
| `PREPARE` | 다음 곡의 미리듣기 주소, 시작 지점, 흐린 표지, 보기 |
| `PLAY` `startAt`, `durationMs`, `answerUntil` | 이 시각에 모두 함께 튼다 |
| `WRONG`, `CORRECT`, `CHAT`, `REACTION` | 누가 무엇을 했나. 정답이 드러나는 글은 아직 못 맞힌 사람에게 보내지 않는다 |
| `REVEAL`, `FINISHED`, `SAVED` `shareCode` | 정답 공개, 최종 순위, 저장된 결과의 코드 |
| `ERROR` `message`, `CLOSED` `message` | 거절한 까닭, 방이 닫힘 |

## 방 서버를 만든 방법

- **방 하나는 한 번에 한 가지 일만 한다.** 사람의 메시지와 예약된 일이 모두 `Room`을 잠그고 차례로 처리된다. 두 사람이 같은 순간에 답해도 점수가 꼬이지 않는다. 단계가 바뀌면 지난 단계에서 예약한 일은 무시된다.
- **DB는 방을 기다리게 하지 않는다.** 진행 상태는 메모리에만 있고, 판이 끝나면 따로 도는 스레드가 한 트랜잭션으로 저장한다. 서버가 꺼지면 하던 판은 사라진다.
- **잠깐 끊긴 사람은 5초 기다린다.** 그동안은 남은 사람이 다 맞혀도 곡을 끝내지 않는다. 5초가 지나면 그 사람 없이 이어 간다.
- **판 중에 사람이 모두 끊기면 1분 뒤 방을 닫는다.** 봇끼리 끝까지 한 판은 기록하지 않는다. 대기실에서는 링크를 보내러 나간 사람을 10분까지 기다린다.
- **느린 휴대폰이 방을 멈추지 않는다.** 사람마다 보낼 메시지를 줄 세우고, 300개가 밀리면 그 연결만 끊는다.
- **시계와 DB를 밖에서 넣는다.** 테스트는 가짜 시계로 몇 분짜리 판을 바로 끝낸다.

## 관리자 화면을 만든 방법

- **JSP와 JSTL로 서버에서 그린다.** 서블릿(`Admin*Servlet`)이 DAO에서 읽은 값을 담아 `WEB-INF/views/admin/*.jsp`로 넘긴다. `WEB-INF` 안이라 주소로 JSP를 직접 열 수 없다. 메뉴와 쪽 번호, 정답률 막대처럼 겹치는 부분은 태그 파일(`WEB-INF/tags`)로 뺐다.
- **문은 필터 하나로 지킨다.** `AdminFilter`가 `/admin/*` 요청마다 DB에서 역할을 다시 확인한다. 권한을 빼거나 계정을 정지하면 다음 요청부터 막힌다.
- **폼마다 세션에 든 표(csrf)를 함께 보낸다.** 다른 사이트가 관리자의 브라우저로 몰래 보낸 요청에는 이 표가 없어 403으로 끝난다.
- **POST 다음에는 보던 주소로 돌려보낸다(PRG).** 새로고침해도 같은 일을 두 번 하지 않고, 한 일을 알리는 말은 세션에 한 번만 담는다.
- **사람이 쓴 글은 모두 `c:out`으로 찍는다.** 닉네임이나 세트 이름에 태그를 넣어도 글자로만 보인다.
- **비밀번호는 볼 수 없고 새로 정할 수만 있다.** DB에는 BCrypt 해시만 있다. 관리자 계정과 기본 세트를 가진 계정은 이 화면에서 바꾸지 못한다.

관리자는 회원가입한 계정에 역할을 주어 만든다. `UPDATE users SET role = 'ADMIN' WHERE login_id = '아이디';`

## 봇이 사람처럼 보이는 까닭

1. 곡마다 아는 정도를 한 번만 정한다. 1초에 모르던 곡이 2초나 4초에 떠오르고, "아는데…" 같은 말이 결과와 어긋나지 않는다.
2. 답하는 시간은 떠올리는 시간과 글자 수만큼의 타자 시간을 더한 값이다. 대개 빠르고 가끔 한참 걸린다.
3. 틀린 답은 같은 가수, 비슷한 제목, 비슷한 시기의 노래에서 고른다. 남이 이미 틀린 답은 따라 쓰지 않는다. 가끔 두벌식 자판에서 나오는 오타를 내고 고쳐 쓴다.
4. 답을 치는 동안에는 채팅하지 않고, 봇 여럿이 한꺼번에 말하지 않는다. 이름을 부르면 대답한다. 준비된 말을 다 쓰기 전에는 같은 말을 되풀이하지 않는다.

## 확인하는 방법

| 명령 | 확인하는 것 |
|---|---|
| `mvn test` | 점수, 채점, 방 진행, 봇의 정답률과 시간 분포 |
| `node scripts/check-sets.mjs` | 세트 API를 실제 서버, DB, iTunes로 |
| `node scripts/check-solo.mjs` | 혼자 연습, 순위, 좋아요, 복사, 신고, 내 정보. 같은 세트를 여럿이 동시에 끝내도 모두 저장되는지 |
| `node scripts/check-rooms.mjs 10` | 방 10개에서 70명이 동시에 한 판. 정원 초과, 재접속, 정답이 새는지 |
| `node scripts/check-rooms.mjs again` | 회원이 두 판을 이어서. 실력 점수 |
| `node scripts/check-rooms.mjs talk` | 봇 셋과 한 판을 하며 대화를 찍는다 |

확인용 계정은 `chk`로 시작하는 아이디로 DB에 남는다. 스크립트는 Node 22 이상에서 돈다.
