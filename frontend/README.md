<!-- 20241476-김도훈-(2026-12-17) -->
# 음잘알 화면 (React)

노래를 1초 듣고 누가 먼저 맞히나 겨루는 실시간 음악 퀴즈의 화면이다. 배포 주소는 https://music-quiz-battle.kdhoon.me 이다.

## 실행

Node.js 22 이상이 필요하다.

```
npm install
npm run dev:live
```

`http://localhost:5175/eumjal/`을 연다. 서버를 따로 켜지 않아도 배포한 서버에 이어진다. 이때 만든 계정과 세트는 실제 서비스에 저장된다.

| 명령 | 하는 일 |
|---|---|
| `npm run dev:live` | 배포한 서버에 이어서 화면 보기 |
| `npm run dev` | 내 컴퓨터의 서버(Tomcat, 18490)에 이어서 화면 보기 |
| `npm test` | 화면 테스트 |
| `npm run build` | 타입 검사와 빌드. 결과는 `../src/main/webapp/app/`에 생긴다 |

## 폴더

| 폴더 | 내용 |
|---|---|
| `src/pages/` | 화면. `room/`은 대결, `solo/`는 혼자 연습 |
| `src/components/` | 여러 화면이 함께 쓰는 부품 |
| `src/game/` | 방 상태(`useRoom`), 실시간 연결(`RoomSocket`), 시각 맞추기와 소리 |
| `src/sets/` | 세트 만들기와 자동 저장 |
| `src/api/` | 서버 API 호출과 응답 타입 |
| `src/me/`, `src/styles/`, `src/assets/` | 내 정보 계산, CSS, 캐릭터 그림 |
