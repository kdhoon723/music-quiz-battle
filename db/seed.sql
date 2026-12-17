-- 20241476-김도훈-(2026-12-17)
-- 봇 4명과 대사. 곡·문제집·체험 계정은 DB 가 정해진 뒤 추가한다.
USE eumjal;

INSERT INTO bot_profile
  (id, name, persona, character_code, skill_1s, skill_2s, skill_4s, fav_category, fav_bonus, speed_min_ms, speed_max_ms, chattiness) VALUES
  (1, '허세왕',       '빨리 치고 자주 틀려요.',        'boombox', 25, 50, 70, NULL,     0, 1200, 4500, 80),
  (2, '소심이',       '늦지만 4초에선 거의 맞혀요.',   'mallang', 15, 45, 80, NULL,     0, 4500, 9000, 50),
  (3, '발라드 장인',  '발라드만 나오면 강해요.',       'lp',      15, 30, 45, 'BALLAD', 25, 2500, 7000, 50),
  (4, '아이돌 고인물', 'K-Pop만 빨라요.',               'speaker', 10, 20, 35, 'IDOL', 40,  900, 4000, 60);

INSERT INTO bot_line (bot_id, trigger_type, content) VALUES
  (1, 'JOIN', '1초면 충분하지 ㅋ'),
  (1, 'ROUND_START', '이거 모르면 간첩ㅋ'),
  (1, 'WRONG', '방금 손 미끄러짐'),
  (1, 'CORRECT_FAST', '봤지? {stage}초 컷'),
  (1, 'OTHER_FIRST', '이거 알았는데'),
  (1, 'NOBODY', '이거 누가 넣었냐'),
  (1, 'GAME_WIN', '당연한 결과'),
  (1, 'GAME_LAST', '…오늘은 봐준 거야'),
  (1, 'CALLED', '{nickname} 나 불렀어? 지금 바쁜데'),
  (2, 'JOIN', '저… 잘 못해요…'),
  (2, 'ROUND_START', '아 이거 아는데… 혹시…'),
  (2, 'WRONG', '역시 아니었네요…'),
  (2, 'CORRECT_LATE', '헉 맞았다'),
  (2, 'OTHER_FIRST', '저도 그거 쓰려고 했는데…'),
  (2, 'NOBODY', '아 어렵네요…'),
  (2, 'GAME_WIN', '제가요…? 진짜요…?'),
  (2, 'CALLED', '네, 네…? {nickname}님…?'),
  (3, 'JOIN', '발라드로 부탁해요'),
  (3, 'ROUND_START', '아 이 감성 뭔지 알지'),
  (3, 'WRONG', '{artist} 노래 같았는데'),
  (3, 'CORRECT_FAST', '이건 전주부터 눈물이야'),
  (3, 'OTHER_FIRST', '여운 즐기다 늦었네'),
  (3, 'NOBODY', '요즘 노래는 어려워'),
  (3, 'GAME_WIN', '역시 감성이 이긴다'),
  (4, 'JOIN', '데뷔 앨범 수록곡까지 다 앎'),
  (4, 'ROUND_START', '이건 내 장르 아님'),
  (4, 'WRONG', '아 활동 시기 헷갈렸다'),
  (4, 'CORRECT_FAST', '{stage}초면 길었다'),
  (4, 'OTHER_FIRST', '아 응원법 하다가 늦음'),
  (4, 'NOBODY', '이건 덕질 범위 밖'),
  (4, 'GAME_WIN', '덕력의 승리');
