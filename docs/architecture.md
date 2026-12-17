<!-- 20241476-김도훈-(2026-12-17) -->
# 프로젝트 구조

이클립스 프로젝트 하나에 서버와 화면을 함께 둔다. 이클립스는 이 폴더를 그대로 열고, React는 `frontend/`에서 만든 결과를 `src/main/webapp/app/`에 넣는다.

```
eumjal/
├─ .project .classpath .settings/    이클립스 설정 (Dynamic Web 6.0, Java 17, Maven)
├─ pom.xml                           Java 라이브러리
├─ db/                               schema.sql, seed.sql, build_erd.py
├─ docs/                             디자인 문서, ERD, 화면 캡처
├─ scripts/run-local.sh              이클립스 없이 Tomcat 11 로 띄우기
├─ src/main/java/com/eumjal/
│   ├─ controller/                   Servlet. 요청을 읽고 JSON 이나 JSP 로 답한다
│   ├─ service/                      규칙 (가입, 세트 저장, 판 저장)
│   ├─ dao/                          SQL
│   ├─ model/                        User, Song, QuizSet …
│   ├─ game/                         점수, 채점, 방 코드. 서버 없이 테스트된다
│   ├─ ws/                           방 실시간 연결
│   └─ util/                         DB 연결 풀, 공통 오류
├─ src/main/resources/               eumjal.env (저장소에는 빈 예시만)
├─ src/main/webapp/
│   ├─ WEB-INF/views/admin/*.jsp     관리자 화면                  ← 디자인 확정 뒤
│   ├─ WEB-INF/views/app.jsp         React 시작 페이지와 og 태그  ← 디자인 확정 뒤
│   └─ app/                          React 빌드 결과              ← 디자인 확정 뒤
├─ src/test/java/
└─ frontend/                         React + TypeScript + Vite    ← 디자인 확정 뒤
    └─ src/{pages,components,game,api,styles}/
```

## 이렇게 나눈 이유

- **React 빌드 결과를 저장소에 넣는다.** 이클립스의 Run on Server는 Node를 실행하지 않는다. 결과가 이미 들어 있어야 Node가 없는 PC에서도 화면이 뜬다. `node_modules`는 넣지 않는다.
- **개발할 때는 서버를 둘 띄운다.** Vite(5175)가 `/eumjal/api`와 `/eumjal/ws`를 Tomcat(18490)으로 넘긴다. 제출본은 Tomcat 하나만 쓴다.
- **방 링크 `/r/{코드}`는 JSP가 받는다.** 카톡은 JavaScript를 실행하지 않으므로, JSP가 og 태그를 넣은 React 시작 페이지를 바로 내준다. 주소가 바뀌지 않아 새로고침해도 된다.
- **이클립스 설정에 Tomcat 이름을 적지 않는다.** 이름이 PC마다 달라서 적어 두면 다른 PC에서 오류가 난다. 서블릿 API는 Maven이 준다.

## 이클립스에서 실행

1. File → Import → Maven → Existing Maven Projects에서 이 폴더를 고른다.
2. `src/main/resources/eumjal.env.example`을 `eumjal.env`로 복사하고 MySQL 접속 정보를 적는다. 다른 곳에 둔 파일을 쓰려면 환경 변수 `EUMJAL_ENV`에 경로를 적는다.
3. MySQL에서 `db/schema.sql`, `db/seed.sql`을 차례로 실행한다.
4. 프로젝트를 우클릭해 Run As → Run on Server에서 Tomcat 11을 고른다.
5. `http://localhost:8080/eumjal/`을 연다(포트는 이클립스의 Tomcat 설정을 따른다).

2번과 3번을 하지 않아도 서버는 켜진다. DB가 필요한 요청만 503으로 답한다.

## 지금 있는 주소

| 주소 | 하는 일 |
|---|---|
| `GET /api/health` | 서버와 DB 상태 |
| `POST /api/auth/signup`, `/login`, `/logout`, `GET /api/auth/me` | 회원가입, 로그인, 로그아웃, 내 정보 |
| `WS /ws/room/{코드}` | 서버 시각 맞추기(`TIME`). 방 진행은 다음 단계 |
