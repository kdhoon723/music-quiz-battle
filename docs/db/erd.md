<!-- 20241476-김도훈-(2026-12-17) -->
# DB 설계

- 생성 SQL: [`db/schema.sql`](../../db/schema.sql), 처음 넣는 값: [`db/seed.sql`](../../db/seed.sql)
- 그림: 아래 `erd.png`. 스키마를 고치면 `python3 db/build_erd.py`로 [`erd.mmd`](erd.mmd)를 다시 만들고 Mermaid로 그린다.

![ERD](erd.png)

## 테이블 18개

| 묶음 | 테이블 | 저장하는 것 |
|---|---|---|
| 회원 | `users` | 회원과 관리자, 실력 점수 |
| 곡 | `song`, `song_alias`, `song_stat` | iTunes 곡, 정답으로 인정할 제목, 단계별 정답 수와 난이도 |
| 세트 | `quiz_set`, `quiz_set_item`, `quiz_set_item_alias`, `quiz_set_tag`, `quiz_set_like`, `report` | 문제집, 담긴 곡과 시작 지점, 그 세트에서만 쓰는 정답, 태그, 좋아요, 신고 |
| 봇 | `bot_profile`, `bot_line` | 실력과 취향, 상황별 대사 |
| 방과 판 | `room`, `game`, `game_player`, `game_round`, `answer_log`, `chat_message` | 방 설정, 끝난 판, 참가자와 순위, 나온 문제, 제출한 답, 채팅 |

## 기획안의 초안에서 바꾼 것

| 바꾼 것 | 이유 |
|---|---|
| `song.category`(발라드·아이돌·기타)를 새로 둠 | iTunes 장르는 한국 발라드도 `K-Pop`으로 온다(밤편지, 폴킴, 성시경, 임창정 검색으로 확인). 그대로 쓰면 발라드 장인 봇이 좋아하는 곡을 알아볼 수 없다 |
| `song.display_title`, `display_artist`를 새로 둠 | 정답 공개 화면은 "밤편지"를 크게, "Through the Night"를 작게 보여 준다 |
| `game_round`가 문제집 항목 대신 곡을 직접 가리킴 | 문제집에서 곡을 빼도 지난 판 기록이 남아야 한다 |
| `room.active_code` 생성 열에 UNIQUE | 4자리 코드는 언젠가 다시 쓰인다. 열려 있는 방끼리만 겹치지 않으면 된다 |
| `game`에 곡 수와 모드를 따로 남김 | 방 설정은 판마다 바뀌고, 순위는 같은 조건끼리 비교해야 한다 |
| `rejoin_token`을 DB에서 뺌 | 진행 중인 방은 서버 메모리에만 있다. 재접속 토큰도 같은 곳에 둔다 |
| 오답을 `chat_message`에 넣지 않음 | 같은 글이 `answer_log`에 이미 있다 |
| `game_player.skill_delta`를 새로 둠 | 내 정보의 실력 점수 그래프를 이 값으로 그린다 |
| `quiz_set_item_alias`를 새로 둠 | 회원이 넣은 정답이 다른 사람의 세트까지 바꾸면 안 된다. 모두가 쓰는 정답은 `song_alias`에 두고 관리자가 고친다 |
| `quiz_set.share_code`를 새로 둠 | 주소에 1, 2, 3 같은 번호를 쓰면 비공개 세트를 차례로 열어 볼 수 있다 |
| `bot_profile.wrong_rate`와 대사 상황 6개를 더함 | 모를 때 찍는 버릇이 봇마다 다르다. 인사, 아는 척, 칭찬, 웃음에 맞는 말이 필요했다 |

`song_stat`, `play_count`, `like_count`는 다시 계산할 수 있는 값이다. 목록을 빨리 보여 주려고 따로 두고, 원본을 저장할 때 같은 트랜잭션에서 고친다.
