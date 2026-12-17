-- 20241476-김도훈-(2026-12-17)
-- 제출용 덤프에만 넣는 체험 계정과 기록. 서비스하는 DB 에는 넣지 않는다(비밀번호가 공개되어 있다).
-- 회원 demo / demo1234, 관리자 demoadmin / admin1234
-- 기록은 빈 DB 에서 demo 로 혼자 연습 두 판과 봇 대결 한 판을 실제로 돌려 얻었다. schema.sql, seed.sql, seed-sets.sql 다음에 실행한다.
USE eumjal;

INSERT INTO `users` (`id`, `login_id`, `password_hash`, `nickname`, `character_code`, `role`, `status`, `skill_score`, `created_at`, `last_login_at`) VALUES (2,'demo','$2a$10$kmbRSGgtExJsQjkn2GTPWe4v/K.xdCutZ8IpX7YQT1xhOJQ/mB6Sq','체험회원','cassette','USER','ACTIVE',1211,'2026-12-17 18:21:16',NULL),(3,'demoadmin','$2a$10$8CFlA5nkRu5DPYQbpj6iQ.EHkrY9IRVNATUTgmlGesNKI/o8UIqry','체험관리자','headphones','ADMIN','ACTIVE',1000,'2026-12-17 18:21:16',NULL);
INSERT INTO `quiz_set` (`id`, `share_code`, `owner_id`, `title`, `description`, `is_public`, `status`, `play_count`, `like_count`, `forked_from`, `created_at`, `updated_at`) VALUES (5,'7sgt8cycpt',2,'새벽에 듣는 발라드','',0,'ACTIVE',0,0,3,'2026-12-17 18:23:14','2026-12-17 18:23:14');
INSERT INTO `quiz_set_tag` (`set_id`, `tag`) VALUES (5,'발라드');
INSERT INTO `quiz_set_item` (`id`, `set_id`, `song_id`, `order_no`, `start_ms`) VALUES (96,5,33,0,0),(97,5,34,1,0),(98,5,35,2,0),(99,5,36,3,0),(100,5,37,4,0),(101,5,38,5,0),(102,5,39,6,0),(103,5,40,7,0);
INSERT INTO `room` (`id`, `code`, `host_user_id`, `host_nickname`, `set_id`, `song_count`, `stage_mode`, `answer_mode`, `bot_level`, `show_wrong`, `status`, `created_at`, `closed_at`) VALUES (1,'23YQ',2,'체험회원',2,5,'FULL','TEXT','EASY',1,'CLOSED','2026-12-17 18:22:01','2026-12-17 18:23:30');
INSERT INTO `game` (`id`, `room_id`, `set_id`, `rematch_of`, `song_count`, `stage_mode`, `answer_mode`, `share_code`, `started_at`, `ended_at`) VALUES (1,NULL,3,NULL,10,'FULL','TEXT','7d36k2qaac','2026-12-17 18:21:17','2026-12-17 18:21:39'),(2,NULL,1,NULL,10,'FULL','TEXT','3ct4gvhz3x','2026-12-17 18:21:39','2026-12-17 18:22:02'),(3,1,2,NULL,5,'FULL','TEXT','nhnr2awfmt','2026-12-17 18:22:03','2026-12-17 18:23:15');
INSERT INTO `game_player` (`id`, `game_id`, `player_type`, `user_id`, `bot_id`, `nickname`, `character_code`, `total_score`, `correct_count`, `rank_no`, `skill_delta`) VALUES (1,1,'USER',2,NULL,'체험회원','cassette',8580,8,1,74),(2,2,'USER',2,NULL,'체험회원','cassette',9756,9,1,87),(3,3,'USER',2,NULL,'체험회원','cassette',5294,5,1,50),(4,3,'BOT',NULL,4,'아이돌 고인물','speaker',1171,1,2,0),(5,3,'BOT',NULL,1,'허세왕','boombox',1138,1,3,0),(6,3,'BOT',NULL,2,'소심이','mallang',0,0,4,0);
INSERT INTO `game_round` (`id`, `game_id`, `round_no`, `song_id`, `start_ms`) VALUES (1,1,1,37,0),(2,1,2,41,0),(3,1,3,36,0),(4,1,4,46,0),(5,1,5,45,0),(6,1,6,34,0),(7,1,7,38,0),(8,1,8,43,0),(9,1,9,33,0),(10,1,10,48,0),(11,2,1,5,0),(12,2,2,1,0),(13,2,3,10,0),(14,2,4,9,0),(15,2,5,8,0),(16,2,6,3,0),(17,2,7,15,0),(18,2,8,13,0),(19,2,9,2,0),(20,2,10,16,0),(21,3,1,20,0),(22,3,2,18,0),(23,3,3,24,0),(24,3,4,25,0),(25,3,5,17,0);
INSERT INTO `answer_log` (`id`, `round_id`, `player_id`, `stage_sec`, `input_text`, `is_correct`, `elapsed_ms`, `score`) VALUES (1,1,1,1,'야생화',1,1565,1168),(2,2,1,1,'좋은 밤',0,1361,0),(3,2,1,2,'좋니',1,1304,773),(4,3,1,1,'너의 모든 순간',1,1082,1178),(5,5,1,1,'어떻게 이별까지 사랑하겠어, 널 사랑하는 거지',1,1496,1170),(6,6,1,1,'모든 날, 모든 순간',1,1559,1168),(7,7,1,1,'좋은 밤',0,991,0),(8,7,1,2,'첫눈처럼 너에게 가겠다',1,1302,773),(9,8,1,1,'너를 만나',1,813,1183),(10,10,1,1,'좋은 날',1,1619,1167),(11,11,2,1,'오리 날다',1,867,1182),(12,12,2,1,'말달리자',1,1355,1172),(13,13,2,1,'좋은 밤',0,1587,0),(14,13,2,2,'예뻤어',1,1301,773),(15,14,2,1,'한 페이지가 될 수 있게',1,1755,1164),(16,16,2,1,'넌 내게 반했어',1,1162,1176),(17,17,2,1,'삐딱하게',1,1259,1174),(18,18,2,1,'비행기',1,1881,1162),(19,19,2,1,'좋은 밤',0,1729,0),(20,19,2,2,'붉은 노을',1,1302,773),(21,20,2,1,'뱅뱅뱅',1,969,1180),(22,21,3,1,'LOVE DIVE',1,3082,1138),(23,22,4,1,'하입 보이',1,1428,1171),(24,22,5,1,'하입 보이',1,3056,1138),(25,22,3,1,'Hype Boy',1,3239,1135),(26,23,4,1,'supernova',0,3609,0),(27,23,5,1,'apt',0,4830,0),(28,23,5,1,'dynamite',0,7912,0),(29,23,6,2,'antifragile',0,2879,0),(30,23,3,2,'Next Level',1,3269,734),(31,24,3,1,'퀸카',1,2438,1151),(32,25,3,1,'Ditto',1,3166,1136);
INSERT INTO `chat_message` (`id`, `game_id`, `player_id`, `round_no`, `kind`, `content`, `sent_at`) VALUES (1,3,4,2,'CHAT','ㅋㅋ 이걸 모르면 안 됨','2026-12-17 18:22:20.989'),(2,3,5,2,'CHAT','ㅋㅋㅋㅋ 1초 컷','2026-12-17 18:22:23.225'),(3,3,5,3,'CHAT','자동완성 때문에','2026-12-17 18:22:39.406');
INSERT INTO `quiz_set_like` (`set_id`, `user_id`, `created_at`) VALUES (1,2,'2026-12-17 18:23:14'),(3,2,'2026-12-17 18:23:14');
INSERT INTO `report` (`id`, `set_id`, `reporter_id`, `reason`, `detail`, `status`, `handled_by`, `handled_at`, `created_at`) VALUES (1,2,2,'WRONG_ANSWER','체험용 신고예요. 처리해 보세요','OPEN',NULL,NULL,'2026-12-17 18:23:14');

UPDATE quiz_set SET play_count = 1, like_count = 1 WHERE id = 1;
UPDATE quiz_set SET play_count = 1, like_count = 0 WHERE id = 2;
UPDATE quiz_set SET play_count = 1, like_count = 1 WHERE id = 3;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 1;
UPDATE song_stat SET plays = 1, correct_1s = 0, correct_2s = 1, correct_4s = 0 WHERE song_id = 2;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 3;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 5;
UPDATE song_stat SET plays = 1, correct_1s = 0, correct_2s = 0, correct_4s = 0 WHERE song_id = 8;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 9;
UPDATE song_stat SET plays = 1, correct_1s = 0, correct_2s = 1, correct_4s = 0 WHERE song_id = 10;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 13;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 15;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 16;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 17;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 18;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 20;
UPDATE song_stat SET plays = 1, correct_1s = 0, correct_2s = 1, correct_4s = 0 WHERE song_id = 24;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 25;
UPDATE song_stat SET plays = 1, correct_1s = 0, correct_2s = 0, correct_4s = 0 WHERE song_id = 33;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 34;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 36;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 37;
UPDATE song_stat SET plays = 1, correct_1s = 0, correct_2s = 1, correct_4s = 0 WHERE song_id = 38;
UPDATE song_stat SET plays = 1, correct_1s = 0, correct_2s = 1, correct_4s = 0 WHERE song_id = 41;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 43;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 45;
UPDATE song_stat SET plays = 1, correct_1s = 0, correct_2s = 0, correct_4s = 0 WHERE song_id = 46;
UPDATE song_stat SET plays = 1, correct_1s = 1, correct_2s = 0, correct_4s = 0 WHERE song_id = 48;
