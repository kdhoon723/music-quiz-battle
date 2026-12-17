-- 20241476-김도훈-(2026-12-17)
-- 음잘알 DB 생성 스크립트. MySQL 8.0.19 이상.
-- 이 파일 다음에 seed.sql 을 실행한다.

CREATE DATABASE IF NOT EXISTS eumjal
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE eumjal;

-- ---------- 회원 ----------

CREATE TABLE users (
  id             BIGINT       NOT NULL AUTO_INCREMENT,
  login_id       VARCHAR(20)  NOT NULL,
  password_hash  CHAR(60)     NOT NULL COMMENT 'BCrypt',
  nickname       VARCHAR(12)  NOT NULL,
  character_code VARCHAR(12)  NOT NULL COMMENT '캐릭터 10개 중 하나(CharacterCode)',
  role           ENUM('USER','ADMIN') NOT NULL DEFAULT 'USER',
  status         ENUM('ACTIVE','SUSPENDED') NOT NULL DEFAULT 'ACTIVE',
  skill_score    INT          NOT NULL DEFAULT 1000 COMMENT '실력 점수',
  created_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_login_at  DATETIME     NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_users_login_id (login_id)
) COMMENT='회원과 관리자';

-- ---------- 곡 ----------

CREATE TABLE song (
  id              BIGINT       NOT NULL AUTO_INCREMENT,
  itunes_track_id BIGINT       NOT NULL,
  title           VARCHAR(200) NOT NULL COMMENT 'iTunes 원래 제목',
  display_title   VARCHAR(200) NOT NULL COMMENT '화면에 보일 제목(대개 한글)',
  title_norm      VARCHAR(200) NOT NULL COMMENT 'display_title 을 정규화한 값. 봇 오답 후보 비교용',
  artist          VARCHAR(200) NOT NULL COMMENT 'iTunes 원래 가수',
  display_artist  VARCHAR(200) NOT NULL,
  artist_id       BIGINT       NOT NULL,
  album           VARCHAR(200) NULL,
  genre           VARCHAR(50)  NOT NULL COMMENT 'iTunes 장르. 한국 노래는 발라드도 K-Pop 으로 온다',
  category        ENUM('BALLAD','IDOL','ETC') NOT NULL DEFAULT 'ETC' COMMENT '봇 취향에 쓰는 분류. 관리자가 고른다',
  release_year    SMALLINT     NULL,
  preview_url     VARCHAR(500) NOT NULL COMMENT '30초 미리듣기 주소. 파일은 저장하지 않는다',
  artwork_url     VARCHAR(500) NOT NULL,
  store_url       VARCHAR(500) NOT NULL COMMENT 'Apple Music 링크',
  country         CHAR(2)      NOT NULL COMMENT '찾은 스토어(US, JP)',
  is_active       BOOLEAN      NOT NULL DEFAULT TRUE COMMENT '미리듣기가 사라지면 끈다',
  created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_song_itunes (itunes_track_id),
  KEY ix_song_artist (artist_id),
  KEY ix_song_category (category)
) COMMENT='iTunes 에서 가져온 곡';

CREATE TABLE song_alias (
  id         BIGINT       NOT NULL AUTO_INCREMENT,
  song_id    BIGINT       NOT NULL,
  alias      VARCHAR(200) NOT NULL COMMENT '정답으로 인정할 제목',
  normalized VARCHAR(200) COLLATE utf8mb4_bin NOT NULL COMMENT '공백·특수문자·대소문자를 지운 값. 채점은 이 값으로 한다',
  PRIMARY KEY (id),
  UNIQUE KEY uk_song_alias (song_id, normalized),
  CONSTRAINT fk_alias_song FOREIGN KEY (song_id) REFERENCES song (id) ON DELETE CASCADE
) COMMENT='모든 문제집에서 쓰는 정답. 관리자가 고친다';

CREATE TABLE song_stat (
  song_id    BIGINT   NOT NULL,
  plays      INT      NOT NULL DEFAULT 0 COMMENT '이 곡을 들은 사람 수(봇 제외)',
  correct_1s INT      NOT NULL DEFAULT 0,
  correct_2s INT      NOT NULL DEFAULT 0,
  correct_4s INT      NOT NULL DEFAULT 0,
  difficulty ENUM('EASY','NORMAL','HARD') NOT NULL DEFAULT 'NORMAL',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (song_id),
  CONSTRAINT fk_stat_song FOREIGN KEY (song_id) REFERENCES song (id) ON DELETE CASCADE
) COMMENT='곡 통계. 판이 끝날 때 갱신한다';

-- ---------- 문제집(화면에서는 "세트") ----------

CREATE TABLE quiz_set (
  id          BIGINT       NOT NULL AUTO_INCREMENT,
  share_code  CHAR(10)     NOT NULL COMMENT '주소에 쓰는 코드. 번호를 차례로 넣어 비공개 세트를 찾지 못하게 한다',
  owner_id    BIGINT       NOT NULL,
  title       VARCHAR(40)  NOT NULL,
  description VARCHAR(200) NOT NULL DEFAULT '',
  is_public   BOOLEAN      NOT NULL DEFAULT FALSE COMMENT 'FALSE 면 링크를 받은 사람만',
  status      ENUM('ACTIVE','HIDDEN','DELETED') NOT NULL DEFAULT 'ACTIVE' COMMENT 'HIDDEN 은 관리자가 숨김',
  play_count  INT          NOT NULL DEFAULT 0,
  like_count  INT          NOT NULL DEFAULT 0,
  forked_from BIGINT       NULL COMMENT '복사해 온 원본',
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_set_share (share_code),
  KEY ix_set_popular (status, is_public, play_count),
  KEY ix_set_recent (status, is_public, created_at),
  CONSTRAINT fk_set_owner FOREIGN KEY (owner_id) REFERENCES users (id),
  CONSTRAINT fk_set_fork FOREIGN KEY (forked_from) REFERENCES quiz_set (id)
) COMMENT='문제집';

CREATE TABLE quiz_set_item (
  id       BIGINT NOT NULL AUTO_INCREMENT,
  set_id   BIGINT NOT NULL,
  song_id  BIGINT NOT NULL,
  order_no INT    NOT NULL,
  start_ms INT    NOT NULL DEFAULT 0 COMMENT '미리듣기 안에서 들려줄 시작 지점',
  PRIMARY KEY (id),
  UNIQUE KEY uk_item_song (set_id, song_id),
  KEY ix_item_order (set_id, order_no),
  CONSTRAINT fk_item_set FOREIGN KEY (set_id) REFERENCES quiz_set (id) ON DELETE CASCADE,
  CONSTRAINT fk_item_song FOREIGN KEY (song_id) REFERENCES song (id),
  CONSTRAINT ck_item_start CHECK (start_ms BETWEEN 0 AND 26000)
) COMMENT='문제집에 담긴 곡';

CREATE TABLE quiz_set_item_alias (
  item_id    BIGINT       NOT NULL,
  normalized VARCHAR(200) COLLATE utf8mb4_bin NOT NULL,
  alias      VARCHAR(100) NOT NULL,
  order_no   TINYINT      NOT NULL,
  PRIMARY KEY (item_id, normalized),
  CONSTRAINT fk_item_alias FOREIGN KEY (item_id) REFERENCES quiz_set_item (id) ON DELETE CASCADE
) COMMENT='만든 사람이 넣은 정답. 이 문제집에서만 쓴다. 모두가 쓰는 정답은 song_alias';

CREATE TABLE quiz_set_tag (
  set_id BIGINT      NOT NULL,
  tag    VARCHAR(20) NOT NULL,
  PRIMARY KEY (set_id, tag),
  KEY ix_tag (tag),
  CONSTRAINT fk_tag_set FOREIGN KEY (set_id) REFERENCES quiz_set (id) ON DELETE CASCADE
) COMMENT='문제집 태그';

CREATE TABLE quiz_set_like (
  set_id     BIGINT   NOT NULL,
  user_id    BIGINT   NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (set_id, user_id),
  KEY ix_like_user (user_id, created_at),
  CONSTRAINT fk_like_set FOREIGN KEY (set_id) REFERENCES quiz_set (id) ON DELETE CASCADE,
  CONSTRAINT fk_like_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) COMMENT='문제집 좋아요';

CREATE TABLE report (
  id          BIGINT       NOT NULL AUTO_INCREMENT,
  set_id      BIGINT       NOT NULL,
  reporter_id BIGINT       NOT NULL,
  reason      ENUM('TITLE','WRONG_ANSWER','SPAM','ETC') NOT NULL,
  detail      VARCHAR(200) NOT NULL DEFAULT '',
  status      ENUM('OPEN','HIDDEN','REJECTED') NOT NULL DEFAULT 'OPEN',
  handled_by  BIGINT       NULL COMMENT '처리한 관리자',
  handled_at  DATETIME     NULL,
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_report_once (set_id, reporter_id),
  KEY ix_report_status (status, created_at),
  CONSTRAINT fk_report_set FOREIGN KEY (set_id) REFERENCES quiz_set (id),
  CONSTRAINT fk_report_user FOREIGN KEY (reporter_id) REFERENCES users (id),
  CONSTRAINT fk_report_admin FOREIGN KEY (handled_by) REFERENCES users (id)
) COMMENT='문제집 신고';

-- ---------- 봇 ----------

CREATE TABLE bot_profile (
  id             BIGINT       NOT NULL AUTO_INCREMENT,
  name           VARCHAR(12)  NOT NULL,
  persona        VARCHAR(100) NOT NULL COMMENT '고르는 화면에 보일 소개',
  character_code VARCHAR(12)  NOT NULL,
  skill_1s       TINYINT      NOT NULL COMMENT '1초에 맞힐 확률(%)',
  skill_2s       TINYINT      NOT NULL,
  skill_4s       TINYINT      NOT NULL,
  fav_category   ENUM('BALLAD','IDOL','ETC') NULL COMMENT '좋아하는 song.category',
  fav_bonus      TINYINT      NOT NULL DEFAULT 0 COMMENT '좋아하는 분류면 더할 확률(%p)',
  wrong_rate     TINYINT      NOT NULL DEFAULT 30 COMMENT '모를 때 틀린 답이라도 칠 확률(%)',
  speed_min_ms   INT          NOT NULL COMMENT '듣고 떠올리는 데 걸리는 시간',
  speed_max_ms   INT          NOT NULL,
  chattiness     TINYINT      NOT NULL COMMENT '대사를 말할 확률(%)',
  is_active      BOOLEAN      NOT NULL DEFAULT TRUE,
  PRIMARY KEY (id),
  UNIQUE KEY uk_bot_name (name),
  CONSTRAINT ck_bot_skill CHECK (skill_1s BETWEEN 0 AND 100 AND skill_2s BETWEEN skill_1s AND 100 AND skill_4s BETWEEN skill_2s AND 100),
  CONSTRAINT ck_bot_speed CHECK (speed_min_ms BETWEEN 0 AND speed_max_ms AND speed_max_ms <= 10000)
) COMMENT='봇 성격과 실력';

CREATE TABLE bot_line (
  id           BIGINT       NOT NULL AUTO_INCREMENT,
  bot_id       BIGINT       NOT NULL,
  trigger_type ENUM('JOIN','GREET','ROUND_START','KNOW','LOST','OFF_GENRE','WRONG','CORRECT_FAST','CORRECT_LATE','OTHER_FIRST','PRAISE','NOBODY','GAME_WIN','GAME_LAST','CALLED','LAUGH') NOT NULL,
  content      VARCHAR(100) NOT NULL COMMENT '{nickname}, {artist}, {stage} 를 채워 쓴다',
  PRIMARY KEY (id),
  KEY ix_line_trigger (bot_id, trigger_type),
  CONSTRAINT fk_line_bot FOREIGN KEY (bot_id) REFERENCES bot_profile (id) ON DELETE CASCADE
) COMMENT='봇 대사';

-- ---------- 방과 판 ----------

CREATE TABLE room (
  id            BIGINT      NOT NULL AUTO_INCREMENT,
  code          CHAR(4)     NOT NULL,
  active_code   CHAR(4)     GENERATED ALWAYS AS (IF(status = 'CLOSED', NULL, code)) STORED COMMENT '열린 방끼리만 코드가 겹치지 않게 한다',
  host_user_id  BIGINT      NULL COMMENT '손님이 만든 방이면 NULL',
  host_nickname VARCHAR(12) NOT NULL COMMENT '링크 미리보기에 쓴다',
  set_id        BIGINT      NOT NULL,
  song_count    TINYINT     NOT NULL DEFAULT 10,
  stage_mode    ENUM('ONE','FULL') NOT NULL DEFAULT 'FULL' COMMENT 'ONE 은 1초만, FULL 은 1·2·4초',
  answer_mode   ENUM('TEXT','CHOICE') NOT NULL DEFAULT 'TEXT',
  bot_level     ENUM('EASY','NORMAL','HARD') NOT NULL DEFAULT 'NORMAL',
  show_wrong    BOOLEAN     NOT NULL DEFAULT TRUE COMMENT '틀린 답 같이 보기',
  status        ENUM('WAITING','PLAYING','CLOSED') NOT NULL DEFAULT 'WAITING',
  created_at    DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  closed_at     DATETIME    NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_room_active_code (active_code),
  KEY ix_room_created (created_at),
  CONSTRAINT fk_room_host FOREIGN KEY (host_user_id) REFERENCES users (id),
  CONSTRAINT fk_room_set FOREIGN KEY (set_id) REFERENCES quiz_set (id)
) COMMENT='대결 방. 참가자와 진행 상태는 서버 메모리에 둔다';

CREATE TABLE game (
  id          BIGINT   NOT NULL AUTO_INCREMENT,
  room_id     BIGINT   NULL COMMENT '혼자 연습이면 NULL',
  set_id      BIGINT   NOT NULL,
  rematch_of  BIGINT   NULL COMMENT '한 판 더로 이어진 앞 판',
  song_count  TINYINT  NOT NULL,
  stage_mode  ENUM('ONE','FULL') NOT NULL COMMENT '방 설정은 판마다 바뀔 수 있어 시작할 때 값을 남긴다',
  answer_mode ENUM('TEXT','CHOICE') NOT NULL,
  share_code  CHAR(10) NOT NULL COMMENT '결과 링크 주소',
  started_at  DATETIME NOT NULL,
  ended_at    DATETIME NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_game_share (share_code),
  KEY ix_game_set (set_id, room_id, song_count),
  KEY ix_game_ended (ended_at),
  CONSTRAINT fk_game_room FOREIGN KEY (room_id) REFERENCES room (id),
  CONSTRAINT fk_game_set FOREIGN KEY (set_id) REFERENCES quiz_set (id),
  CONSTRAINT fk_game_rematch FOREIGN KEY (rematch_of) REFERENCES game (id)
) COMMENT='끝까지 한 판. 끝난 뒤 한 번에 저장한다';

CREATE TABLE game_player (
  id             BIGINT      NOT NULL AUTO_INCREMENT,
  game_id        BIGINT      NOT NULL,
  player_type    ENUM('USER','GUEST','BOT') NOT NULL,
  user_id        BIGINT      NULL,
  bot_id         BIGINT      NULL,
  nickname       VARCHAR(12) NOT NULL,
  character_code VARCHAR(12) NOT NULL,
  total_score    INT         NOT NULL,
  correct_count  TINYINT     NOT NULL,
  rank_no        TINYINT     NOT NULL,
  skill_delta    INT         NOT NULL DEFAULT 0 COMMENT '이 판으로 바뀐 실력 점수(회원만)',
  PRIMARY KEY (id),
  UNIQUE KEY uk_player_user (game_id, user_id),
  UNIQUE KEY uk_player_bot (game_id, bot_id),
  KEY ix_player_user (user_id, game_id),
  CONSTRAINT fk_player_game FOREIGN KEY (game_id) REFERENCES game (id) ON DELETE CASCADE,
  CONSTRAINT fk_player_user FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_player_bot FOREIGN KEY (bot_id) REFERENCES bot_profile (id),
  CONSTRAINT ck_player_type CHECK (
    (player_type = 'USER' AND user_id IS NOT NULL AND bot_id IS NULL) OR
    (player_type = 'GUEST' AND user_id IS NULL AND bot_id IS NULL) OR
    (player_type = 'BOT' AND user_id IS NULL AND bot_id IS NOT NULL))
) COMMENT='판에 참가한 회원·손님·봇';

CREATE TABLE game_round (
  id       BIGINT  NOT NULL AUTO_INCREMENT,
  game_id  BIGINT  NOT NULL,
  round_no TINYINT NOT NULL,
  song_id  BIGINT  NOT NULL COMMENT '문제집이 나중에 바뀌어도 기록이 남게 곡을 직접 가리킨다',
  start_ms INT     NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_round_no (game_id, round_no),
  KEY ix_round_song (song_id),
  CONSTRAINT fk_round_game FOREIGN KEY (game_id) REFERENCES game (id) ON DELETE CASCADE,
  CONSTRAINT fk_round_song FOREIGN KEY (song_id) REFERENCES song (id)
) COMMENT='판에서 나온 문제';

CREATE TABLE answer_log (
  id         BIGINT       NOT NULL AUTO_INCREMENT,
  round_id   BIGINT       NOT NULL,
  player_id  BIGINT       NOT NULL,
  stage_sec  TINYINT      NOT NULL COMMENT '1, 2, 4',
  input_text VARCHAR(100) NOT NULL,
  is_correct BOOLEAN      NOT NULL,
  elapsed_ms INT          NOT NULL COMMENT '그 단계 재생이 시작된 뒤 걸린 시간',
  score      SMALLINT     NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  KEY ix_answer_round (round_id, player_id),
  KEY ix_answer_player (player_id),
  CONSTRAINT fk_answer_round FOREIGN KEY (round_id) REFERENCES game_round (id) ON DELETE CASCADE,
  CONSTRAINT fk_answer_player FOREIGN KEY (player_id) REFERENCES game_player (id) ON DELETE CASCADE,
  CONSTRAINT ck_answer_stage CHECK (stage_sec IN (1, 2, 4))
) COMMENT='제출한 답 전부. 오답 피드도 여기서 만든다';

CREATE TABLE chat_message (
  id        BIGINT       NOT NULL AUTO_INCREMENT,
  game_id   BIGINT       NOT NULL,
  player_id BIGINT       NOT NULL,
  round_no  TINYINT      NOT NULL,
  kind      ENUM('CHAT','REACTION') NOT NULL,
  content   VARCHAR(100) NOT NULL,
  sent_at   DATETIME(3)  NOT NULL,
  PRIMARY KEY (id),
  KEY ix_chat_game (game_id, sent_at),
  CONSTRAINT fk_chat_game FOREIGN KEY (game_id) REFERENCES game (id) ON DELETE CASCADE,
  CONSTRAINT fk_chat_player FOREIGN KEY (player_id) REFERENCES game_player (id) ON DELETE CASCADE
) COMMENT='판 중에 나눈 채팅과 반응';
