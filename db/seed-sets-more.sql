-- 20241476-김도훈-(2026-12-18)
-- 다섯 번째부터의 기본 세트. scripts/default-sets.mjs 가 만든 파일이라 직접 고치지 않는다.
-- seed-sets.sql 다음에 넣는다. 이미 쓰고 있는 DB 에도 그대로 넣을 수 있다(기존 세트와 곡은 바꾸지 않는다).
-- 중간에 실패하면 반만 들어가지 않게 한 트랜잭션으로 넣는다. 두 번 넣으면 첫 세트에서 막힌다.
USE eumjal;
START TRANSACTION;

SET @owner = (SELECT id FROM users WHERE login_id = 'eumjal');


-- 2000년대 가요 명곡
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultse5', @owner, '2000년대 가요 명곡', 'MP3 플레이어에 꼭 있던 노래들이에요. 전주만 들어도 그 시절이 떠올라요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '2000년대');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '가요');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '보통');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1061506229, 'No.1', 'No.1', 'no1', 'BoA', '보아', 74066466, 'NO.1 - The 2nd Album', 'K-Pop', 'IDOL', 2002, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/74/03/f4/7403f4da-fda6-0df1-3b0e-badc91baf2ba/mzaf_1299857761481147450.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music5/v4/65/e8/71/65e8711b-dc79-e1c6-1f35-9d2176b22c71/BoA_No1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/no-1/1061506217?i=1061506229&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'No.1' AS alias, 'no1' AS normalized UNION ALL SELECT @song_id, '넘버 원', '넘버원') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1397154168, '10 Minutes', '10 Minutes', '10minutes', 'Lee Hyori', '이효리', 464985628, 'Stylish...', 'K-Pop', 'IDOL', 2003, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/7a/0a/00/7a0a00df-bac2-e413-e671-0e6bf536c14d/mzaf_12805257667504683425.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/10/e3/f5/10e3f5e5-bce5-1735-8f50-89343d802d00/cover-_Stylish.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/10-minutes/1397154164?i=1397154168&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '10 Minutes' AS alias, '10minutes' AS normalized UNION ALL SELECT @song_id, '텐 미닛', '텐미닛' UNION ALL SELECT @song_id, '10분', '10분') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1328814824, 'Passion', '열정', '열정', 'SE7EN', '세븐', 6343223, 'Must Listen', 'K-Pop', 'IDOL', 2004, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/a2/15/f9/a215f985-68a4-360b-f2e7-dbff33f50eb9/mzaf_16582111685717251453.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music128/v4/c7/8e/f6/c78ef699-de42-16a4-2fc1-cf81a6b0bb59/8806197904570.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/passion/1328814823?i=1328814824&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '열정' AS alias, '열정' AS normalized UNION ALL SELECT @song_id, 'Passion', 'passion') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1802818369, 'With Me', 'With Me', 'withme', 'Wheesung', '휘성', 306908099, 'It''s Real', 'R&B／ソウル', 'IDOL', 2003, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ec/e1/50/ece150c6-3131-fb49-f776-9f6815ff48af/mzaf_11181969820735998025.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/36/bf/ed/36bfed9f-85f7-ff97-aeba-2fde6f4c9761/8806197912476_cover.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/with-me/1802818362?i=1802818369&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'With Me' AS alias, 'withme' AS normalized UNION ALL SELECT @song_id, '위드 미', '위드미') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1491295705, '한 남자', '한 남자', '한남자', 'Kim Jong Kook', '김종국', 578548964, 'Evolution', 'K-Pop', 'IDOL', 2004, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/29/e8/fa/29e8fa24-4d01-48fb-be72-6d5a27c4d7d5/mzaf_18251420408045739933.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music113/v4/20/64/16/20641689-9773-35a0-4932-cee44a42585d/resize-001.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%ED%95%9C-%EB%82%A8%EC%9E%90/1491295699?i=1491295705&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '한 남자' AS alias, '한남자' AS normalized UNION ALL SELECT @song_id, 'one man', 'oneman') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1655107915, 'Crazy (feat. Eric)', '미쳤어', '미쳤어', 'Son Dam Bi', '손담비', 394441259, 'Mini Album, Vol. 2 - EP', 'K-Pop', 'IDOL', 2008, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/68/34/bc/6834bccc-ba81-f8f0-4538-2338c489e0f5/mzaf_860940314154685123.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/fa/5a/ae/fa5aae74-dff7-741c-4e69-428089be38c8/cover_KAS238001_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/crazy-feat-eric/1655107913?i=1655107915&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '미쳤어' AS alias, '미쳤어' AS normalized UNION ALL SELECT @song_id, 'Crazy', 'crazy') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1698682668, 'So Hot', 'So Hot', 'sohot', 'Wonder Girls', '원더걸스', 289029151, 'So Hot - EP', 'K-Pop', 'IDOL', 2008, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/df/b7/d6/dfb7d6cf-fbb4-2e82-20de-237e36dc7358/mzaf_7809754123802118378.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/8e/c7/12/8ec71207-3464-4350-9106-8da1088b1b02/8804775030291_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/so-hot/1698682666?i=1698682668&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'So Hot' AS alias, 'sohot' AS normalized UNION ALL SELECT @song_id, '쏘 핫', '쏘핫' UNION ALL SELECT @song_id, '소핫', '소핫') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (854915055, 'Genie', '소원을 말해봐', '소원을말해봐', 'Girls'' Generation', '소녀시대', 357463500, 'Genie - EP', 'Dance', 'IDOL', 2009, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/4b/17/62/4b17625d-23d5-fbd4-f6f4-0ea5143d64bf/mzaf_17129596999481410519.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/02/5f/0c/025f0c9a-6346-ed15-e7c3-055c442ac580/asset.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/genie/854915051?i=854915055&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '소원을 말해봐' AS alias, '소원을말해봐' AS normalized UNION ALL SELECT @song_id, 'Genie', 'genie' UNION ALL SELECT @song_id, '지니', '지니') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1333032325, 'Last Farewell', '마지막 인사', '마지막인사', 'BIGBANG', '빅뱅', 318754656, 'Hot Issue - EP', 'K-Pop', 'IDOL', 2007, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/aa/aa/1d/aaaa1dc1-4bee-411e-c547-219b379d72c1/mzaf_17081404318297359551.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music128/v4/90/2c/70/902c7072-de6e-a65e-194a-4ab2962cc279/edit_54229276_1443664824989_1_600x600.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/last-farewell/1333032316?i=1333032325&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '마지막 인사' AS alias, '마지막인사' AS normalized UNION ALL SELECT @song_id, 'Last Farewell', 'lastfarewell') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1339060468, 'Fire', 'Fire', 'fire', '2NE1', '2NE1', 329155759, '2NE1 1st Mini Album', 'K-Pop', 'IDOL', 2009, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/d8/7c/cf/d87ccf14-2a5c-d59c-9ee5-c8567042e3ac/mzaf_4855774095911635485.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/ad/54/17/ad54177e-3f63-2e84-67f0-640627feeb97/8806384562958.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/fire/1339060465?i=1339060468&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Fire' AS alias, 'fire' AS normalized UNION ALL SELECT @song_id, '파이어', '파이어') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1062475773, 'Rising Sun', 'Rising Sun', 'risingsun', 'TVXQ!', '동방신기', 540125745, 'Rising Sun - 2nd Album', 'K-Pop', 'IDOL', 2005, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/fe/e1/1f/fee11f0b-577e-809d-da57-ad5ed1286593/mzaf_10294497680196176930.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music7/v4/4d/ea/e6/4deae60f-0602-3c6c-3b3a-aaf5da0a9f6a/8011132.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/rising-sun/1062475770?i=1062475773&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Rising Sun' AS alias, 'risingsun' AS normalized UNION ALL SELECT @song_id, '순수', '순수' UNION ALL SELECT @song_id, '라이징 선', '라이징선') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1610285638, 'Fly', 'Fly', 'fly', 'Epik High', '에픽하이', 139334133, 'Black Swan Songs (Repackage)', 'K-Pop', 'IDOL', 2005, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/24/16/3d/24163d2a-8bea-cb5a-4dbd-36289f0f65bc/mzaf_17943372317741153993.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/f6/8e/53/f68e53cb-4323-ef18-21c7-6c8ecf2fcb7d/8809114100833_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/fly/1610285618?i=1610285638&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Fly' AS alias, 'fly' AS normalized UNION ALL SELECT @song_id, '플라이', '플라이') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);

-- 2010년대 K-Pop 히트
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultse6', @owner, '2010년대 K-Pop 히트', '음악방송 1위를 휩쓸던 노래들이에요. 처음이라면 여기서 시작해 보세요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '2010년대');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '아이돌');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '쉬움');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1515640822, 'Bar Bar Bar', '빠빠빠', '빠빠빠', 'Crayon Pop', '크레용팝', 695312695, 'Evolution Pop_Vol. 1', 'Dance', 'IDOL', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/6c/80/a9/6c80a9e8-c3b8-ab40-26c0-aee3185fa5d3/mzaf_13776737685528414411.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/66/1b/d4/661bd491-7c95-08b7-33c2-feb192cce253/8809596466021.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/bar-bar-bar/1515640811?i=1515640822&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '빠빠빠' AS alias, '빠빠빠' AS normalized UNION ALL SELECT @song_id, 'Bar Bar Bar', 'barbarbar') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1445151352, 'Gentleman', '젠틀맨', '젠틀맨', 'PSY', '싸이', 554290495, 'Gentleman - Single', 'Pop', 'IDOL', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/77/03/39/7703394e-01e5-c92c-9d27-0230165c0f6c/mzaf_12471215859757514803.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/da/68/20/da682064-b4ff-36a7-3ca1-f9706f0553e3/00602537388455.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/gentleman/1445151341?i=1445151352&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '젠틀맨' AS alias, '젠틀맨' AS normalized UNION ALL SELECT @song_id, 'Gentleman', 'gentleman') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1078504362, 'NoNoNo', 'NoNoNo', 'nonono', 'Apink', '에이핑크', 482854746, 'Secret Garden - EP', 'K-Pop', 'IDOL', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/c3/5d/a1/c35da181-09f8-954f-a400-87c9270e5e89/mzaf_5769828058038053690.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music69/v4/d6/0d/1b/d60d1b15-5690-1c70-1474-34ec29e277ee/COVER-_RGB.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/nonono/1078504175?i=1078504362&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'NoNoNo' AS alias, 'nonono' AS normalized UNION ALL SELECT @song_id, '노노노', '노노노') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (901251398, 'Touch My Body', 'Touch My Body', 'touchmybody', 'SISTAR', '씨스타', 380432623, 'TOUCH N MOVE - EP', 'K-Pop', 'IDOL', 2014, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/93/7d/db/937ddbb9-403d-9b73-c824-ddc52c03f7b3/mzaf_12042365554944687811.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/8c/17/4a/8c174ac5-6f41-0dc6-2c46-8064fca110b5/KM0002837-_-0721.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/touch-my-body/901251388?i=901251398&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Touch My Body' AS alias, 'touchmybody' AS normalized UNION ALL SELECT @song_id, '터치마이바디', '터치마이바디') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1453486569, 'Something', 'Something', 'something', 'Girl''s Day', '걸스데이', 429348919, '걸스데이 미니앨범 3집 - EP', 'K-Pop', 'IDOL', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/08/b2/6e/08b26e6d-f4ca-dd49-2d02-f87ee48d8eed/mzaf_8241175735916319909.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/3d/72/9b/3d729baa-dc4d-0b6c-ed4e-fbc42b8086a3/8804775053306.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/something/1453486567?i=1453486569&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Something' AS alias, 'something' AS normalized UNION ALL SELECT @song_id, '썸씽', '썸씽' UNION ALL SELECT @song_id, '섬띵', '섬띵') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1754048194, 'Rough', '시간을 달려서', '시간을달려서', 'GFRIEND', '여자친구', 958416186, 'SNOWFLAKE', 'K-Pop', 'IDOL', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/50/50/13/5050137b-41da-7682-903b-0d8b1c7cc6f2/mzaf_18070415967583544992.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/76/af/a1/76afa134-530e-07f2-2a00-2ea26645c5dc/8804775068362_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/rough/1754048179?i=1754048194&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '시간을 달려서' AS alias, '시간을달려서' AS normalized UNION ALL SELECT @song_id, 'Rough', 'rough') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (854908245, 'Growl', '으르렁', '으르렁', 'EXO', 'EXO', 657630070, 'The 1st Album ''XOXO'' (Repackage)', 'K-Pop', 'IDOL', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/5c/4a/33/5c4a33ea-7ac7-e4f7-3416-7f7f64f2f26f/mzaf_13482719509545056838.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/3a/10/77/3a1077bc-cfb4-dc63-eb69-bf8bc7d7245e/asset.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/growl/854908236?i=854908245&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '으르렁' AS alias, '으르렁' AS normalized UNION ALL SELECT @song_id, 'Growl', 'growl') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1569282316, 'Energetic', '에너제틱', '에너제틱', 'Wanna One', '워너원', 1268507013, '1X1=1 (To Be One) - EP', 'K-Pop', 'IDOL', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview115/v4/8b/fa/f1/8bfaf1d8-f8df-e3b8-eeb5-6be14ff22b3e/mzaf_4992612884868082719.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/ee/45/55/ee455550-9368-fc09-82ff-7f506a240a70/8809534466557_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/energetic/1569282309?i=1569282316&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '에너제틱' AS alias, '에너제틱' AS normalized UNION ALL SELECT @song_id, 'Energetic', 'energetic') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1448462666, 'LOVE SCENARIO', '사랑을 했다', '사랑을했다', 'iKON', 'iKON', 1044506362, 'NEW KIDS REPACKAGE : THE NEW KIDS', 'K-Pop', 'IDOL', 2018, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/26/5d/0d/265d0dfb-476d-0491-69b5-a32ee86bf0cf/mzaf_14670940030823119885.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/63/0e/10/630e10d9-c5f5-f4b6-d583-8ef5d6ad4af9/IKON_THENEWKIDS_DS-cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/love-scenario/1448462663?i=1448462666&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '사랑을 했다' AS alias, '사랑을했다' AS normalized UNION ALL SELECT @song_id, 'LOVE SCENARIO', 'lovescenario') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1222795860, 'REALLY REALLY', 'REALLY REALLY', 'reallyreally', 'WINNER', '위너', 908222845, 'FATE NUMBER FOR - Single', 'K-Pop', 'IDOL', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/44/0b/8d/440b8dcb-af76-7cd0-bef3-3234010b8bef/mzaf_13169077563093038797.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/c1/e4/c3/c1e4c3dd-c227-4aa0-9e9c-4ad079795945/WINNER_DIGITAL_COVER_final_L.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/really-really/1222795857?i=1222795860&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'REALLY REALLY' AS alias, 'reallyreally' AS normalized UNION ALL SELECT @song_id, '릴리 릴리', '릴리릴리') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1556641866, 'Be Mine', '내꺼하자', '내꺼하자', 'INFINITE', '인피니트', 407674485, 'Over the Top', 'K-Pop', 'IDOL', 2011, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/8f/eb/fc/8febfc70-5ed1-d366-2b13-fe50e4960140/mzaf_9356210024540634310.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/7b/e8/1c/7be81cb4-d691-b330-365b-37499b445025/6._1_Over_The_TOP_cover_3000x3000.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/be-mine/1556641534?i=1556641866&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '내 꺼 하자' AS alias, '내꺼하자' AS normalized UNION ALL SELECT @song_id, 'Be Mine', 'bemine') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1343103406, 'Fiction', '픽션', '픽션', 'BEAST', '비스트', 424366185, 'Fiction and Fact', 'K-Pop', 'IDOL', 2011, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/8b/3f/b6/8b3fb6d6-dbd4-1576-9398-9bb5c2a87536/mzaf_12088744223166017090.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music118/v4/0b/d4/ae/0bd4ae40-8eee-de14-8fe5-621a9f192911/Fiction_And_Fact.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/fiction/1343103404?i=1343103406&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '픽션' AS alias, '픽션' AS normalized UNION ALL SELECT @song_id, 'Fiction', 'fiction') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (854891852, 'Lucifer', 'Lucifer', 'lucifer', 'SHINee', '샤이니', 433371033, 'The 2nd Album ''Lucifer''', 'K-Pop', 'IDOL', 2010, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/2e/0e/33/2e0e33b7-bb18-5fc9-3390-d11bbadd14ae/mzaf_15302529939305948913.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/2a/fd/d3/2afdd3a5-d6bd-4a95-87dc-dab7d8aedb1c/asset.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/lucifer/854891682?i=854891852&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Lucifer' AS alias, 'lucifer' AS normalized UNION ALL SELECT @song_id, '루시퍼', '루시퍼') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);

-- 2020년대 K-Pop
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultse7', @owner, '2020년대 K-Pop', '요즘 차트에서 빠지지 않는 노래들이에요. 아이돌 고인물 봇이 특히 강해요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '2020년대');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '아이돌');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '보통');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1639416903, 'After LIKE', 'After LIKE', 'afterlike', 'IVE', '아이브', 1594159996, 'After LIKE - Single', 'K-Pop', 'IDOL', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/af/78/11/af78116e-4e31-2cf6-faf6-e62ca99d7196/mzaf_4773771462355548204.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/01/f5/0a/01f50af1-89da-cb51-a809-c613600451e9/196925429900.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/after-like/1639416895?i=1639416903&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'After LIKE' AS alias, 'afterlike' AS normalized UNION ALL SELECT @song_id, '애프터라이크', '애프터라이크') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1659513445, 'OMG', 'OMG', 'omg', 'NewJeans', '뉴진스', 1635469693, 'NewJeans ''OMG'' - Single', 'K-Pop', 'IDOL', 2023, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/a7/d4/4a/a7d44a6d-0044-36dc-4061-a90fb469c849/mzaf_14382190698601624004.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music113/v4/48/96/08/4896085e-b550-cb0a-3e5b-1f203521cb82/196922265464_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/omg/1659513441?i=1659513445&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'OMG' AS alias, 'omg' AS normalized UNION ALL SELECT @song_id, '오엠지', '오엠지' UNION ALL SELECT @song_id, '오마이갓', '오마이갓') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1772214981, 'Whiplash', 'Whiplash', 'whiplash', 'aespa', '에스파', 1540251304, 'Whiplash - The 5th Mini Album - EP', 'K-Pop', 'IDOL', 2024, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/7d/1b/a1/7d1ba15e-19fb-0411-e503-61e4379abd10/mzaf_16342830676435185944.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/d5/c1/f5/d5c1f505-f588-775f-df05-c672a8ec22e9/888735949562_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/whiplash/1772214980?i=1772214981&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Whiplash' AS alias, 'whiplash' AS normalized UNION ALL SELECT @song_id, '위플래시', '위플래시' UNION ALL SELECT @song_id, '위플래쉬', '위플래쉬') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1761642444, 'Perfect Night', 'Perfect Night', 'perfectnight', 'LE SSERAFIM', '르세라핌', 1616740364, 'Perfect Night (for FEARNOT) - Single', 'K-Pop', 'IDOL', 2023, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/58/09/b7/5809b76c-cf23-6f73-e59f-da9f261f897c/mzaf_2722354657490464743.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/b8/e2/30/b8e23002-a471-8c94-4299-7047ec43dd9a/198704098123_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/perfect-night/1761642217?i=1761642444&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Perfect Night' AS alias, 'perfectnight' AS normalized UNION ALL SELECT @song_id, '퍼펙트나이트', '퍼펙트나이트') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1644440670, 'Pink Venom', 'Pink Venom', 'pinkvenom', 'BLACKPINK', '블랙핑크', 1141774019, 'BORN PINK', 'K-Pop', 'IDOL', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/68/97/2e/68972e9a-825e-e4df-3571-4f22c9f24ef0/mzaf_14093632812848657738.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/94/b6/96/94b696c4-63be-8196-cae6-1f81be0a4cbe/22UM1IM01017.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/pink-venom/1644440668?i=1644440670&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Pink Venom' AS alias, 'pinkvenom' AS normalized UNION ALL SELECT @song_id, '핑크베놈', '핑크베놈') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1627575769, 'Butter', 'Butter', 'butter', 'BTS', '방탄소년단', 883131348, 'Proof', 'K-Pop', 'IDOL', 2021, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/80/c8/46/80c84615-efb7-b538-d818-226cf7803358/mzaf_11498582023380901573.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/f7/68/9c/f7689ce3-6d41-60cd-62d2-57a91ddf5b9d/196922067341_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/butter/1627573936?i=1627575769&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Butter' AS alias, 'butter' AS normalized UNION ALL SELECT @song_id, '버터', '버터') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1802482389, 'Nxde', 'Nxde', 'nxde', 'i-dle', '(여자)아이들', 1378887586, 'I love - EP', 'K-Pop', 'IDOL', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/6e/0e/2d/6e0e2d82-0d88-d64a-0896-a9a256987ede/mzaf_14643312620799506490.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/1b/d6/16/1bd61685-ddd6-e982-c686-61f669354dad/196922202544.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/nxde/1802482388?i=1802482389&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Nxde' AS alias, 'nxde' AS normalized UNION ALL SELECT @song_id, '누드', '누드') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1711740155, 'Discord', '고민중독', '고민중독', 'QWER', 'QWER', 1711739664, '1st Single Album ''Harmony from Discord'' - EP', 'K-Pop', 'IDOL', 2023, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/d1/47/54/d14754a4-05fc-eac8-3918-77352c77f395/mzaf_997215286308469551.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/57/1b/2b/571b2b61-77b0-03b4-fa64-fdfef50beaad/cover_KM0018677_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/discord/1711740153?i=1711740155&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '고민중독' AS alias, '고민중독' AS normalized UNION ALL SELECT @song_id, 'Discord', 'discord') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1702800318, 'Get A Guitar', 'Get A Guitar', 'getaguitar', 'RIIZE', '라이즈', 1702435257, 'Get A Guitar - Single', 'K-Pop', 'IDOL', 2023, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ff/11/a0/ff11a013-8cbf-1aa2-50fc-8b0ef84d9061/mzaf_15511379780054688958.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/f0/5d/f4/f05df46a-3490-6b6e-19b7-64ca0d33448a/888735944888.png/100x100bb.jpg', 'https://music.apple.com/jp/album/get-a-guitar/1702800317?i=1702800318&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Get A Guitar' AS alias, 'getaguitar' AS normalized UNION ALL SELECT @song_id, '겟어기타', '겟어기타') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1694484118, 'In Bloom', 'In Bloom', 'inbloom', 'ZEROBASEONE', '제로베이스원', 1693315406, 'YOUTH IN THE SHADE - EP', 'K-Pop', 'IDOL', 2023, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/b2/b4/31/b2b43189-00e6-1168-419c-a36ca503ab03/mzaf_15090784475278809828.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/88/54/86/88548618-63ed-4bf1-65dd-51fb0d4f2d57/888272119350_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/in-bloom/1694484106?i=1694484118&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'In Bloom' AS alias, 'inbloom' AS normalized UNION ALL SELECT @song_id, '인 블룸', '인블룸') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1737962890, 'SHEESH', 'SHEESH', 'sheesh', 'BABYMONSTER', '베이비몬스터', 1715981813, 'BABYMONS7ER - EP', 'K-Pop', 'IDOL', 2024, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/e8/0e/20/e80e2080-c1e6-f616-bec0-82fbd530da09/mzaf_402899695312688427.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/fb/68/85/fb68856f-4965-5d30-78ea-fe6bb261f4ff/3000px.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/sheesh/1737962888?i=1737962890&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'SHEESH' AS alias, 'sheesh' AS normalized UNION ALL SELECT @song_id, '쉬시', '쉬시' UNION ALL SELECT @song_id, '쉬쉬', '쉬쉬') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1738879851, 'Dun Dun Dance', 'Dun Dun Dance', 'dundundance', 'OH MY GIRL', '오마이걸', 987326929, 'Dear OHMYGIRL - EP', 'K-Pop', 'IDOL', 2021, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/b5/76/f6/b576f6db-36d5-4f8d-a6be-8ed70f4ee9b4/mzaf_16410702095040266604.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/96/2a/19/962a193a-1671-2799-2dbe-260335b8845a/cover_KM0019648_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/dun-dun-dance/1738879720?i=1738879851&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Dun Dun Dance' AS alias, 'dundundance' AS normalized UNION ALL SELECT @song_id, '던 던 댄스', '던던댄스') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1608255955, 'Thunderous', '소리꾼', '소리꾼', 'Stray Kids', '스트레이 키즈', 1304823362, 'NOEASY', 'Dance', 'IDOL', 2021, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/57/60/33/57603338-54d5-957b-cba3-d30fbe9acbfe/mzaf_15484077720071427614.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/af/dc/2b/afdc2b64-deb3-cf5f-84e2-c43be4105636/192641939495_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/thunderous/1608255571?i=1608255955&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '소리꾼' AS alias, '소리꾼' AS normalized UNION ALL SELECT @song_id, 'Thunderous', 'thunderous') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1715939931, 'Drama', 'Drama', 'drama', 'aespa', '에스파', 1540251304, 'Drama - The 4th Mini Album', 'K-Pop', 'IDOL', 2023, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/1f/dc/9b/1fdc9b25-04dd-515c-b5da-8dc132ed39b6/mzaf_5682330302212897053.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/f7/f0/5c/f7f05ce4-e5a4-900d-e087-1dd9668b2b34/888735945939.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/drama/1715939930?i=1715939931&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Drama' AS alias, 'drama' AS normalized UNION ALL SELECT @song_id, '드라마', '드라마') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 13, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1702810042, 'Love Lee', 'Love Lee', 'lovelee', 'AKMU', '악뮤', 747306596, 'Love Lee - Single', 'Dance', 'IDOL', 2023, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/75/42/8e/75428efd-bf7c-922a-253a-dcc9f812eddc/mzaf_9614853286254962096.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/7f/ca/13/7fca1315-9134-7937-b159-367bbed08dfa/AKMU_LoveLee_Cover_4000x4000.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/love-lee/1702810041?i=1702810042&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Love Lee' AS alias, 'lovelee' AS normalized UNION ALL SELECT @song_id, '러브 리', '러브리') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 14, 0);

-- 남자 아이돌 칼군무 메들리
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultse8', @owner, '남자 아이돌 칼군무 메들리', '방탄소년단부터 4세대까지, 무대가 떠오르는 남자 아이돌 노래예요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '남자 아이돌');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '아이돌');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '보통');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1596528841, 'Blood Sweat & Tears', '피 땀 눈물', '피땀눈물', 'BTS', '방탄소년단', 883131348, 'YOU NEVER WALK ALONE', 'K-Pop', 'IDOL', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/0d/83/9c/0d839cf1-2d12-f140-9d13-111f37203014/mzaf_11966440363916345599.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/ce/fb/eb/cefbebd4-d53b-8d6c-33cf-2ee55408bd79/8804775077494_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/blood-sweat-tears/1596528839?i=1596528841&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '피땀눈물' AS alias, '피땀눈물' AS normalized UNION ALL SELECT @song_id, 'Blood Sweat & Tears', 'bloodsweattears' UNION ALL SELECT @song_id, 'blood sweat and tears', 'bloodsweatandtears') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (874164828, 'Overdose', '중독', '중독', 'EXO-K', 'EXO', 498450522, 'The 2nd Mini Album ''Overdose'' - EP', 'Pop', 'IDOL', 2014, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/26/e2/ef/26e2ef8f-d03e-bdd8-52a0-c4ff148f6559/mzaf_7570964317618730407.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/0e/5c/8b/0e5c8b58-3a13-8852-f50e-59a23e0ca1b7/EXO-K.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/overdose/874164741?i=874164828&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '중독' AS alias, '중독' AS normalized UNION ALL SELECT @song_id, 'Overdose', 'overdose') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1446231541, 'Love Shot', 'Love Shot', 'loveshot', 'EXO', 'EXO', 657630070, 'LOVE SHOT – The 5th Album Repackage - EP', 'K-Pop', 'IDOL', 2018, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/70/b5/0d/70b50d39-ec5f-8774-5af5-07f45b9db1a6/mzaf_18100303014437396047.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/41/9a/62/419a621b-bd1a-c9ba-2c77-fe3b233a33b4/EXO_DC.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/love-shot/1446231540?i=1446231541&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Love Shot' AS alias, 'loveshot' AS normalized UNION ALL SELECT @song_id, '러브 샷', '러브샷') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1130828898, 'VERY NICE', '아주 NICE', '아주nice', 'SEVENTEEN', '세븐틴', 999644772, 'Love&Letter', 'K-Pop', 'IDOL', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/9a/e9/7a/9ae97a20-1d23-7e32-6250-348bc30c24a5/mzaf_16842603062944248890.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/32/cb/c4/32cbc434-82b9-6b8e-8cc8-752b554b49f9/cover-.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/very-nice/1130828885?i=1130828898&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '아주 NICE' AS alias, '아주nice' AS normalized UNION ALL SELECT @song_id, 'VERY NICE', 'verynice' UNION ALL SELECT @song_id, '아주나이스', '아주나이스') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1580999427, '0X1=LOVESONG (I Know I Love You) [feat. Seori]', '0X1=LOVESONG', '0x1lovesong', 'TOMORROW X TOGETHER', '투모로우바이투게더', 1454642552, 'The Chaos Chapter: FIGHT OR ESCAPE', 'K-Pop', 'IDOL', 2021, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/eb/26/95/eb269523-f937-2d59-04d4-c8984c802ac5/mzaf_6557193349880720292.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/0f/55/85/0f558585-f65f-8793-a921-e041ce06a8ad/192641681523_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/0x1-lovesong-i-know-i-love-you-feat-seori/1580999410?i=1580999427&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '0X1=LOVESONG' AS alias, '0x1lovesong' AS normalized UNION ALL SELECT @song_id, '러브송', '러브송' UNION ALL SELECT @song_id, 'lovesong', 'lovesong' UNION ALL SELECT @song_id, 'i know i love you', 'iknowiloveyou') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1767044393, 'Kick It', '영웅', '영웅', 'NCT 127', 'NCT 127', 1235849306, 'NCT #127 Neo Zone - The 2nd Album', 'K-Pop', 'IDOL', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/25/ed/cb/25edcb7c-f961-0184-edc6-6cc12b138367/mzaf_16906388691841535583.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/cc/0c/b3/cc0cb3a0-e661-7e4d-50e3-60975cc7b3f7/00888735933363_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/kick-it/1767044390?i=1767044393&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '영웅' AS alias, '영웅' AS normalized UNION ALL SELECT @song_id, 'Kick It', 'kickit' UNION ALL SELECT @song_id, '킥잇', '킥잇') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1563302034, 'Drunk-Dazed', 'Drunk-Dazed', 'drunkdazed', 'ENHYPEN', '엔하이픈', 1541011620, 'BORDER : CARNIVAL - EP', 'K-Pop', 'IDOL', 2021, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/56/42/3c/56423c53-f9e5-6f2c-25b8-9d8432238815/mzaf_4569738009026504165.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/a3/a1/e9/a3a1e9df-916c-cf24-09a3-0530f6186d65/192641603273_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/drunk-dazed/1563302028?i=1563302034&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Drunk-Dazed' AS alias, 'drunkdazed' AS normalized UNION ALL SELECT @song_id, '드렁크데이즈드', '드렁크데이즈드') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1686489691, 'S-Class', '특', '특', 'Stray Kids', '스트레이 키즈', 1304823362, '5-STAR', 'K-Pop', 'IDOL', 2023, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/90/f5/66/90f56683-00f0-b3d0-ed97-f04cf2cb49a5/mzaf_12039515172804921382.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/5a/3b/1e/5a3b1e2f-1b70-a4b0-6d4d-a33a770f361f/738676860696_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/s-class/1686489462?i=1686489691&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '특' AS alias, '특' AS normalized UNION ALL SELECT @song_id, 'S-Class', 'sclass') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (854918283, 'Sherlock (Clue + Note)', 'Sherlock', 'sherlock', 'SHINee', '샤이니', 433371033, 'Sherlock - The 4th Mini Album', 'K-Pop', 'IDOL', 2012, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/e7/ed/ab/e7edab4a-adc9-34e0-b18c-48296d390a74/mzaf_6881565673656821612.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music/v4/99/d1/aa/99d1aa5b-7287-c16f-2e85-cbbb55b36ddd/asset.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/sherlock-clue-note/854918253?i=854918283&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Sherlock' AS alias, 'sherlock' AS normalized UNION ALL SELECT @song_id, '셜록', '셜록') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1289664606, 'Shock', 'Shock', 'shock', 'BEAST', '비스트', 424366185, 'Shock of the New Era - EP', 'K-Pop', 'IDOL', 2010, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/f3/e3/2b/f3e32b9b-a48e-869a-f81f-5935744a0bd0/mzaf_16155751706748209205.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music128/v4/0d/88/7c/0d887c82-5a2d-dd3c-01ff-baebbbc9cd39/cover-BEAT_Shock_of_the_new_era.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/shock/1289664551?i=1289664606&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Shock' AS alias, 'shock' AS normalized UNION ALL SELECT @song_id, '쇼크', '쇼크') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (940055010, 'Fantastic Baby', 'FANTASTIC BABY', 'fantasticbaby', 'BIGBANG', '빅뱅', 318754656, 'The Best of Bigbang 2006-2014', 'Pop', 'IDOL', 2012, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/fb/65/39/fb653909-7a9d-4efc-20a4-d8b3e19afcfe/mzaf_13486826467440723222.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/27/7c/6f/277c6f11-970b-9984-f447-d2964c89ee9c/dj.npuvapqi.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/fantastic-baby/940054966?i=940055010&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Fantastic Baby' AS alias, 'fantasticbaby' AS normalized UNION ALL SELECT @song_id, '판타스틱베이비', '판타스틱베이비') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1596529073, 'MIC Drop', 'MIC Drop', 'micdrop', 'BTS', '방탄소년단', 883131348, 'LOVE YOURSELF 承 ''Her''', 'K-Pop', 'IDOL', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/d5/34/4e/d5344ef2-4172-f2fb-f795-33bcb5f92ff5/mzaf_8639904404038151174.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/34/a5/93/34a59372-3ebd-ae5f-269d-4c9506864d3f/8804775083280_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/mic-drop/1596529064?i=1596529073&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'MIC Drop' AS alias, 'micdrop' AS normalized UNION ALL SELECT @song_id, '마이크드롭', '마이크드롭') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1598730623, 'DNA', 'DNA', 'dna', 'BTS', '방탄소년단', 883131348, 'Love Yourself 結 ''Answer''', 'K-Pop', 'IDOL', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/d4/09/d0/d409d0b1-b411-4f5e-838f-f83e886a0931/mzaf_4091230585279402671.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/ff/00/2c/ff002c29-6da9-1a26-16b3-282a73180366/192562871591_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/dna/1598730614?i=1598730623&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'DNA' AS alias, 'dna' AS normalized UNION ALL SELECT @song_id, '디엔에이', '디엔에이') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1599172208, 'Boy With Luv (feat. Halsey)', '작은 것들을 위한 시', '작은것들을위한시', 'BTS', '방탄소년단', 883131348, 'MAP OF THE SOUL : PERSONA', 'K-Pop', 'IDOL', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/0b/8d/84/0b8d84e5-5273-ae21-0c6e-591af6097294/mzaf_16252906211188582302.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/40/d4/93/40d493e3-ac9e-1746-8d4c-f380f27c97cb/193483706238_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/boy-with-luv-feat-halsey/1599171924?i=1599172208&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '작은 것들을 위한 시' AS alias, '작은것들을위한시' AS normalized UNION ALL SELECT @song_id, 'Boy With Luv', 'boywithluv' UNION ALL SELECT @song_id, '보이 위드 러브', '보이위드러브') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 13, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1596529381, 'Spring Day', '봄날', '봄날', 'BTS', '방탄소년단', 883131348, 'YOU NEVER WALK ALONE', 'K-Pop', 'IDOL', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ba/76/d5/ba76d586-0dac-c800-f08d-467aef7dc9c0/mzaf_12707603572181808804.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/ce/fb/eb/cefbebd4-d53b-8d6c-33cf-2ee55408bd79/8804775077494_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/spring-day/1596528839?i=1596529381&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '봄날' AS alias, '봄날' AS normalized UNION ALL SELECT @song_id, 'Spring Day', 'springday') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 14, 0);

-- 여자 아이돌 입덕곡
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultse9', @owner, '여자 아이돌 입덕곡', '후렴만 들어도 춤이 나오는 여자 아이돌 노래예요. 처음 하는 친구와 하기 좋아요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '여자 아이돌');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '아이돌');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '쉬움');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1555401122, 'TT', 'TT', 'tt', 'TWICE', '트와이스', 1203816887, 'Twicecoaster: Lane 1', 'K-Pop', 'IDOL', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/47/46/d2/4746d202-db33-8a12-7b0a-294b7ad8179a/mzaf_3164023858517556590.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/0e/c5/67/0ec5678b-9070-ac48-f01d-c8af72b92d01/00602508870064_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/tt/1555401119?i=1555401122&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'TT' AS alias, 'tt' AS normalized UNION ALL SELECT @song_id, '티티', '티티') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1555389973, 'Cheer Up', 'CHEER UP', 'cheerup', 'TWICE', '트와이스', 1203816887, 'Page Two - EP', 'K-Pop', 'IDOL', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/3d/50/30/3d5030a5-41ef-aaeb-0bf4-0c7bad2a75ba/mzaf_2690744486775202166.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/7d/46/66/7d4666f3-1dec-c3ae-e81c-1efef0ae5d6b/00602508870033_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/cheer-up/1555389971?i=1555389973&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Cheer Up' AS alias, 'cheerup' AS normalized UNION ALL SELECT @song_id, '치얼업', '치얼업' UNION ALL SELECT @song_id, '치어업', '치어업') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1555390187, 'FANCY', 'FANCY', 'fancy', 'TWICE', '트와이스', 1203816887, 'FANCY YOU - EP', 'K-Pop', 'IDOL', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/e4/f5/f7/e4f5f7d3-ffff-70e6-69a5-eb8e9263327d/mzaf_3167851399749861261.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/03/76/e6/0376e6f9-f6d8-68f7-ae85-1a4ef17002aa/00602508875229_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/fancy/1555390183?i=1555390187&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'FANCY' AS alias, 'fancy' AS normalized UNION ALL SELECT @song_id, '팬시', '팬시') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1256504651, 'Red Flavor', '빨간 맛', '빨간맛', 'Red Velvet', '레드벨벳', 906961899, 'The Red Summer - Summer Mini Album - EP', 'K-Pop', 'IDOL', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/8e/81/c7/8e81c706-8234-a843-334d-7f2b24ffe5e6/mzaf_2404903883864962137.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/9c/0f/10/9c0f107b-5c6a-eb24-c4f6-74661f5f19db/RV-DIGITAL_COVER.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/red-flavor/1256503505?i=1256504651&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '빨간 맛' AS alias, '빨간맛' AS normalized UNION ALL SELECT @song_id, 'Red Flavor', 'redflavor') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1037732951, 'Dumb Dumb', 'Dumb Dumb', 'dumbdumb', 'Red Velvet', '레드벨벳', 906961899, 'The Red - The 1st Album', 'K-Pop', 'IDOL', 2015, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/6f/d0/61/6fd06148-11ef-6cf1-65ca-e0ce7eaf4f69/mzaf_8254656774253000602.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/50/14/73/50147387-10df-0069-2a32-8bad4cdac40d/mzm.mexlgnue.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/dumb-dumb/1037732950?i=1037732951&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Dumb Dumb' AS alias, 'dumbdumb' AS normalized UNION ALL SELECT @song_id, '덤덤', '덤덤') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1551479993, 'DDU-DU DDU-DU', '뚜두뚜두', '뚜두뚜두', 'BLACKPINK', '블랙핑크', 1141774019, 'SQUARE UP - EP', 'K-Pop', 'IDOL', 2018, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/55/1e/1a/551e1aca-9847-6730-9c3f-3297ae3605b8/mzaf_5850823266050053080.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/5e/5d/c3/5e5dc3a6-797b-dee5-9f51-2dcbf447c48e/19UMGIM05046.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/ddu-du-ddu-du/1551479990?i=1551479993&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '뚜두뚜두' AS alias, '뚜두뚜두' AS normalized UNION ALL SELECT @song_id, 'DDU-DU DDU-DU', 'ddududdudu') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1551479992, 'Kill This Love', 'Kill This Love', 'killthislove', 'BLACKPINK', '블랙핑크', 1141774019, 'KILL THIS LOVE - EP', 'K-Pop', 'IDOL', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/22/d1/92/22d1925f-3638-4cba-c638-7195b2778d5e/mzaf_15469869816076925795.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/d6/2a/db/d62adbe1-6994-581c-b3b2-aeacafa35c1d/19UMGIM30819.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/kill-this-love/1551479989?i=1551479992&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Kill This Love' AS alias, 'killthislove' AS normalized UNION ALL SELECT @song_id, '킬 디스 러브', '킬디스러브') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1487928109, 'HIP', 'HIP', 'hip', 'MAMAMOO', '마마무', 818951094, 'reality in BLACK', 'K-Pop', 'IDOL', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/89/93/b4/8993b489-76c7-ad89-2082-5b1fb956de92/mzaf_9994482183691329431.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/b3/c4/73/b3c4730c-c41e-68e4-8161-d557b510bf68/cover_-.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/hip/1487928105?i=1487928109&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'HIP' AS alias, 'hip' AS normalized UNION ALL SELECT @song_id, '힙', '힙') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1608248898, 'DALLA DALLA', '달라달라', '달라달라', 'ITZY', '있지', 1451964345, 'IT''z Different - Single', 'Dance', 'IDOL', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/89/3b/c7/893bc7ab-5373-d783-1ab8-0b7778c77f35/mzaf_4127347645145551946.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/b5/83/3f/b5833f11-e5e1-3f65-81f0-a69c5fe09499/192641939532_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/dalla-dalla/1608248892?i=1608248898&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '달라달라' AS alias, '달라달라' AS normalized UNION ALL SELECT @song_id, 'DALLA DALLA', 'dalladalla') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1608253214, 'WANNABE', 'WANNABE', 'wannabe', 'ITZY', '있지', 1451964345, 'IT''z ME', 'Dance', 'IDOL', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ac/3b/4e/ac3b4ed6-eedb-58a3-9dd1-f3ae260d6bb3/mzaf_6540732533273065104.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/40/b0/1a/40b01aff-1aa6-5dda-4263-00384501ae35/192641939570_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/wannabe/1608253207?i=1608253214&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'WANNABE' AS alias, 'wannabe' AS normalized UNION ALL SELECT @song_id, '워너비', '워너비') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1738879668, 'Nonstop', '살짝 설렜어', '살짝설렜어', 'OH MY GIRL', '오마이걸', 987326929, 'NONSTOP - EP', 'K-Pop', 'IDOL', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/e5/53/a3/e553a3ba-2a56-6995-d479-9420c962fd3f/mzaf_13283178404223833717.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/02/06/55/02065564-03ec-1707-e9db-827e8887e6ab/cover_KM0019647_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/nonstop/1738879486?i=1738879668&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '살짝 설렜어' AS alias, '살짝설렜어' AS normalized UNION ALL SELECT @song_id, 'Nonstop', 'nonstop' UNION ALL SELECT @song_id, '논스톱', '논스톱') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1638035098, 'Rollin''', '롤린', '롤린', 'Brave Girls', '브레이브걸스', 1084618111, 'Rollin'' - EP', 'K-Pop', 'IDOL', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ca/1e/b1/ca1eb1dd-d10e-85db-0391-ce0baca4b25c/mzaf_17097837569269553477.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/e9/d2/f9/e9d2f9a7-b72d-5778-9afa-2f32aff5ac68/888618222751_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/rollin/1638035095?i=1638035098&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '롤린' AS alias, '롤린' AS normalized UNION ALL SELECT @song_id, 'Rollin''', 'rollin') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1378887591, 'LATATA', 'LATATA', 'latata', 'i-dle', '(여자)아이들', 1378887586, 'I am - EP', 'K-Pop', 'IDOL', 2018, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/f8/d7/6b/f8d76b75-9834-36ec-1d3e-9aa5c07ce3d5/mzaf_6677797370679761097.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/78/32/0e/78320ee9-3f98-aa6f-8efc-9bf598eabd5b/cover-.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/latata/1378887583?i=1378887591&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'LATATA' AS alias, 'latata' AS normalized UNION ALL SELECT @song_id, '라타타', '라타타') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1689309607, 'Love Me Like This', 'Love Me Like This', 'lovemelikethis', 'NMIXX', '엔믹스', 1600411676, 'expérgo - EP', 'K-Pop', 'IDOL', 2023, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/95/72/b8/9572b8bd-dbde-dd49-0064-7e9318aee09d/mzaf_11549910380834867067.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/4f/92/32/4f9232bc-b05d-b467-edcb-41f39356045f/738676860504_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/love-me-like-this/1689309595?i=1689309607&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Love Me Like This' AS alias, 'lovemelikethis' AS normalized UNION ALL SELECT @song_id, '러브미라이크디스', '러브미라이크디스') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 13, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1644440674, 'Shut Down', 'Shut Down', 'shutdown', 'BLACKPINK', '블랙핑크', 1141774019, 'BORN PINK', 'K-Pop', 'IDOL', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/eb/5f/d9/eb5fd958-d797-3d95-912f-18770da58c69/mzaf_10202928076217579718.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/94/b6/96/94b696c4-63be-8196-cae6-1f81be0a4cbe/22UM1IM01017.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/shut-down/1644440668?i=1644440674&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Shut Down' AS alias, 'shutdown' AS normalized UNION ALL SELECT @song_id, '셧 다운', '셧다운') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 14, 0);

-- 이별 발라드 고인물
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultsea', @owner, '이별 발라드 고인물', '2000년대 이별 발라드예요. 첫 음만으로 맞히면 진짜 고인물이에요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '발라드');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '이별');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '어려움');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1071771882, '보고싶다', '보고싶다', '보고싶다', 'KIM BUMSOO', '김범수', 549055025, 'S.M.K 세번째: 가을, 자전거 페달을 힘껏 밟아보자', 'K-Pop', 'BALLAD', 2002, 'https://audio-ssl.itunes.apple.com/itunes-assets/Music49/v4/0a/a9/23/0aa9239d-3d3c-8ea6-3cc1-52e2f9a08a4c/mzaf_5476706887386879237.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music69/v4/e7/18/4d/e7184de0-9b88-1053-8e65-16c8f4d2ce47/asset.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EB%B3%B4%EA%B3%A0%EC%8B%B6%EB%8B%A4/1071771427?i=1071771882&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '보고싶다' AS alias, '보고싶다' AS normalized UNION ALL SELECT @song_id, 'i miss you', 'imissyou') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1559870893, '너를 위해', '너를 위해', '너를위해', 'Lim Jae Beum', '임재범', 461658749, 'Memories', 'K-Pop', 'BALLAD', 2000, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/9c/db/c4/9cdbc477-db1f-3820-e38b-c5321b150c77/mzaf_6089087407727183370.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/07/e6/c5/07e6c572-13af-72bc-20e0-3f9866abd825/8809795761866.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EB%84%88%EB%A5%BC-%EC%9C%84%ED%95%B4/1559870703?i=1559870893&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '너를 위해' AS alias, '너를위해' AS normalized UNION ALL SELECT @song_id, 'for you', 'foryou') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1688150027, '가시나무', '가시나무', '가시나무', 'Jo Sung Mo', '조성모', 393061498, 'Classic', 'K-Pop', 'BALLAD', 2000, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/4e/a2/ee/4ea2ee8f-20e6-5108-3f29-4b7522d18ec5/mzaf_5189125567644817856.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/f2/77/db/f277db09-ed66-dcf0-f477-3fe3fe9f7961/8809231389630_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EA%B0%80%EC%8B%9C%EB%82%98%EB%AC%B4/1688149814?i=1688150027&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '가시나무' AS alias, '가시나무' AS normalized UNION ALL SELECT @song_id, 'thorn tree', 'thorntree') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1335969894, '안되나요', '안되나요', '안되나요', 'Wheesung', '휘성', 306908099, 'Like a Movie', 'R&B／ソウル', 'BALLAD', 2002, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/37/d9/53/37d95342-1415-5413-1fb7-e205b38f7eef/mzaf_16081770378509073498.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music118/v4/f9/43/96/f943966a-a7ac-201f-0d9c-9ce26c016c39/8806197904525.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%EC%95%88%EB%90%98%EB%82%98%EC%9A%94/1335969446?i=1335969894&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '안되나요' AS alias, '안되나요' AS normalized) AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1486690560, 'In Dreams', '꿈에', '꿈에', 'Lena Park', '박정현', 64959895, 'Op. 4', 'K-Pop', 'BALLAD', 2002, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/16/c1/cd/16c1cdc9-0164-ab2f-dc27-30de2f340c81/mzaf_14384511535855796405.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/a5/12/28/a512280d-4c47-2325-099a-c2cff084e2fe/Op.4.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/in-dreams/1486690558?i=1486690560&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '꿈에' AS alias, '꿈에' AS normalized UNION ALL SELECT @song_id, 'In Dreams', 'indreams' UNION ALL SELECT @song_id, 'in my dream', 'inmydream') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1448341239, '바람이 분다', '바람이 분다', '바람이분다', 'Lee Sora', '이소라', 147683779, 'Eyebrow Moon', 'K-Pop', 'BALLAD', 2004, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/5a/b0/76/5ab07608-74e4-fa14-0438-7a54a60d3069/mzaf_9523949569664231148.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/aa/49/7e/aa497e02-2706-27fe-8fa3-97d9fcbcf669/moon.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EB%B0%94%EB%9E%8C%EC%9D%B4-%EB%B6%84%EB%8B%A4/1448341236?i=1448341239&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '바람이 분다' AS alias, '바람이분다' AS normalized UNION ALL SELECT @song_id, 'the wind is blowing', 'thewindisblowing') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1623110533, '좋은 사람 (feat. 김형중)', '좋은 사람', '좋은사람', 'Toy', '토이', 307363657, 'Fermata', 'K-Pop', 'BALLAD', 2001, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/49/34/c9/4934c909-ed2c-9c2e-06aa-3948fff6c37a/mzaf_16781071417335320320.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/01/ee/75/01ee7590-d7e5-3fc6-1e4d-5100d4276cd1/cover_KM0015175_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%A2%8B%EC%9D%80-%EC%82%AC%EB%9E%8C-feat-%EA%B9%80%ED%98%95%EC%A4%91/1623110530?i=1623110533&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '좋은 사람' AS alias, '좋은사람' AS normalized UNION ALL SELECT @song_id, 'good person', 'goodperson') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (345527899, 'Relieved', '다행이다', '다행이다', 'Lee Juck', '이적', 166744434, 'Songs Made of Wood', 'K-Pop', 'BALLAD', 2007, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/dc/f6/0b/dcf60bae-a5dd-9844-3ab4-2703199b3dd8/mzaf_12080383109230531238.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music113/v4/63/01/d8/6301d8a0-7b26-665d-4a92-04877f987b37/cover_KAL103001_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/relieved/345527894?i=345527899&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '다행이다' AS alias, '다행이다' AS normalized UNION ALL SELECT @song_id, 'Relieved', 'relieved') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1792404198, 'Memory Of The Wind', '바람기억', '바람기억', 'NAUL', '나얼', 359617072, 'Principle Of My Soul', 'R&B/Soul', 'BALLAD', 2012, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/8f/c9/1a/8fc91acd-51ac-5fac-a194-538502f8dc14/mzaf_1026225758289318973.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/4c/a6/8f/4ca68fcc-4b7c-fe02-c39f-d7ab6b6e8154/191953416212.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/memory-of-the-wind/1792404191?i=1792404198&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '바람기억' AS alias, '바람기억' AS normalized UNION ALL SELECT @song_id, 'Memory Of The Wind', 'memoryofthewind') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1623108955, '이별택시', '이별택시', '이별택시', 'Kim Yeon Woo', '김연우', 147683944, 'A Lovers', 'K-Pop', 'BALLAD', 2004, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/2b/b7/6c/2bb76c26-57e3-930e-460c-5832d7545034/mzaf_1353356250163698611.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/04/76/b1/0476b15b-354a-8851-75f7-b6546af00f92/cover_KM0015154_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%9D%B4%EB%B3%84%ED%83%9D%EC%8B%9C/1623108948?i=1623108955&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '이별택시' AS alias, '이별택시' AS normalized UNION ALL SELECT @song_id, 'farewell taxi', 'farewelltaxi') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1560142530, 'Don''t Be Happy (20th Edition)', '행복하지 말아요', '행복하지말아요', 'M.C the MAX', '엠씨더맥스', 45552401, 'Ceremonia (Complete Edition)', 'K-Pop', 'BALLAD', 2004, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/f6/7a/9a/f67a9ac6-2a0d-5f45-e810-f086a93960e5/mzaf_10952030832191739760.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/33/43/5d/33435d1e-2edf-aa15-bc32-9eca31849ebc/cover_-_MCtheMAX_online_cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/dont-be-happy-20th-edition/1560142514?i=1560142530&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '행복하지 말아요' AS alias, '행복하지말아요' AS normalized UNION ALL SELECT @song_id, 'Don''t Be Happy', 'dontbehappy') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1375826725, 'Memory Loss', '기억상실', '기억상실', 'GUMMY', '거미', 623396843, 'YG 10th Anniversary', 'K-Pop', 'BALLAD', 2004, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/c5/86/26/c58626a9-4100-cb5b-de57-60f78196884e/mzaf_13208471582082674417.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music118/v4/83/46/2f/83462f2e-41ef-f92f-6a4f-935aac6fab4b/edit_120964.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/memory-loss/1375826431?i=1375826725&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '기억 상실' AS alias, '기억상실' AS normalized UNION ALL SELECT @song_id, 'Memory Loss', 'memoryloss') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1562082057, '다시 사랑한다 말할까', '다시 사랑한다 말할까', '다시사랑한다말할까', 'Kim Dong Ryul', '김동률', 364983336, '귀향', 'Pop', 'BALLAD', 2001, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/a7/2d/86/a72d86f6-53d5-c96d-0fa1-6aa45dafa113/mzaf_5293976889879988381.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/f6/26/e3/f626e31e-8140-65e9-d80d-446769e4e390/888344227136_cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EB%8B%A4%EC%8B%9C-%EC%82%AC%EB%9E%91%ED%95%9C%EB%8B%A4-%EB%A7%90%ED%95%A0%EA%B9%8C/1562082055?i=1562082057&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '다시 사랑한다 말할까' AS alias, '다시사랑한다말할까' AS normalized UNION ALL SELECT @song_id, '다시 사랑한다 말할까요', '다시사랑한다말할까요') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1635536850, '살다가', '살다가', '살다가', 'SG Wannabe', 'SG워너비', 390605605, '살다가', 'K-Pop', 'BALLAD', 2005, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/07/92/83/07928326-45f1-4db1-f4c5-d3842fbec61b/mzaf_3401494447068287228.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/a7/6a/3f/a76a3f35-d989-c478-7cc9-b04749d8684b/dj.csxrijam.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%82%B4%EB%8B%A4%EA%B0%80/1635536056?i=1635536850&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '살다가' AS alias, '살다가' AS normalized UNION ALL SELECT @song_id, 'while living', 'whileliving') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 13, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1804698669, '안녕이라고 말하지마', '안녕이라고 말하지마', '안녕이라고말하지마', 'DAVICHI', '다비치', 462672399, 'Love Delight - EP', 'K-Pop', 'BALLAD', 2011, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/cc/20/f6/cc20f63a-54f8-5298-a447-517e86e9fcca/mzaf_7003931241758730490.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/8d/76/40/8d764067-a4a6-c509-7062-2395fd143864/cover_KM0001213_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%95%88%EB%85%95%EC%9D%B4%EB%9D%BC%EA%B3%A0-%EB%A7%90%ED%95%98%EC%A7%80%EB%A7%88/1804698668?i=1804698669&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '안녕이라고 말하지마' AS alias, '안녕이라고말하지마' AS normalized UNION ALL SELECT @song_id, 'don''t say goodbye', 'dontsaygoodbye') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 14, 0);

-- 국힙 명곡 모음
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultseb', @owner, '국힙 명곡 모음', '가사보다 비트로 먼저 아는 국내 힙합이에요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '힙합');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '랩');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '보통');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1610080888, '우산 (feat. Younha)', '우산', '우산', 'Epik High', '에픽하이', 139334133, 'Pieces, Pt. 1', 'K-Pop', 'ETC', 2008, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/7f/51/8e/7f518e71-0d42-44f5-8f13-40410cf96f76/mzaf_12078968668285770548.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/d3/70/0d/d3700dea-ad51-4863-afaf-9fe8bc016010/08809231381580_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%9A%B0%EC%82%B0-feat-younha/1610080362?i=1610080888&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '우산' AS alias, '우산' AS normalized UNION ALL SELECT @song_id, 'umbrella', 'umbrella') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1619747166, 'Guilty', '죽일 놈', '죽일놈', 'Dynamicduo', '다이나믹 듀오', 412564585, 'Band of Dynamic Brothers', 'Hip-Hop', 'ETC', 2009, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/56/32/7f/56327fd6-26c9-84be-3da5-2a455777c448/mzaf_15105544489924064809.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/ff/34/4f/ff344f3d-31b0-6c99-c28e-f3e241bf0a27/8809603545916_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/guilty/1619746921?i=1619747166&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '죽일놈' AS alias, '죽일놈' AS normalized UNION ALL SELECT @song_id, 'Guilty', 'guilty') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (339950183, 'Can''t Breakup Girl, Can''t Breakaway Boy (feat. Jung In)', '헤어지지 못하는 여자, 떠나가지 못하는 남자', '헤어지지못하는여자떠나가지못하는남자', 'Leessang', '리쌍', 339950117, 'Hexagonal', 'Hip-Hop/Rap', 'ETC', 2009, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ff/dc/b1/ffdcb165-838e-c6c6-a22b-7ad1bdcd4465/mzaf_17606707255461755155.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/76/a4/c9/76a4c9fb-8099-831d-b2f9-9ee2a43e0911/mzi.soiolgnj.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/cant-breakup-girl-cant-breakaway-boy-feat-jung-in/339950000?i=339950183&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '헤어지지 못하는 여자, 떠나가지 못하는 남자' AS alias, '헤어지지못하는여자떠나가지못하는남자' AS normalized UNION ALL SELECT @song_id, '헤어지지 못하는 여자', '헤어지지못하는여자' UNION ALL SELECT @song_id, '헤못여', '헤못여' UNION ALL SELECT @song_id, 'Can''t Breakup Girl, Can''t Breakaway Boy', 'cantbreakupgirlcantbreakawayboy') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1494673344, 'Any Song', '아무노래', '아무노래', 'ZICO', '지코', 656726368, 'Any Song - Single', 'K-Pop', 'ETC', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/7f/32/c8/7f32c896-bc1d-ad7e-fe8f-a58168aa82e0/mzaf_13747279039333382096.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/14/1e/87/141e87bd-a541-e26a-bc74-c586d3e68d75/ZICO_cover_4000px.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/any-song/1494673334?i=1494673344&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '아무 노래' AS alias, '아무노래' AS normalized UNION ALL SELECT @song_id, 'Any Song', 'anysong') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1580386189, 'METEOR', 'METEOR', 'meteor', 'CHANGMO', '창모', 887777364, 'Boyhood', 'Hip-Hop', 'ETC', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/a1/cb/9e/a1cb9e1f-c54e-843c-ed20-6f8a39ba358c/mzaf_8384157319937458382.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/33/06/13/33061351-c7c0-605d-71e3-65456553b8c6/8809704410885_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/meteor/1580386180?i=1580386189&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'METEOR' AS alias, 'meteor' AS normalized UNION ALL SELECT @song_id, '메테오', '메테오' UNION ALL SELECT @song_id, '미티어', '미티어') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1615701147, 'Forever', 'Forever', 'forever', 'Bewhy', '비와이', 738959155, 'Show Me the Money 5 Episode 3 - EP', 'Hip-Hop', 'ETC', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/3f/a9/da/3fa9da1f-fe67-0316-1896-edc29553d292/mzaf_4496439244635136552.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/bd/64/54/bd64545f-51d7-bc48-dd73-89a9f0aaba71/8809484116335_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/forever/1615700735?i=1615701147&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Forever' AS alias, 'forever' AS normalized UNION ALL SELECT @song_id, '포에버', '포에버') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1454602435, '좋아보여 (feat. 검정치마)', '좋아보여', '좋아보여', 'Verbal Jint', '버벌진트', 149197227, 'Go Easy', 'Hip-Hop/Rap', 'ETC', 2011, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/03/57/9b/03579b33-4132-2194-d862-f7e4f682984c/mzaf_2617604071684677504.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/11/fb/f9/11fbf9ea-e777-99d3-2e56-988ae7ef1060/297946.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%A2%8B%EC%95%84%EB%B3%B4%EC%97%AC-feat-%EA%B2%80%EC%A0%95%EC%B9%98%EB%A7%88/1454602433?i=1454602435&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '좋아보여' AS alias, '좋아보여' AS normalized UNION ALL SELECT @song_id, 'you look good', 'youlookgood') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1594869783, 'Merry-Go-Round (feat. Zion.T & Wonstein)', '회전목마', '회전목마', 'sokodomo', 'sokodomo', 1351248917, 'Show Me the Money 10 Episode 2 - Single', 'Hip-Hop', 'ETC', 2021, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/a7/2c/e8/a72ce899-6bb6-9bb7-c107-e05b72b49a4a/mzaf_13756361325355658742.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/d3/11/04/d3110498-9e5f-9258-0d54-de651b1d5203/888272089974_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/merry-go-round-feat-zion-t-wonstein/1594869776?i=1594869783&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '회전 목마' AS alias, '회전목마' AS normalized UNION ALL SELECT @song_id, 'Merry-Go-Round', 'merrygoround') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1607289319, 'Yanghwa BRDG', '양화대교', '양화대교', 'Zion.T', '자이언티', 419393676, 'Yanghwa BRDG - Single', 'R&B/Soul', 'ETC', 2014, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/fd/b7/45/fdb7451a-72a1-352a-085b-0296084ec429/mzaf_8322860460743687796.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/85/c3/21/85c32109-1153-592d-2fe4-26a348d863a2/8809603542731_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/yanghwa-brdg/1607289311?i=1607289319&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '양화 대교' AS alias, '양화대교' AS normalized UNION ALL SELECT @song_id, 'Yanghwa BRDG', 'yanghwabrdg' UNION ALL SELECT @song_id, 'yanghwa bridge', 'yanghwabridge') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1569920267, 'Okey Dokey', 'Okey Dokey', 'okeydokey', 'ZICO & MINO', '송민호, 지코', 656726368, 'Show Me the Money 4 Ep.6', 'K-Pop', 'ETC', 2015, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/75/50/c8/7550c834-b710-93e3-2592-a92d5c4daf11/mzaf_314155324856034806.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/b0/f6/8f/b0f68f7c-7cd6-d2ec-357a-73e518cfce34/8809435817861_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/okey-dokey/1569920266?i=1569920267&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Okey Dokey' AS alias, 'okeydokey' AS normalized UNION ALL SELECT @song_id, '오키 도키', '오키도키') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1610080658, 'One (feat. Ji Sun)', 'One', 'one', 'Epik High', '에픽하이', 139334133, 'Pieces, Pt. 1', 'K-Pop', 'ETC', 2008, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/a1/ec/71/a1ec7175-df32-9deb-b339-acfbc58db95c/mzaf_12301659052828656320.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/d3/70/0d/d3700dea-ad51-4863-afaf-9fe8bc016010/08809231381580_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/one-feat-ji-sun/1610080362?i=1610080658&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'One' AS alias, 'one' AS normalized UNION ALL SELECT @song_id, '원', '원') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (6791534453, 'Small girl (feat. D.O.)', 'Small girl', 'smallgirl', 'Lee Young Ji', '이영지', 1473765930, '16 fantasy - EP', 'K-Pop', 'ETC', 2024, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/9f/c2/7e/9fc27e97-d2fb-f037-5190-7337c5cc4585/mzaf_8824424303066921524.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/5a/89/e5/5a89e53e-ed04-7287-028a-dac871fc7009/8804775305474.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/small-girl-feat-d-o/6791534143?i=6791534453&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Small girl' AS alias, 'smallgirl' AS normalized UNION ALL SELECT @song_id, '스몰걸', '스몰걸') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1622167332, 'Vancouver', 'Vancouver', 'vancouver', 'BIG Naughty', 'BIG Naughty', 1478391105, 'Lovey Dovey - Single', 'K-Pop', 'ETC', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/54/a8/8a/54a88a4c-b7e2-6c4f-6823-276e7b63bfdf/mzaf_3093440957830955173.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/25/12/60/25126097-f534-0393-d6a2-3c168a9ea47e/cover_KM0015226_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/vancouver/1622167330?i=1622167332&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Vancouver' AS alias, 'vancouver' AS normalized UNION ALL SELECT @song_id, '벤쿠버', '벤쿠버' UNION ALL SELECT @song_id, '밴쿠버', '밴쿠버') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1615714663, 'Aeao', 'AEAO', 'aeao', 'Dynamicduo & DJ Premier', '다이나믹 듀오', 412564585, 'A Giant Step - Single', 'Hip-Hop', 'ETC', 2014, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/9d/33/73/9d33735f-1385-c846-feb6-cb2c916bd211/mzaf_3785962811610331092.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/eb/19/90/eb199068-bebf-179c-4b3b-4099619e4726/8809603542342_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/aeao/1615714661?i=1615714663&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Aeao' AS alias, 'aeao' AS normalized UNION ALL SELECT @song_id, '에아오', '에아오') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 13, 0);

-- 밴드·인디 플레이리스트
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultsec', @owner, '밴드·인디 플레이리스트', '홍대 공연장에서 들을 법한 밴드와 인디 노래예요. 꽤 어려워요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '밴드');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '인디');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '어려움');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1242155576, 'EVERYTHING', 'EVERYTHING', 'everything', 'The Black Skirts', '검정치마', 365442996, 'TEAM BABY', 'Indie Rock', 'ETC', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ac/3a/56/ac3a56f8-d0b4-900c-5be7-c9d2ec4e6e92/mzaf_18435708929100952232.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/be/ce/5c/bece5cff-2caf-6d8a-9c21-3035537d2a4d/Album_cover_1400X1400.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/everything/1242154383?i=1242155576&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'EVERYTHING' AS alias, 'everything' AS normalized UNION ALL SELECT @song_id, '에브리띵', '에브리띵' UNION ALL SELECT @song_id, '에브리씽', '에브리씽') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1456103133, 'For Lovers Who Hesitate', '주저하는 연인들을 위해', '주저하는연인들을위해', 'JANNABI', '잔나비', 913424316, 'Legend', 'K-Pop', 'ETC', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/b1/a4/0a/b1a40a3e-65ca-f51b-3bb9-12145d970895/mzaf_509885747699732949.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/fc/a9/b2/fca9b2d4-b1ed-92e8-2e5f-1838d77cbce7/cover-_NEW.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/for-lovers-who-hesitate/1456102975?i=1456103133&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '주저하는 연인들을 위해' AS alias, '주저하는연인들을위해' AS normalized UNION ALL SELECT @song_id, 'For Lovers Who Hesitate', 'forloverswhohesitate') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1450779338, 'Wi Ing Wi Ing', '위잉위잉', '위잉위잉', 'HYUKOH', '혁오', 927548906, '20 - EP', 'Rock', 'ETC', 2014, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/e2/11/81/e21181ac-9b89-94fc-4f11-2ff8db0930ba/mzaf_1089735497028733786.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/21/d2/d3/21d2d3e3-ea98-140a-ef2d-33beeb06889f/dj.hbgytaml.png/100x100bb.jpg', 'https://music.apple.com/us/album/wi-ing-wi-ing/1450779334?i=1450779338&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '위잉 위잉' AS alias, '위잉위잉' AS normalized UNION ALL SELECT @song_id, 'Wi Ing Wi Ing', 'wiingwiing') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1512389795, 'Nan Chun', '난춘', '난춘', 'SE SO NEON', '새소년', 1251285366, 'Nan Chun - Single', 'Alternative', 'ETC', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/c7/86/9f/c7869fc6-f086-ad14-db63-23f1184d7144/mzaf_7645952816921757602.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music123/v4/9d/83/29/9d832953-ab16-06cc-d0e1-3adf8f5f9e11/SESONEON_NANCHUN_3000.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/nan-chun/1512389794?i=1512389795&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '난춘' AS alias, '난춘' AS normalized UNION ALL SELECT @song_id, 'Nan Chun', 'nanchun') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1809805021, 'Americano', '아메리카노', '아메리카노', '10CM', '10cm', 448032126, 'Americano - Single', 'Rock', 'ETC', 2010, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/9a/78/db/9a78db99-f920-f38f-e0db-e61a2db1609a/mzaf_233816756463861494.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/c0/20/9f/c0209f9e-e43d-504f-f542-a09b04b0885e/5055946702452.png/100x100bb.jpg', 'https://music.apple.com/us/album/americano/1809805020?i=1809805021&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '아메리카노' AS alias, '아메리카노' AS normalized UNION ALL SELECT @song_id, 'Americano', 'americano') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1747833892, 'What The Spring??', '봄이 좋냐??', '봄이좋냐', '10CM', '10cm', 448032126, '3.2 - Single', 'Folk', 'ETC', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/cc/4f/d1/cc4fd1c2-234a-9603-65a5-2b2734d98cf1/mzaf_11551298805648114696.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/e5/93/a3/e593a327-755a-0ac3-157a-800389822c0c/5056005043981.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/what-the-spring/1747833891?i=1747833892&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '봄이좋냐' AS alias, '봄이좋냐' AS normalized UNION ALL SELECT @song_id, 'What The Spring??', 'whatthespring') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1764118201, 'NO PAIN', 'NO PAIN', 'nopain', 'Silica Gel', '실리카겔', 1031084591, 'NO PAIN - Single', 'Rock', 'ETC', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/2e/9a/31/2e9a3196-147b-a64e-801f-ac07fdcd9abd/mzaf_257366038838727262.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/e3/ad/bd/e3adbde9-d73c-b362-2fb5-0638c2f94aac/8809851799765.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/no-pain/1764118199?i=1764118201&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'NO PAIN' AS alias, 'nopain' AS normalized UNION ALL SELECT @song_id, '노페인', '노페인') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (590220271, 'Mirror', '거울', '거울', 'Guckkasten', '국카스텐', 312828830, 'Time After Time Selection', 'K-Pop', 'ETC', 2010, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/43/66/ac/4366aced-fc14-40ca-7e98-65e7fd105186/mzaf_12969174045279781696.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music/v4/84/69/32/84693236-6775-4804-0bac-992df7aea9b9/KM0001894-_-1227.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/mirror/590220211?i=590220271&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '거울' AS alias, '거울' AS normalized UNION ALL SELECT @song_id, 'Mirror', 'mirror') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1450774551, 'Cheap Coffee', '싸구려 커피', '싸구려커피', 'Kiha & The Faces', '장기하와 얼굴들', 661985117, 'Living the Carefree Life', 'Rock', 'ETC', 2008, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview115/v4/f8/c0/d2/f8c0d247-70f5-b53f-0f05-f61a460d2928/mzaf_12730266157918281794.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/ae/0c/95/ae0c959a-2464-712c-0204-58215ada58ba/dj.pgltruud.png/100x100bb.jpg', 'https://music.apple.com/us/album/cheap-coffee/1450774540?i=1450774551&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '싸구려 커피' AS alias, '싸구려커피' AS normalized UNION ALL SELECT @song_id, 'Cheap Coffee', 'cheapcoffee') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1648915222, 'The Time of Walking On Remembrance', '기억을 걷는 시간', '기억을걷는시간', 'NELL', '넬', 660177479, 'Separation Anxiety', 'K-Pop', 'ETC', 2008, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/a4/bb/f5/a4bbf565-cabf-eff7-59d7-1f00f61f7d84/mzaf_13269497907578580801.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/82/20/8e/82208ea5-ebf1-b282-19be-44f91dea046d/8809231381283_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/the-time-of-walking-on-remembrance/1648914913?i=1648915222&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '기억을 걷는 시간' AS alias, '기억을걷는시간' AS normalized UNION ALL SELECT @song_id, 'The Time of Walking On Remembrance', 'thetimeofwalkingonremembrance') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1486290843, 'Song of Ha Ha Ha', '하하하쏭', '하하하쏭', 'Jaurim', '자우림', 472553388, 'All You Need Is Love', 'K-Pop', 'ETC', 2004, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/05/6a/c6/056ac668-1435-f5d0-31fd-6b373e956f30/mzaf_6638002181078271078.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music113/v4/3d/44/14/3d44140f-f28d-5c8d-b75d-4a383b41fb2a/8804775180804.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/song-of-ha-ha-ha/1486290841?i=1486290843&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '하하하 쏭' AS alias, '하하하쏭' AS normalized UNION ALL SELECT @song_id, 'Song of Ha Ha Ha', 'songofhahaha') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1720118394, '스물다섯, 스물하나', '스물다섯, 스물하나', '스물다섯스물하나', 'Jaurim', '자우림', 472553388, 'Goodbye, grief.', 'Rock', 'ETC', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/f8/64/9b/f8649bf7-3ac7-c85e-c196-07c1f03f4c79/mzaf_13588886992088111435.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/c7/33/d7/c733d734-7b29-64cc-ef29-a7e644c74cf6/8809550047594.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%8A%A4%EB%AC%BC%EB%8B%A4%EC%84%AF-%EC%8A%A4%EB%AC%BC%ED%95%98%EB%82%98/1720118388?i=1720118394&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '스물다섯, 스물하나' AS alias, '스물다섯스물하나' AS normalized UNION ALL SELECT @song_id, 'twenty-five, twenty-one', 'twentyfivetwentyone') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1613687889, 'Let Me Love My Youth', '입춘', '입춘', 'HANRORO', '한로로', 1613668993, 'Let Me Love My Youth - Single', 'Rock', 'ETC', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ce/33/d3/ce33d392-1bdd-44a9-6cda-535b12024b45/mzaf_16302264396134723358.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/94/a7/8a/94a78a28-89b4-750a-7b05-48671002814b/8809851794067.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/let-me-love-my-youth/1613687888?i=1613687889&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '입춘' AS alias, '입춘' AS normalized UNION ALL SELECT @song_id, 'Let Me Love My Youth', 'letmelovemyyouth') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1557417840, 'Ready, Get Set, Go!', 'Ready, Get Set, Go!', 'readygetsetgo', 'PEPPERTONES', '페퍼톤스', 307373945, 'Colorful Express', 'Rock', 'ETC', 2005, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/6a/fa/d6/6afad622-8a1c-c1aa-0104-c9a1c9bcb846/mzaf_18301336212316347802.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/00/88/77/00887772-3286-4af6-81fd-bcb3fc10bb11/8809717435806.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/ready-get-set-go/1557417825?i=1557417840&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Ready, Get Set, Go!' AS alias, 'readygetsetgo' AS normalized UNION ALL SELECT @song_id, '레디겟셋고', '레디겟셋고') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 13, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1410619815, 'Blue Spring', '시퍼런 봄', '시퍼런봄', 'THORNAPPLE', '쏜애플', 963680681, 'Strange Weather', 'Rock', 'ETC', 2014, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/0e/8a/bb/0e8abbd1-a648-14bc-425c-d0ffdf450b8e/mzaf_11032156284904796941.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music128/v4/51/0a/5b/510a5b3c-405a-630d-d3ea-ea520bc86fb8/Strange_Weather.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/blue-spring/1410619812?i=1410619815&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '시퍼런 봄' AS alias, '시퍼런봄' AS normalized UNION ALL SELECT @song_id, 'Blue Spring', 'bluespring') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 14, 0);

-- 흥 터지는 트로트
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultsed', @owner, '흥 터지는 트로트', '회식, 명절, 노래방에서 빠지지 않는 트로트예요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '트로트');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '흥');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '보통');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1653754052, 'oh my!', '어머나', '어머나', 'Jang Yoon Jeong', '장윤정', 306723077, 'oh my!', 'K-Pop', 'ETC', 2003, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/7a/8b/2b/7a8b2b6c-5522-22da-88fe-2cb0341a6968/mzaf_6744466964040131434.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/a4/a2/c9/a4a2c956-f1cc-6c2c-ab7b-f1c946311e66/cover_KM0016412_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/oh-my/1653754048?i=1653754052&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '어머나!' AS alias, '어머나' AS normalized UNION ALL SELECT @song_id, 'oh my!', 'ohmy') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1562005525, '사랑의 배터리', '사랑의 배터리', '사랑의배터리', 'HONG JIN YOUNG', '홍진영', 353481791, '사랑의 배터리 - Single', 'K-Pop', 'ETC', 2009, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/1a/81/3c/1a813ccc-3300-3e8a-a825-c92056fcc362/mzaf_2539861694896649905.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/b2/00/76/b200760d-e4de-3b86-29af-8aacd51711df/3000.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%82%AC%EB%9E%91%EC%9D%98-%EB%B0%B0%ED%84%B0%EB%A6%AC/1562005524?i=1562005525&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '사랑의 배터리' AS alias, '사랑의배터리' AS normalized UNION ALL SELECT @song_id, 'love battery', 'lovebattery') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1733408083, '엄지 척', '엄지척', '엄지척', 'Hong Jin young', '홍진영', 1669487233, 'Lots of Love', 'K-Pop', 'ETC', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/1f/79/f6/1f79f6aa-a8de-ddc8-5264-13b5c65d6a02/mzaf_1606180111588247800.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/dd/c6/98/ddc6980c-4397-05bf-970a-95ebdaa5438b/cover_KM0008151_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%97%84%EC%A7%80-%EC%B2%99/1733408078?i=1733408083&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '엄지 척' AS alias, '엄지척' AS normalized UNION ALL SELECT @song_id, 'thumbs up', 'thumbsup') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1647061976, '10분내로', '10분 내로', '10분내로', 'Kim Yonja', '김연자', 353475201, '블링블링', 'Trot', 'ETC', 2009, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/b4/67/07/b467077a-d56d-eae6-ea63-2c413afe272d/mzaf_4221973634130991627.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/2d/33/d3/2d33d3ff-d3ac-b7b0-131a-01bc905eee0e/8809704620857_cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/10%EB%B6%84%EB%82%B4%EB%A1%9C/1647061972?i=1647061976&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '10분내로' AS alias, '10분내로' AS normalized UNION ALL SELECT @song_id, 'within 10 minutes', 'within10minutes' UNION ALL SELECT @song_id, '십분내로', '십분내로') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1681527591, '곤드레만드레', '곤드레만드레', '곤드레만드레', '박현빈', '박현빈', 1681517121, 'Gondre Mandre', 'Mandopop', 'ETC', 2006, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview126/v4/76/a8/d5/76a8d53e-b2a1-90e0-9b15-8808b8bbad80/mzaf_3282622358790386155.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/63/bf/8e/63bf8e8f-5ce6-5b57-4830-e53a6367751a/6942870318974.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EA%B3%A4%EB%93%9C%EB%A0%88%EB%A7%8C%EB%93%9C%EB%A0%88/1681527590?i=1681527591&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '곤드레만드레' AS alias, '곤드레만드레' AS normalized UNION ALL SELECT @song_id, 'dead drunk', 'deaddrunk') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1506119624, 'Trust in Me', '이제 나만 믿어요', '이제나만믿어요', 'Lim Young Woong', '임영웅', 1495289940, 'Mr. Trot Winner Song - Single', 'K-Pop', 'ETC', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/5d/9e/39/5d9e3911-122e-4ec3-5cfc-f5f1f711839c/mzaf_12905309787977617248.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/5f/4b/a9/5f4ba97c-1449-9392-988f-9b1acf24c1fb/cover_-_DS.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/trust-in-me/1506119622?i=1506119624&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '이제 나만 믿어요' AS alias, '이제나만믿어요' AS normalized UNION ALL SELECT @song_id, 'Trust in Me', 'trustinme') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1589204991, 'Love Always Run Away', '사랑은 늘 도망가', '사랑은늘도망가', 'Lim Young Woong', '임영웅', 1495289940, 'Young Lady And Gentleman (Original Television Soundtrack), Pt. 2 - Single', 'Soundtrack', 'ETC', 2021, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ae/90/84/ae908405-9d12-f14e-9a04-915a9598042c/mzaf_9716171885961585856.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/fa/64/36/fa64368b-7f42-f708-d7bb-62bed44510e5/191953142210.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/love-always-run-away/1589204990?i=1589204991&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '사랑은 늘 도망가' AS alias, '사랑은늘도망가' AS normalized UNION ALL SELECT @song_id, 'Love Always Run Away', 'lovealwaysrunaway' UNION ALL SELECT @song_id, 'love always runs away', 'lovealwaysrunsaway') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1698688649, 'London Boy', 'London Boy', 'londonboy', 'Lim Young Woong', '임영웅', 1495289940, 'Polaroid - Single', 'Rock', 'ETC', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/5c/f6/d8/5cf6d87a-8afc-0d57-faaa-904abf4a7ff1/mzaf_10854635830039784071.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/58/91/3c/58913c27-116a-952d-eb15-93105125fbd1/8809912832806.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/london-boy/1698688648?i=1698688649&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'London Boy' AS alias, 'londonboy' AS normalized UNION ALL SELECT @song_id, '런던보이', '런던보이') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1620461523, '사랑은 아무나 하나', '사랑은 아무나 하나', '사랑은아무나하나', 'Tae Jin Ah', '태진아', 349630455, '가수왕 태진아 골든 베스트 (NONE)', 'Trot', 'ETC', 2000, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview122/v4/d8/90/5d/d8905d89-fcd4-6694-6c3d-fcdb3d224414/mzaf_4894742490646929781.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/27/eb/21/27eb21ae-99bd-ed0a-86c9-94dc55d754f5/8806384513455_cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%82%AC%EB%9E%91%EC%9D%80-%EC%95%84%EB%AC%B4%EB%82%98-%ED%95%98%EB%82%98/1620461521?i=1620461523&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '사랑은 아무나 하나' AS alias, '사랑은아무나하나' AS normalized UNION ALL SELECT @song_id, 'love is not for everyone', 'loveisnotforeveryone') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1678214051, 'At Andong Station', '안동역에서', '안동역에서', 'Jin Sung', '진성', 351979843, 'Your Love / At the Andong Station', 'Trot', 'ETC', 2012, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/3a/2d/e0/3a2de03d-bd57-ba52-26ad-3b5604145ae0/mzaf_6046860728842369137.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/f9/e3/2b/f9e32b1d-4c0d-9acb-68a2-5fb3c62070dc/8806184755888_cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/at-andong-station/1678214048?i=1678214051&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '안동역에서' AS alias, '안동역에서' AS normalized UNION ALL SELECT @song_id, 'At Andong Station', 'atandongstation') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1545082638, '보릿고개', '보릿고개', '보릿고개', 'Jin Sung', '진성', 351979843, '가지마 - EP', 'Trot', 'ETC', 2015, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/fe/39/ab/fe39abb7-379e-66b0-ad06-3fde858f1495/mzaf_3462099059455832520.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/b6/04/46/b6044693-5862-71ec-8a62-50fbb110c06e/8809550010871.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EB%B3%B4%EB%A6%BF%EA%B3%A0%EA%B0%9C/1545082634?i=1545082638&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '보릿고개' AS alias, '보릿고개' AS normalized) AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1625242503, 'Piggy Back', '어부바', '어부바', 'Jang Yoon Jeong', '장윤정', 306723077, 'Later Later (NONE)', 'Trot', 'ETC', 2006, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview112/v4/c5/57/2d/c5572d22-cf06-6b1f-1d2d-daeee6292acc/mzaf_14806643997018931543.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/2a/21/51/2a215180-2988-dc7b-03b4-13a23f5d753d/8806384500585_cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/piggy-back/1625242499?i=1625242503&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '어부바' AS alias, '어부바' AS normalized UNION ALL SELECT @song_id, 'Piggy Back', 'piggyback') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1733408085, '잘가라', '잘가라', '잘가라', 'Hong Jin young', '홍진영', 1669487233, 'Lots of Love', 'K-Pop', 'ETC', 2018, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/f6/76/0d/f6760dc9-6bed-4c5e-a035-df76bb5e1783/mzaf_17453505036512855408.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/dd/c6/98/ddc6980c-4397-05bf-970a-95ebdaa5438b/cover_KM0008151_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%9E%98%EA%B0%80%EB%9D%BC/1733408078?i=1733408085&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '잘가라' AS alias, '잘가라' AS normalized) AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);

-- 드라마 OST 명장면
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultsee', @owner, '드라마 OST 명장면', '드라마 장면이 같이 떠오르는 OST예요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, 'OST');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '드라마');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '보통');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1617966689, 'Back in Time', '시간을 거슬러', '시간을거슬러', 'Lyn', '린', 345292912, 'The Moon That Embraces the Sun, Pt. 2 (Original Television Soundtrack) - Single', 'TV Soundtrack', 'BALLAD', 2012, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview112/v4/f7/68/dc/f768dcb3-26b2-8c31-0173-ff1d293c4fb1/mzaf_6797532852149361910.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/5c/c1/7a/5cc17a08-bcf1-3938-4c30-3bc06973b50b/8806384528688_cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/back-in-time/1617966687?i=1617966689&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '시간을 거슬러' AS alias, '시간을거슬러' AS normalized UNION ALL SELECT @song_id, 'Back in Time', 'backintime') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1569279827, 'Stay With Me', 'Stay With Me', 'staywithme', 'CHANYEOL & Punch', '찬열, 펀치', 935192676, 'Guardian, Pt. 1 (Original Television Soundtrack) - Single', 'Soundtrack', 'BALLAD', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview115/v4/e6/e2/fe/e6e2fe00-18ba-5139-fa00-64f74640a254/mzaf_1562327115195278475.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/a9/0e/cf/a90ecfd1-0fe4-0fc9-10ab-a6ee62e127ba/8809534460814_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/stay-with-me/1569279826?i=1569279827&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Stay With Me' AS alias, 'staywithme' AS normalized UNION ALL SELECT @song_id, '스테이위드미', '스테이위드미') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1570577415, 'If It Is You', '너였다면', '너였다면', 'Jung Seung Hwan', '정승환', 949319364, 'Another Miss Oh, Pt. 5 (Original Television Soundtrack) - Single', 'Soundtrack', 'BALLAD', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/e9/aa/e4/e9aae4d4-7d82-a3cc-ea86-28d486900d41/mzaf_11179784791999331943.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/66/4a/11/664a11b9-a062-8685-0787-17dae2bdb03d/8809484115420_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/if-it-is-you/1570577414?i=1570577415&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '너였다면' AS alias, '너였다면' AS normalized UNION ALL SELECT @song_id, 'If It Is You', 'ifitisyou' UNION ALL SELECT @song_id, 'if it was you', 'ifitwasyou') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1265767389, 'Always', 'Always', 'always', 'YOON MIRAE', '윤미래', 326451219, 'Descendants of the Sun, Pt. 1 (Original Television Soundtrack) - Single', 'Soundtrack', 'BALLAD', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/fe/be/0a/febe0af2-06e4-2c1b-6c5f-f109f91e9513/mzaf_2338270406517039880.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/a7/1e/78/a71e78e3-9f25-b4da-d4ad-325c4801dbc7/8809492014289.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/always/1265767371?i=1265767389&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Always' AS alias, 'always' AS normalized UNION ALL SELECT @song_id, '올웨이즈', '올웨이즈') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1569279910, 'Your Shampoo Scent in the Flowers', '흔들리는 꽃들 속에서 네 샴푸향이 느껴진거야', '흔들리는꽃들속에서네샴푸향이느껴진거야', 'Jang Beom June', '장범준', 910423281, 'Be Melodramatic, Pt. 3 (Original Television Soundtrack) - Single', 'Soundtrack', 'BALLAD', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview115/v4/78/e8/d9/78e8d967-c18e-783f-9c23-ddb0c5d8815d/mzaf_9666925956880612951.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/20/af/87/20af8721-da52-f5d5-e57b-83a61b5ae5d3/8809658316127_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/your-shampoo-scent-in-the-flowers/1569279718?i=1569279910&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '흔들리는 꽃들 속에서 네 샴푸향이 느껴진거야' AS alias, '흔들리는꽃들속에서네샴푸향이느껴진거야' AS normalized UNION ALL SELECT @song_id, '흔들리는 꽃들 속에서', '흔들리는꽃들속에서' UNION ALL SELECT @song_id, '흔꽃샴', '흔꽃샴' UNION ALL SELECT @song_id, 'Your Shampoo Scent in the Flowers', 'yourshampooscentintheflowers') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1497419785, '시작', '시작', '시작', 'Gaho', '가호', 1071214298, 'ITAEWON CLASS  (Original Television Soundtrack) Pt.2 - Single', 'TV Soundtrack', 'BALLAD', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/41/4f/0c/414f0c9b-1511-a029-0449-c7e7990677df/mzaf_2355620128791283172.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/0d/76/71/0d7671f1-ff7c-ba35-5365-a7a6aff2034b/8809691088258.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%8B%9C%EC%9E%91/1497419783?i=1497419785&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '시작' AS alias, '시작' AS normalized UNION ALL SELECT @song_id, 'start', 'start') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1498034978, '돌덩이', '돌덩이', '돌덩이', 'Ha Hyun Woo', '하현우', 976515194, 'ITAEWON CLASS (Original Television Soundtrack), Pt. 3 - Single', 'TV Soundtrack', 'BALLAD', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/b4/0c/be/b40cbee5-db04-bdae-20f6-c657234a11cc/mzaf_8972490247639963273.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/92/63/11/92631148-e5ba-94d5-8227-2c6e0cb3642c/8809691088494.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EB%8F%8C%EB%8D%A9%EC%9D%B4/1498034977?i=1498034978&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '돌덩이' AS alias, '돌덩이' AS normalized UNION ALL SELECT @song_id, 'stone block', 'stoneblock') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1570389411, 'Aloha', '아로하', '아로하', '조정석', '조정석', 667765988, 'HOSPITAL PLAYLIST, Pt. 3 (Original Television Soundtrack) - Single', 'サウンドトラック', 'BALLAD', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/fc/3a/bd/fc3abdf5-30da-ef9c-3530-9daff24b64cf/mzaf_3711821529661274546.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/02/54/a1/0254a1c2-8ff7-d2e6-b45b-f5720fbcaf18/8809704413695_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/aloha/1570389407?i=1570389411&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '아로하' AS alias, '아로하' AS normalized UNION ALL SELECT @song_id, 'Aloha', 'aloha') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1569280565, 'Beautiful', 'Beautiful', 'beautiful', 'Crush', '크러쉬', 958641367, 'Guardian, Pt. 4 (Original Television Soundtrack) - Single', 'Soundtrack', 'BALLAD', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview115/v4/41/e2/d1/41e2d146-6b36-94b7-9fab-527adc117622/mzaf_15100695928980147311.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/55/92/c4/5592c4a2-fe72-2302-0edb-0133f4548abb/8809534461279_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/beautiful/1569280564?i=1569280565&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Beautiful' AS alias, 'beautiful' AS normalized UNION ALL SELECT @song_id, '뷰티풀', '뷰티풀') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1859810437, 'My Destiny', 'My Destiny', 'mydestiny', 'Lyn', '린', 345292912, 'My Love From the Star (Original Soundtrack) Part 1 - Single', 'Soundtrack', 'BALLAD', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/84/8a/7e/848a7e71-3ef3-9145-271a-12bdf89f4c7b/mzaf_9467932224135475022.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/b4/ff/83/b4ff83d4-23f6-2eb8-3343-8427e58a9645/191953489452.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/my-destiny/1859810436?i=1859810437&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'My Destiny' AS alias, 'mydestiny' AS normalized UNION ALL SELECT @song_id, '마이데스티니', '마이데스티니') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1609910933, 'Love, Maybe', '사랑인가 봐', '사랑인가봐', 'MeloMance', '멜로망스', 975450659, 'Love, Maybe (A Business Proposal Original Soundtrack Special Track) - Single', 'Soundtrack', 'BALLAD', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/41/10/ee/4110ee0c-7e0b-b0c7-e6b3-1d5288dc377f/mzaf_1679421330560011573.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/50/f0/fc/50f0fcea-7360-47c0-37d6-4440e97e2862/cover_KM0014772_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/love-maybe/1609910932?i=1609910933&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '사랑인가봐' AS alias, '사랑인가봐' AS normalized UNION ALL SELECT @song_id, 'Love, Maybe', 'lovemaybe') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1754622713, 'The Person', '그 사람', '그사람', 'Lee Seung Chul', '이승철', 377873411, 'Baking King, Kim Takgu (Original Soundtrack) Part.3 - The Person - Single', 'Soundtrack', 'BALLAD', 2010, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/fb/dc/b7/fbdcb75b-a04a-053a-f423-70c373313e85/mzaf_4634895364152392247.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/4a/df/1e/4adf1e9f-0865-c2a1-ef7a-60a961440ced/191953374192.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/the-person/1754622712?i=1754622713&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '그 사람' AS alias, '그사람' AS normalized UNION ALL SELECT @song_id, 'The Person', 'theperson' UNION ALL SELECT @song_id, 'that person', 'thatperson') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1804699360, '안녕', '안녕', '안녕', 'Paul Kim', '폴킴', 657331568, 'Hotel del Luna (Original Television Soundtrack), Pt. 10 - Single', 'K-Pop', 'BALLAD', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/52/cb/40/52cb4062-ff75-a5ab-fb77-683008a27e3c/mzaf_12295896155119828140.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/67/cd/62/67cd628c-c5c2-6c85-83ba-6e0da4ad6fb4/cover_KM0008875_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%95%88%EB%85%95/1804699359?i=1804699360&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '안녕' AS alias, '안녕' AS normalized UNION ALL SELECT @song_id, 'hello', 'hello') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);

-- 혼코노 애창곡
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultsef', @owner, '혼코노 애창곡', '코인노래방에서 혼자 목 풀 때 부르는 노래예요. 다 아는 노래라 쉬워요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '노래방');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '애창곡');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '쉬움');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1443714698, 'I Guess I Loved You', '사랑했나봐', '사랑했나봐', 'Yoon Do Hyun', '윤도현', 402931804, 'Difference', 'Rock', 'BALLAD', 2005, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/3c/db/0b/3cdb0b88-ecb5-2ecf-d891-d3860faa70c2/mzaf_6489936539209679519.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/a4/b8/04/a4b804a0-a2c6-e3ce-ca8c-cd7738208d03/10UMGIM29689.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/i-guess-i-loved-you/1443714678?i=1443714698&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '사랑했나 봐' AS alias, '사랑했나봐' AS normalized UNION ALL SELECT @song_id, 'I Guess I Loved You', 'iguessilovedyou') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1454772759, '나에게로 떠나는 여행', '나에게로 떠나는 여행', '나에게로떠나는여행', 'Buzz', '버즈', 367784725, 'Buzz Effect', 'Rock', 'BALLAD', 2005, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/1d/ca/9e/1dca9e3b-d519-69ed-3676-1be22ccf4ce2/mzaf_14907748497837134325.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/fe/c3/f6/fec3f68e-0310-313e-2c32-a334cbb999ef/8007002.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EB%82%98%EC%97%90%EA%B2%8C%EB%A1%9C-%EB%96%A0%EB%82%98%EB%8A%94-%EC%97%AC%ED%96%89/1454772754?i=1454772759&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '나에게로 떠나는 여행' AS alias, '나에게로떠나는여행' AS normalized UNION ALL SELECT @song_id, 'travel to me', 'traveltome') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1570375886, 'Only Then', '그때 헤어지면 돼', '그때헤어지면돼', 'Roy Kim', '로이킴', 572430917, 'Only Then - Single', 'K-Pop', 'BALLAD', 2018, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/3c/fc/10/3cfc1006-8071-f8b3-04ef-a3838227a460/mzaf_3310432674775811907.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/db/5f/31/db5f31dc-09bf-663f-508a-0f846e64f4ce/8809603540140_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/only-then/1570375885?i=1570375886&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '그때 헤어지면 돼' AS alias, '그때헤어지면돼' AS normalized UNION ALL SELECT @song_id, 'Only Then', 'onlythen') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (639483987, 'Bom Bom Bom', '봄봄봄', '봄봄봄', 'Roy Kim', '로이킴', 572430917, 'Bom Bom Bom - Single', 'K-Pop', 'BALLAD', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/68/a1/e4/68a1e4d4-21ce-4d8b-cc4c-649e782550a0/mzaf_6936957834253392161.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music/v4/3e/ef/bd/3eefbdd3-0555-ab24-714b-df7d32c7fb30/asset.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/bom-bom-bom/639483978?i=639483987&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '봄 봄 봄' AS alias, '봄봄봄' AS normalized UNION ALL SELECT @song_id, 'Bom Bom Bom', 'bombombom') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1633628323, 'Old Song', '오래된 노래', '오래된노래', 'Standing Egg', '스탠딩 에그', 369145205, 'Old Song - Single', 'K-Pop', 'BALLAD', 2012, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/70/c9/7e/70c97efc-4b11-1539-68e1-aebe9451d407/mzaf_7898512364640377812.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/a9/f6/67/a9f667a4-76e0-043d-7d69-f3dcb4609ebd/cover_KM0010565_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/old-song/1633628322?i=1633628323&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '오래된 노래' AS alias, '오래된노래' AS normalized UNION ALL SELECT @song_id, 'Old Song', 'oldsong') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (924299303, 'Making a New Ending for This Story', '이 소설의 끝을 다시 써보려 해', '이소설의끝을다시써보려해', 'Han Dong Geun', '한동근', 578840142, 'Making a New Ending for This Story - Single', 'K-Pop', 'BALLAD', 2014, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/f0/79/7d/f0797d20-36a2-2f93-c2a5-b667fc7da21f/mzaf_9045832295375535070.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/cd/84/20/cd8420d1-f78b-c2e5-af95-8805069b4301/dj.vkydpgas.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/making-a-new-ending-for-this-story/924299297?i=924299303&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '이소설의 끝을 다시 써보려해' AS alias, '이소설의끝을다시써보려해' AS normalized UNION ALL SELECT @song_id, 'Making a New Ending for This Story', 'makinganewendingforthisstory' UNION ALL SELECT @song_id, '이소끝', '이소끝') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1423480573, 'Goose''s Dream', '거위의 꿈', '거위의꿈', 'Insooni', '인순이', 372903362, 'Goose''s Dream: To All Dreamers - EP', 'K-Pop', 'BALLAD', 2007, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/1a/3e/8c/1a3e8c8a-8da0-3580-dac9-3d212a1daa3f/mzaf_8978845291920582489.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music118/v4/b4/18/ee/b418eedb-c3cd-0a44-9898-aa5f12077021/115673_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/gooses-dream/1423480473?i=1423480573&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '거위의 꿈' AS alias, '거위의꿈' AS normalized UNION ALL SELECT @song_id, 'Goose''s Dream', 'goosesdream') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1567544638, 'Traffic Light', '신호등', '신호등', 'LEE Mujin', '이무진', 1567544636, 'Traffic Light - Single', 'K-Pop', 'BALLAD', 2021, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/9c/b5/3a/9cb53a36-d58f-d9a8-b23c-5bc1d28ef431/mzaf_17732560313905705620.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/1b/d7/a3/1bd7a3bb-7c77-7a72-dd2e-dfb614c60182/cover-_ONLINE_COVER_0506.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/traffic-light/1567544635?i=1567544638&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '신호등' AS alias, '신호등' AS normalized UNION ALL SELECT @song_id, 'Traffic Light', 'trafficlight') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1620807860, 'Dear my X', '나의 X에게', '나의x에게', 'KyoungSeo', '경서', 1540527249, 'Dear my X - Single', 'K-Pop', 'BALLAD', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/64/7f/8d/647f8dce-b39f-bbf1-c1b6-77002923ec6a/mzaf_12164954181560298102.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/76/56/b9/7656b942-95f7-acaa-1a0e-e1c24730ceec/cover_KM0015153_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/dear-my-x/1620807858?i=1620807860&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '나의 X에게' AS alias, '나의x에게' AS normalized UNION ALL SELECT @song_id, 'Dear my X', 'dearmyx' UNION ALL SELECT @song_id, '나의 엑스에게', '나의엑스에게') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1617997270, 'Timeless', 'Timeless', 'timeless', 'SG Wannabe', 'SG워너비', 390605605, 'SG Wanna Be+', 'K-Pop', 'BALLAD', 2004, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/7f/63/4e/7f634edd-85ee-be8c-4f53-5c06d2735dde/mzaf_3599924972790554841.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/da/93/81/da9381dd-b6ae-29b3-fb46-a61b8441c57a/08809309171686_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/timeless/1617997266?i=1617997270&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Timeless' AS alias, 'timeless' AS normalized UNION ALL SELECT @song_id, '타임리스', '타임리스') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1804714937, '8282', '8282', '8282', 'DAVICHI', '다비치', 462672399, 'Davichi In Wonderland - EP', 'K-Pop', 'BALLAD', 2009, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/4e/d0/99/4ed0990f-022d-294f-86ca-33a09d9b260a/mzaf_16772270836805044807.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/6b/5c/4d/6b5c4db9-9c5e-ca69-d8f2-b6e4ca363617/cover_KM0002247_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/8282/1804714936?i=1804714937&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '8282' AS alias, '8282' AS normalized UNION ALL SELECT @song_id, '팔이팔이', '팔이팔이') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (444687268, 'Hold My Hand', '내 손을 잡아', '내손을잡아', 'IU', '아이유', 409076743, 'My Last Love (Original Television Soundtrack), Pt. 4 - Single', 'K-Pop', 'BALLAD', 2011, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/a1/b4/4c/a1b44c71-9020-c49e-6787-c44cdd77a257/mzaf_3708565901874779678.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music/9a/32/c3/mzi.xhujnhaf.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/hold-my-hand/444687177?i=444687268&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '내 손을 잡아' AS alias, '내손을잡아' AS normalized UNION ALL SELECT @song_id, 'Hold My Hand', 'holdmyhand') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1569281536, 'Gotta Go', '벌써 12시', '벌써12시', 'CHUNG HA', '청하', 1148527055, 'Gotta Go - Single', 'K-Pop', 'BALLAD', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview115/v4/5f/fd/0c/5ffd0c6e-e65f-6b63-ef27-f6bb1b27ee11/mzaf_2533197290116249031.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/11/4a/df/114adf21-6bc8-f41b-fd13-918ae4f48e81/8809603549129_Cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/gotta-go/1569281535?i=1569281536&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '벌써 12시' AS alias, '벌써12시' AS normalized UNION ALL SELECT @song_id, 'Gotta Go', 'gottago' UNION ALL SELECT @song_id, '벌써 열두시', '벌써열두시') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);

-- 누구나 아는 팝송
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultseg', @owner, '누구나 아는 팝송', '영어 제목도 한글로 쳐도 돼요. 예) 셰이프 오브 유', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '팝');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '해외');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '보통');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1193701392, 'Shape of You', 'Shape of You', 'shapeofyou', 'Ed Sheeran', '에드 시런', 183313439, '÷ (Deluxe)', 'Pop', 'ETC', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/44/c7/4f/44c74f0d-72dc-6143-d4d0-ba14d661ca0d/mzaf_9566898362556366703.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/15/e6/e8/15e6e8a4-4190-6a8b-86c3-ab4a51b88288/190295851286.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/shape-of-you/1193701079?i=1193701392&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Shape of You' AS alias, 'shapeofyou' AS normalized UNION ALL SELECT @song_id, '셰이프 오브 유', '셰이프오브유' UNION ALL SELECT @song_id, '쉐입 오브 유', '쉐입오브유' UNION ALL SELECT @song_id, '쉐이프오브유', '쉐이프오브유') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (943946671, 'Uptown Funk (feat. Bruno Mars)', 'Uptown Funk', 'uptownfunk', 'Mark Ronson', '마크 론슨, 브루노 마스', 14400049, 'Uptown Special', 'Pop', 'ETC', 2014, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/91/99/1f/91991fe5-aa77-87e4-edbc-6d68c95e5f18/mzaf_10685317694850942114.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/7e/30/c5/7e30c572-aa47-5f7b-c6fd-42d50cd2c56d/886444959797.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/uptown-funk-feat-bruno-mars/943946661?i=943946671&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Uptown Funk' AS alias, 'uptownfunk' AS normalized UNION ALL SELECT @song_id, '업타운펑크', '업타운펑크') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1450695739, 'bad guy', 'bad guy', 'badguy', 'Billie Eilish', '빌리 아일리시', 1065981054, 'WHEN WE ALL FALL ASLEEP, WHERE DO WE GO?', 'Alternative', 'ETC', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/c3/87/1f/c3871f7e-3260-d615-1c66-5fdca2c3a48f/mzaf_10721331211699880949.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/1a/37/d1/1a37d1b1-8508-54f2-f541-bf4e437dda76/19UMGIM05028.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/bad-guy/1450695723?i=1450695739&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'bad guy' AS alias, 'badguy' AS normalized UNION ALL SELECT @song_id, '배드가이', '배드가이') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1499378607, 'Blinding Lights', 'Blinding Lights', 'blindinglights', 'The Weeknd', '위켄드', 479756766, 'After Hours', 'R&B/Soul', 'ETC', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/19/d6/60/19d660ff-e3a9-8377-15a3-ce4b28e89cac/mzaf_18422426156481158187.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/6f/bc/e6/6fbce6c4-c38c-72d8-4fd0-66cfff32f679/20UMGIM12176.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/blinding-lights/1499378108?i=1499378607&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Blinding Lights' AS alias, 'blindinglights' AS normalized UNION ALL SELECT @song_id, '블라인딩라이츠', '블라인딩라이츠') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1544491998, 'Someone Like You', 'Someone Like You', 'someonelikeyou', 'Adele', '아델', 262836961, '21', 'Pop', 'ETC', 2011, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/08/22/2e/08222e25-43f5-20e6-a442-b8127ac83368/mzaf_1689070223363740216.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/eb/ca/25/ebca2596-cd1e-b295-91a3-771c868d0a79/191404113868.png/100x100bb.jpg', 'https://music.apple.com/us/album/someone-like-you/1544491232?i=1544491998&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Someone Like You' AS alias, 'someonelikeyou' AS normalized UNION ALL SELECT @song_id, '썸원 라이크 유', '썸원라이크유' UNION ALL SELECT @song_id, '섬원라이크유', '섬원라이크유') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1544491233, 'Rolling in the Deep', 'Rolling in the Deep', 'rollinginthedeep', 'Adele', '아델', 262836961, '21', 'Pop', 'ETC', 2010, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/4c/4f/03/4c4f032a-3d2b-853d-da81-996602355b42/mzaf_11625850023134180491.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/eb/ca/25/ebca2596-cd1e-b295-91a3-771c868d0a79/191404113868.png/100x100bb.jpg', 'https://music.apple.com/us/album/rolling-in-the-deep/1544491232?i=1544491233&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Rolling in the Deep' AS alias, 'rollinginthedeep' AS normalized UNION ALL SELECT @song_id, '롤링인더딥', '롤링인더딥') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1440661545, 'Baby (feat. Ludacris)', 'Baby', 'baby', 'Justin Bieber', '저스틴 비버', 320569549, 'My World 2.0 (Bonus Track Version)', 'Pop', 'ETC', 2010, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/89/66/d3/8966d3cb-68eb-5f2c-fef8-4ac420721387/mzaf_3044382270474258872.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/b9/0a/b4/b90ab45a-07b1-0bcc-331c-c496a21d07e4/10UMGIM01134.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/baby-feat-ludacris/1440661543?i=1440661545&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Baby' AS alias, 'baby' AS normalized UNION ALL SELECT @song_id, '베이비', '베이비') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (863835363, 'Happy (From "Despicable Me 2")', 'Happy', 'happy', 'Pharrell Williams', '퍼렐 윌리엄스', 1361068, 'G I R L', 'Pop', 'ETC', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/ed/a0/19/eda019cf-2794-66d1-208d-2e2e74c26c3d/mzaf_16469762943852039623.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/76/ff/5e/76ff5ee0-7ab4-2ac2-2598-486a9ccc06e1/886444516877.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/happy-from-despicable-me-2/863835302?i=863835363&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Happy' AS alias, 'happy' AS normalized UNION ALL SELECT @song_id, '해피', '해피') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1575203930, 'Dance Monkey', 'Dance Monkey', 'dancemonkey', 'Tones And I', '톤즈 앤 아이', 1488123516, 'Welcome to the Madhouse (Deluxe)', 'Alternative', 'ETC', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ec/f5/e1/ecf5e124-0b56-e11b-078d-e21d85abf79d/mzaf_14396866678275226571.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/2a/62/0a/2a620a1e-3e10-2886-2b8e-7a4f3ddfc6bf/075679775092.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/dance-monkey/1575203352?i=1575203930&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Dance Monkey' AS alias, 'dancemonkey' AS normalized UNION ALL SELECT @song_id, '댄스몽키', '댄스몽키') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1440855562, 'Sugar', 'Sugar', 'sugar', 'Maroon 5', '마룬 5', 1798556, 'V (Deluxe)', 'Pop', 'ETC', 2014, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/1b/3f/68/1b3f68e0-3c42-f367-cd0f-e46c746e0668/mzaf_15052021441666328650.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/b7/25/76/b72576f1-072e-3da2-60d5-2724a9bccf4a/14UMGIM31673.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/sugar/1440855456?i=1440855562&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Sugar' AS alias, 'sugar' AS normalized UNION ALL SELECT @song_id, '슈가', '슈가' UNION ALL SELECT @song_id, '슈거', '슈거') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1447401620, 'Despacito', 'Despacito', 'despacito', 'Luis Fonsi & Daddy Yankee', '루이스 폰시', 102834, 'VIDA', 'Pop Latino', 'ETC', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/0d/cb/ec/0dcbec41-5e9e-bd09-7cdd-fdff44acdf78/mzaf_17345185466754008149.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/e2/ef/f0/e2eff0bc-c51d-7de5-9280-6891ddcee71b/18UMGIM85289.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/despacito/1447401519?i=1447401620&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Despacito' AS alias, 'despacito' AS normalized UNION ALL SELECT @song_id, '데스파시토', '데스파시토') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1468166468, 'Old Town Road', 'Old Town Road', 'oldtownroad', 'Lil Nas X', '릴 나스 엑스', 1400730578, '7', 'Pop', 'ETC', 2018, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/32/9c/42/329c4214-8cce-5382-aa92-fe87e013f3d5/mzaf_14962210134357559640.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/07/d4/c3/07d4c33e-b793-d78f-bb1b-52f1e224da88/886447788264.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/old-town-road/1468166325?i=1468166468&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Old Town Road' AS alias, 'oldtownroad' AS normalized UNION ALL SELECT @song_id, '올드타운로드', '올드타운로드') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1551179407, 'Levitating', 'Levitating', 'levitating', 'Dua Lipa', '두아 리파', 1031397873, 'Future Nostalgia (The Moonlight Edition)', 'Pop', 'ETC', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/0f/94/3d/0f943d20-08b5-cfec-2d5a-6a3cab0e52a4/mzaf_10014388327615840056.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/96/93/54/969354a7-8985-7833-7160-93e38110b745/190295042998.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/levitating/1551178998?i=1551179407&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Levitating' AS alias, 'levitating' AS normalized UNION ALL SELECT @song_id, '레비테이팅', '레비테이팅') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1122773680, 'Viva La Vida', 'Viva la Vida', 'vivalavida', 'Coldplay', '콜드플레이', 471744, 'Viva La Vida or Death and All His Friends', 'Alternative', 'ETC', 2008, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/a3/30/8e/a3308eed-d8b7-e0b3-f09d-5e1b0f4d660a/mzaf_8517946447501075134.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/52/aa/85/52aa851f-15b7-6322-f91f-df84b15b7b19/190295978044.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/viva-la-vida/1122773394?i=1122773680&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Viva La Vida' AS alias, 'vivalavida' AS normalized UNION ALL SELECT @song_id, '비바라비다', '비바라비다') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 13, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1440618281, 'Let It Go', 'Let It Go', 'letitgo', 'Idina Menzel', '이디나 멘젤', 3297504, 'Frozen (Original Motion Picture Soundtrack)', 'Musicals', 'ETC', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/43/5f/36/435f3609-ddd5-bc10-3dbb-ddf5872b93ce/mzaf_9461789858996596537.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/4c/5d/31/4c5d3166-3a4b-fb3c-473e-1776ff947466/13DMGIM04437.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/let-it-go/1440618177?i=1440618281&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Let It Go' AS alias, 'letitgo' AS normalized UNION ALL SELECT @song_id, '렛 잇 고', '렛잇고' UNION ALL SELECT @song_id, '다 잊어', '다잊어') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 14, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1440933651, 'Shake It Off', 'Shake It Off', 'shakeitoff', 'Taylor Swift', '테일러 스위프트', 159260351, '1989 (Deluxe Edition)', 'Pop', 'ETC', 2014, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/11/d5/6d/11d56d4a-ce23-e793-8681-70dc4d35d931/mzaf_5886436202259848624.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/a7/98/d8/a798d867-344d-2bf2-fbfe-d2d1412dcef8/14UMDIM03793.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/shake-it-off/1440933512?i=1440933651&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Shake It Off' AS alias, 'shakeitoff' AS normalized UNION ALL SELECT @song_id, '셰이크 잇 오프', '셰이크잇오프' UNION ALL SELECT @song_id, '쉐이크잇오프', '쉐이크잇오프') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 15, 0);

-- J-Pop 입문
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultseh', @owner, 'J-Pop 입문', '한국에서도 많이 들은 일본 노래예요. 한글로 읽은 제목도 정답이에요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, 'J-Pop');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '일본');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '어려움');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1542182776, '夜に駆ける', '밤을 달리다', '밤을달리다', 'YOASOBI', '요아소비', 1490256993, 'THE BOOK', 'J-Pop', 'ETC', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/04/c0/bc/04c0bcbf-399f-b668-4c1a-8eb37f63d6e3/mzaf_8386400470233731365.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/7f/8c/90/7f8c90dd-e11f-30d5-271d-4b72eee970bd/195497666737.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%E5%A4%9C%E3%81%AB%E9%A7%86%E3%81%91%E3%82%8B/1542182291?i=1542182776&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '밤을 달리다' AS alias, '밤을달리다' AS normalized UNION ALL SELECT @song_id, '夜に駆ける', '夜に駆ける' UNION ALL SELECT @song_id, '요루니 카케루', '요루니카케루' UNION ALL SELECT @song_id, 'yoru ni kakeru', 'yorunikakeru' UNION ALL SELECT @song_id, 'racing into the night', 'racingintothenight') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1707581765, 'アイドル', '아이돌', '아이돌', 'YOASOBI', '요아소비', 1490256993, 'THE BOOK 3', 'J-Pop', 'ETC', 2023, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/09/89/ff/0989ff36-24f8-20e1-e814-e023f784e623/mzaf_7376653984110547507.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/46/67/a2/4667a2e3-2ed5-777e-ab44-38890d53ba0f/197189984693.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%E3%82%A2%E3%82%A4%E3%83%89%E3%83%AB/1707581102?i=1707581765&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '아이돌' AS alias, '아이돌' AS normalized UNION ALL SELECT @song_id, 'アイドル', 'アイドル' UNION ALL SELECT @song_id, 'idol', 'idol') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1537460612, 'Lemon', 'Lemon', 'lemon', '米津玄師', '요네즈 켄시', 530814268, 'Lemon - Single', 'J-Pop', 'ETC', 2018, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/27/17/9b/27179b15-2153-25e8-d035-35fdb4d059d8/mzaf_757024838235216109.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/86/b0/9d/86b09d63-367a-563a-1e24-d5d62c220ac8/jacket_SRCL09749B00Z_550.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/lemon/1537460610?i=1537460612&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Lemon' AS alias, 'lemon' AS normalized UNION ALL SELECT @song_id, '레몬', '레몬') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1402042897, 'マリーゴールド', '마리골드', '마리골드', 'あいみょん', '아이묭', 1165017710, 'マリーゴールド - Single', 'J-Pop', 'ETC', 2018, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/fb/c3/0e/fbc30e54-8e82-8a7d-e3b7-aebefe322b9b/mzaf_1812139024199870103.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/67/34/90/67349087-0609-2be4-4963-fd4682ae8c46/190295600341.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%E3%83%9E%E3%83%AA%E3%83%BC%E3%82%B4%E3%83%BC%E3%83%AB%E3%83%89/1402042886?i=1402042897&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '마리골드' AS alias, '마리골드' AS normalized UNION ALL SELECT @song_id, 'マリーゴールド', 'マリーゴールド' UNION ALL SELECT @song_id, 'marigold', 'marigold') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1479397873, 'Pretender', 'Pretender', 'pretender', 'Official髭男dism', '오피셜 히게단디즘', 960568308, 'Traveler', 'J-Pop', 'ETC', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/71/93/7a/71937a82-5662-3d08-c78d-65179c560a6b/mzaf_4128339501254480840.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music113/v4/9c/7d/88/9c7d883d-4477-bf68-f56f-a726030a63a2/PCCA_04822.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/pretender/1479397582?i=1479397873&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Pretender' AS alias, 'pretender' AS normalized UNION ALL SELECT @song_id, '프리텐더', '프리텐더') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1706832137, '怪獣の花唄', '괴수의 꽃노래', '괴수의꽃노래', 'Vaundy', '바운디', 1487570516, 'strobo', 'ロック', 'ETC', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/55/25/9c/55259cca-cefc-96d8-a72e-5d9998679324/mzaf_4745698241765053590.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/09/89/00/09890002-b2de-3637-39b2-f6c2d34d0e93/197189854859.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%E6%80%AA%E7%8D%A3%E3%81%AE%E8%8A%B1%E5%94%84/1706831732?i=1706832137&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '괴수의 꽃노래' AS alias, '괴수의꽃노래' AS normalized UNION ALL SELECT @song_id, '怪獣の花唄', '怪獣の花唄' UNION ALL SELECT @song_id, '카이쥬노 하나우타', '카이쥬노하나우타' UNION ALL SELECT @song_id, 'kaiju no hanauta', 'kaijunohanauta') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1534620183, 'ドライフラワー', '드라이 플라워', '드라이플라워', '優里', '유우리', 1489331027, 'ドライフラワー - Single', 'ロック', 'ETC', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/98/2a/3e/982a3e95-2971-c9d8-71cb-8dc4454a3015/mzaf_2504327796965667515.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/d2/23/07/d2230757-3f9c-fccd-3cc8-333f7be09716/4547366478655.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%E3%83%89%E3%83%A9%E3%82%A4%E3%83%95%E3%83%A9%E3%83%AF%E3%83%BC/1534620182?i=1534620183&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '드라이플라워' AS alias, '드라이플라워' AS normalized UNION ALL SELECT @song_id, 'ドライフラワー', 'ドライフラワー' UNION ALL SELECT @song_id, 'dry flower', 'dryflower') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1538286723, '紅蓮華', '홍련화', '홍련화', 'LiSA', 'LiSA', 573943518, '紅蓮華 - EP', 'アニメ', 'ETC', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/d7/45/22/d7452274-6107-7ace-420b-1b509d55d067/mzaf_15546458713313472040.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/b3/ae/3b/b3ae3bd0-47cc-6349-1d0d-a01928796a62/jacket_VVXX00432B00Z_550.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%E7%B4%85%E8%93%AE%E8%8F%AF/1538286722?i=1538286723&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '홍련화' AS alias, '홍련화' AS normalized UNION ALL SELECT @song_id, '紅蓮華', '紅蓮華' UNION ALL SELECT @song_id, '구렌게', '구렌게' UNION ALL SELECT @song_id, 'gurenge', 'gurenge') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1636446946, '新時代', '신시대', '신시대', 'Ado', 'Ado', 1492604670, 'ウタの歌 ONE PIECE FILM RED', 'J-Pop', 'ETC', 2022, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/ba/99/c7/ba99c7c7-e89f-925f-3a40-6b078f3dd182/mzaf_9096013844103066202.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music122/v4/42/a3/cc/42a3cc35-fdb7-2ae7-02f3-e5a90f32eb8e/22UMGIM74128.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%E6%96%B0%E6%99%82%E4%BB%A3/1636446787?i=1636446946&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '신시대' AS alias, '신시대' AS normalized UNION ALL SELECT @song_id, '新時代', '新時代' UNION ALL SELECT @song_id, '신지다이', '신지다이' UNION ALL SELECT @song_id, 'shin jidai', 'shinjidai') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1802573542, 'うっせぇわ', '시끄러워', '시끄러워', 'Ado', 'Ado', 1492604670, 'Adoのベストアドバム', 'J-Pop', 'ETC', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/c0/15/bd/c015bdd3-f8b1-2b80-e659-e0ab39b2bdcd/mzaf_6416750532218163412.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/a6/be/c3/a6bec30f-8698-b206-73ad-a559e3f3edc6/25UMGIM35010.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%E3%81%86%E3%81%A3%E3%81%9B%E3%81%87%E3%82%8F/1802573171?i=1802573542&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '시끄러워' AS alias, '시끄러워' AS normalized UNION ALL SELECT @song_id, 'うっせぇわ', 'うっせぇわ' UNION ALL SELECT @song_id, '웃세와', '웃세와' UNION ALL SELECT @song_id, 'usseewa', 'usseewa') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1445055008, 'First Love', 'First Love', 'firstlove', '宇多田ヒカル', '우타다 히카루', 18756224, 'First Love - EP', 'J-Pop', 'ETC', 1999, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/8a/ef/99/8aef99aa-02e7-a0ed-62c2-52b8b7e0c438/mzaf_18106053477060712364.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music128/v4/d1/a6/81/d1a681b9-aa68-6148-5a50-69fd4c95cc37/00602567241966.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/first-love/1445054986?i=1445055008&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'First Love' AS alias, 'firstlove' AS normalized UNION ALL SELECT @song_id, '퍼스트러브', '퍼스트러브') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1720332181, 'Bling-Bang-Bang-Born', 'Bling-Bang-Bang-Born', 'blingbangbangborn', 'Creepy Nuts', '크리피 넛츠', 678140651, 'Bling-Bang-Bang-Born - Single', 'ヒップホップ／ラップ', 'ETC', 2024, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/5c/54/5e/5c545e9a-c8ca-c673-f85d-a74b14c2c882/mzaf_2313943576213161760.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/12/81/dc/1281dc28-48e6-5ff7-642d-6cf4d487d9e0/4547366660890.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/bling-bang-bang-born/1720332180?i=1720332181&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Bling-Bang-Bang-Born' AS alias, 'blingbangbangborn' AS normalized UNION ALL SELECT @song_id, '블링 뱅 뱅 본', '블링뱅뱅본') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1536027148, '白日', '백일', '백일', 'King Gnu', '킹누', 1258439196, '白日 - Single', 'オルタナティブ', 'ETC', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/f8/29/17/f8291760-8541-ba79-ab63-368cc9699378/mzaf_2236334770837479513.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/3e/b8/ef/3eb8ef78-c575-eb81-f982-aaec74b5fe53/jacket_BVXX01177B00Z_550.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%E7%99%BD%E6%97%A5/1536027147?i=1536027148&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '백일' AS alias, '백일' AS normalized UNION ALL SELECT @song_id, '白日', '白日' UNION ALL SELECT @song_id, '하쿠지츠', '하쿠지츠' UNION ALL SELECT @song_id, 'hakujitsu', 'hakujitsu') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1523038457, 'Zenzenzense', '전전전세', '전전전세', 'RADWIMPS', '래드윔프스', 91160335, 'Human Bloom', 'Rock', 'ETC', 2016, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/9e/80/43/9e80437b-7cd6-f491-18c5-613b83eb4230/mzaf_10227088064717027964.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/fa/1d/26/fa1d26c2-f6fa-b317-ef04-d23931e2441a/859755977873_cover.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/zenzenzense/1523038202?i=1523038457&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '전전전세' AS alias, '전전전세' AS normalized UNION ALL SELECT @song_id, '前前前世', '前前前世' UNION ALL SELECT @song_id, '젠젠젠세', '젠젠젠세' UNION ALL SELECT @song_id, 'Zenzenzense', 'zenzenzense') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 13, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1451577752, '高嶺の花子さん', '타카네의 하나코 씨', '타카네의하나코씨', 'back number', '백넘버', 302361237, 'アンコール', 'J-Pop', 'ETC', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/f6/b6/fe/f6b6fe11-9f5a-873b-db32-01f740bf4638/mzaf_13869072379295359407.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/f6/4c/e7/f64ce745-cb2a-c64c-2a18-6089665897ac/00602577303777.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/jp/album/%E9%AB%98%E5%B6%BA%E3%81%AE%E8%8A%B1%E5%AD%90%E3%81%95%E3%82%93/1451577721?i=1451577752&uo=4', 'JP')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '타카네의 하나코 씨' AS alias, '타카네의하나코씨' AS normalized UNION ALL SELECT @song_id, '高嶺の花子さん', '高嶺の花子さん' UNION ALL SELECT @song_id, '타카네노 하나코상', '타카네노하나코상') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 14, 0);

-- 겨울·크리스마스 캐럴
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultsei', @owner, '겨울·크리스마스 캐럴', '눈 오는 날 틀어 두기 좋은 겨울 노래와 캐럴이에요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '겨울');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '크리스마스');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '쉬움');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (585972803, 'All I Want for Christmas Is You', 'All I Want for Christmas Is You', 'alliwantforchristmasisyou', 'Mariah Carey', '머라이어 캐리', 91853, 'Merry Christmas', 'Christmas: Pop', 'ETC', 1994, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/df/93/49/df93491d-65a6-bb2d-eb03-9ad3b3d62438/mzaf_10792594730801509593.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/c6/b7/27/c6b727f7-3a32-6b43-cee2-05bb71daf1cf/dj.itfmdeif.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/all-i-want-for-christmas-is-you/585972750?i=585972803&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'All I Want for Christmas Is You' AS alias, 'alliwantforchristmasisyou' AS normalized UNION ALL SELECT @song_id, '올 아이 원트 포 크리스마스 이즈 유', '올아이원트포크리스마스이즈유' UNION ALL SELECT @song_id, '올아이원트포크리스마스', '올아이원트포크리스마스') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (282658482, 'Last Christmas', 'Last Christmas', 'lastchristmas', 'Wham!', '왬!', 548421, 'Twenty Five', 'Pop', 'ETC', 1984, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/88/4e/30/884e30b6-0aca-aa0a-104e-00ad6871542f/mzaf_4599357113525773661.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/47/55/0c/47550cd6-7ef5-bf86-c194-c7695d63c759/dj.xuditatj.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/last-christmas/282658449?i=282658482&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Last Christmas' AS alias, 'lastchristmas' AS normalized UNION ALL SELECT @song_id, '라스트크리스마스', '라스트크리스마스') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1444319982, 'Santa Tell Me', 'Santa Tell Me', 'santatellme', 'Ariana Grande', '아리아나 그란데', 412778295, 'Santa Tell Me - Single', 'Holiday', 'ETC', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/6b/d2/1d/6bd21d64-998e-592a-2b7e-f1a42674ce80/mzaf_1649361025127586646.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/60/c8/2b/60c82b22-cd58-cdcd-5b51-6fad7a8b7055/14UMGIM55455.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/santa-tell-me/1444319981?i=1444319982&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Santa Tell Me' AS alias, 'santatellme' AS normalized UNION ALL SELECT @song_id, '산타텔미', '산타텔미') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1440098017, 'Snowman', 'Snowman', 'snowman', 'Sia', '시아', 28721078, 'Everyday Is Christmas (Deluxe)', 'Holiday', 'ETC', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/2e/4c/43/2e4c43fb-efc6-4ea4-ffd2-141511e9a69e/mzaf_11409859438872626218.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/85/c3/21/85c32113-1c4c-571c-7602-88f568d8081c/075679861016.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/snowman/1440098012?i=1440098017&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Snowman' AS alias, 'snowman' AS normalized UNION ALL SELECT @song_id, '스노우맨', '스노우맨' UNION ALL SELECT @song_id, '눈사람', '눈사람') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (669854831, 'It''s Beginning To Look a Lot Like Christmas', 'It''s Beginning to Look a Lot Like Christmas', 'itsbeginningtolookalotlikechristmas', 'Michael Bublé', '마이클 부블레', 799597, 'Christmas', 'Holiday', 'ETC', 2011, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/ff/95/6a/ff956a33-6a60-935a-f33f-3152fbb452fe/mzaf_869252610755700544.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/37/2d/6e/372d6e16-7a32-91f0-1a03-0f2d9dbe389e/093624942788.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/its-beginning-to-look-a-lot-like-christmas/669854820?i=669854831&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'It''s Beginning To Look a Lot Like Christmas' AS alias, 'itsbeginningtolookalotlikechristmas' AS normalized UNION ALL SELECT @song_id, '잇츠 비기닝 투 룩 어 랏 라이크 크리스마스', '잇츠비기닝투룩어랏라이크크리스마스') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (854908536, 'The First Snow', '첫 눈', '첫눈', 'EXO', 'EXO', 657630070, 'Miracles in December - EP', 'Holiday', 'ETC', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/8d/87/85/8d878519-8c46-d57a-1c30-963cc793f521/mzaf_8217416531806585831.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/ae/ae/5b/aeae5b60-57e1-a742-084c-06e4fcbc6707/asset.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/the-first-snow/854908527?i=854908536&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '첫눈' AS alias, '첫눈' AS normalized UNION ALL SELECT @song_id, 'The First Snow', 'thefirstsnow') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (854908532, 'Miracles in December', '12월의 기적', '12월의기적', 'EXO', 'EXO', 657630070, 'Miracles in December - EP', 'Holiday', 'ETC', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/cd/34/84/cd34840d-2fa9-22ef-27fb-b369f9eb3c61/mzaf_15502409829847610304.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/ae/ae/5b/aeae5b60-57e1-a742-084c-06e4fcbc6707/asset.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/miracles-in-december/854908527?i=854908532&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '12월의 기적' AS alias, '12월의기적' AS normalized UNION ALL SELECT @song_id, 'Miracles in December', 'miraclesindecember' UNION ALL SELECT @song_id, '십이월의 기적', '십이월의기적') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1320693447, 'SNOW (feat. Lee Moon Sae)', '눈', '눈', 'Zion.T', '자이언티', 419393676, 'SNOW (feat. Lee Moon Sae) - Single', 'Jazz', 'ETC', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/af/56/0d/af560d05-ac95-405e-c055-9858238b3db5/mzaf_13453752721509864331.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music118/v4/96/ae/f6/96aef6b2-ba3e-639b-a680-f7e73e2e9856/KakaoTalk_Photo_2017-12-04-09-55-43_44.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/snow-feat-lee-moon-sae/1320693320?i=1320693447&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '눈' AS alias, '눈' AS normalized UNION ALL SELECT @song_id, 'SNOW', 'snow') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1527028399, 'Because It''s Christmas', '크리스마스니까', '크리스마스니까', 'Sung Si Kyung, Park Hyo Shin, Lee Seok Hoon, Seo In Guk & VIXX', '성시경, 박효신, 이석훈, 서인국, 빅스', 48218076, 'Jelly Christmas 2012 Heart Project - Single', 'K-Pop', 'ETC', 2012, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/b6/9b/72/b69b729d-d877-307e-dddf-894127afc343/mzaf_2469932158011602125.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/f1/6f/98/f16f98b6-e2b1-4f53-5784-d531d42d37d1/27._Jelly_Christmas_2012_HEART_PROJECT.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/because-its-christmas/1527028398?i=1527028399&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '크리스마스니까' AS alias, '크리스마스니까' AS normalized UNION ALL SELECT @song_id, 'Because It''s Christmas', 'becauseitschristmas') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (255615879, 'Feliz Navidad', 'Feliz Navidad', 'feliznavidad', 'José Feliciano', '호세 펠리치아노', 249044, 'Feliz Navidad', 'Holiday', 'ETC', 1970, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/f3/d0/ba/f3d0ba5b-10d3-5c9c-1d08-c995412e0ff8/mzaf_9340026112499486674.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/cf/a7/f8/cfa7f807-e9a6-758d-97e0-f1cd843b5a20/mzi.vcbwvmqu.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/feliz-navidad/255615877?i=255615879&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Feliz Navidad' AS alias, 'feliznavidad' AS normalized UNION ALL SELECT @song_id, '펠리즈 나비다', '펠리즈나비다' UNION ALL SELECT @song_id, '펠리스 나비다드', '펠리스나비다드') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1358462132, 'Jingle Bell Rock', 'Jingle Bell Rock', 'jinglebellrock', 'Bobby Helms', '바비 헬름스', 1579400, 'Jingle Bell Rock / Captain Santa Claus (And His Reindeer Space Patrol) - Single', 'Holiday', 'ETC', 1957, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/02/9c/34/029c34a9-7dd3-497d-2069-7d08c21c3641/mzaf_11113220787373983410.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/e8/18/6b/e8186bf9-5696-e721-b273-a5f173caf8c1/18UMGIM07062.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/jingle-bell-rock/1358462130?i=1358462132&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Jingle Bell Rock' AS alias, 'jinglebellrock' AS normalized UNION ALL SELECT @song_id, '징글벨 락', '징글벨락' UNION ALL SELECT @song_id, '징글 벨 록', '징글벨록') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1444032015, 'Rockin'' Around the Christmas Tree (Single)', 'Rockin'' Around the Christmas Tree', 'rockinaroundthechristmastree', 'Brenda Lee', '브렌다 리', 99320, 'Rockin'' Around the Christmas Tree', 'Holiday', 'ETC', 1958, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/b6/ff/a3/b6ffa3d2-5ec6-18fe-d003-fc3f9a6dcb4b/mzaf_2762704732138933406.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/d4/ea/6b/d4ea6b89-f9ac-f476-270d-66931315bc4c/06UMGIM02727.rgb.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/rockin-around-the-christmas-tree-single/1444032014?i=1444032015&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Rockin'' Around the Christmas Tree' AS alias, 'rockinaroundthechristmastree' AS normalized UNION ALL SELECT @song_id, '락킹 어라운드 더 크리스마스 트리', '락킹어라운드더크리스마스트리') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);

-- 아이유 노래만
INSERT INTO quiz_set (share_code, owner_id, title, description, is_public) VALUES ('defaultsej', @owner, '아이유 노래만', '아이유 노래만 모았어요. 데뷔 초부터 최근까지 섞여 있어요.', TRUE);
SET @set_id = LAST_INSERT_ID();
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '아이유');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '가수');
INSERT INTO quiz_set_tag (set_id, tag) VALUES (@set_id, '보통');
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1560113348, 'Celebrity', 'Celebrity', 'celebrity', 'IU', '아이유', 409076743, 'IU 5th Album ''LILAC''', 'K-Pop', 'ETC', 2021, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/89/f2/a5/89f2a55d-b4d8-fdcc-1dd2-274e5f783fd0/mzaf_535474567624350483.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/35/9f/83/359f83b3-1423-3153-1641-98e948b7fc65/cover_-_EDAM_5_LILAC.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/celebrity/1560113132?i=1560113348&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Celebrity' AS alias, 'celebrity' AS normalized UNION ALL SELECT @song_id, '셀러브리티', '셀러브리티' UNION ALL SELECT @song_id, '셀레브리티', '셀레브리티') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 0, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1488300930, 'Blueming', 'Blueming', 'blueming', 'IU', '아이유', 409076743, 'Love Poem - EP', 'K-Pop', 'ETC', 2019, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/15/08/47/150847d9-2c85-b6b5-a2eb-b61ceb4517e0/mzaf_168895178236497376.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/b8/b8/18/b8b81899-a984-be85-5656-ec1f2fc10227/5_Love_poem.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/blueming/1488300927?i=1488300930&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Blueming' AS alias, 'blueming' AS normalized UNION ALL SELECT @song_id, '블루밍', '블루밍') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 1, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (484346204, '너랑 나 (YOU&I)', '너랑 나', '너랑나', 'IU', '아이유', 409076743, 'Last Fantasy', 'K-Pop', 'ETC', 2011, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/e9/a7/cd/e9a7cd80-eb86-c724-6360-2881b5544cc6/mzaf_14496311500699851022.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music/61/42/2c/mzi.mezumbpd.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EB%84%88%EB%9E%91-%EB%82%98-you-i/484346200?i=484346204&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '너랑 나' AS alias, '너랑나' AS normalized UNION ALL SELECT @song_id, 'you and i', 'youandi') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 2, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1229073310, 'Palette (feat. G-DRAGON)', '팔레트', '팔레트', 'IU', '아이유', 409076743, 'Palette', 'K-Pop', 'ETC', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/1f/02/ec/1f02ec43-61e0-b241-3832-16ce29c3d280/mzaf_8074590719931790363.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music123/v4/94/ec/24/94ec2442-5add-d1ca-5eba-37f1298abfbc/cover_KM0005225_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/palette-feat-g-dragon/1229073300?i=1229073310&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '팔레트' AS alias, '팔레트' AS normalized UNION ALL SELECT @song_id, 'Palette', 'palette') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 3, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1051977842, '스물셋 Twenty-Three', '스물셋', '스물셋', 'IU', '아이유', 409076743, 'CHAT-SHIRE', 'K-Pop', 'ETC', 2015, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/de/bc/c3/debcc392-e0cb-e487-273d-13725c93e93d/mzaf_8155948164669914598.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/f8/75/d2/f875d2e2-1317-7f5a-2025-7ca9513dbb3d/COVER-.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/%EC%8A%A4%EB%AC%BC%EC%85%8B-twenty-three/1051977837?i=1051977842&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '스물셋' AS alias, '스물셋' AS normalized UNION ALL SELECT @song_id, 'twenty-three', 'twentythree' UNION ALL SELECT @song_id, '23', '23' UNION ALL SELECT @song_id, '스물셋 Twenty-Three', '스물셋twentythree') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 4, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (340375488, 'Marshmallow', '마쉬멜로우', '마쉬멜로우', 'IU', '아이유', 409076743, 'IU...IM', 'K-Pop', 'ETC', 2009, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/82/bd/58/82bd5866-f27f-bf18-a3b5-f31d873a13ad/mzaf_17195065784082699919.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music/e8/f0/8e/mzi.mmjkqcht.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/marshmallow/340375473?i=340375488&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '마쉬멜로우' AS alias, '마쉬멜로우' AS normalized UNION ALL SELECT @song_id, 'Marshmallow', 'marshmallow' UNION ALL SELECT @song_id, '마시멜로', '마시멜로') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 5, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (786863008, 'Friday (feat. Jang Yi-jeong)', '금요일에 만나요', '금요일에만나요', 'IU', '아이유', 409076743, 'Modern Times – Epilogue', 'K-Pop', 'ETC', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/6f/77/23/6f77230e-ecf1-1a51-140e-b79b0e313f99/mzaf_15239797038532698750.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music6/v4/7e/c4/63/7ec46341-e1c2-0e22-00a9-b2a11d4b559a/KM0002460-_3_-1220.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/friday-feat-jang-yi-jeong/786862990?i=786863008&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '금요일에 만나요' AS alias, '금요일에만나요' AS normalized UNION ALL SELECT @song_id, 'Friday', 'friday') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 6, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (721958301, 'The Red Shoes', '분홍신', '분홍신', 'IU', '아이유', 409076743, 'Modern Times', 'K-Pop', 'ETC', 2013, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/59/9c/ad/599cad2a-64fe-5edc-032f-f7ac4b9eacd3/mzaf_7705737858927545539.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music6/v4/b6/84/fd/b684fdae-92d3-782b-fa89-eb3b9986c2a5/KM0002335-_3_-1008.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/the-red-shoes/721958263?i=721958301&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '분홍신' AS alias, '분홍신' AS normalized UNION ALL SELECT @song_id, 'The Red Shoes', 'theredshoes') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 7, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1511885178, 'eight (feat. SUGA)', '에잇', '에잇', 'IU', '아이유', 409076743, 'eight (feat. SUGA) - Single', 'K-Pop', 'ETC', 2020, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/b7/70/da/b770dac6-f957-d045-af12-ebff80578aa4/mzaf_13656583148299369335.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/6b/65/4d/6b654d71-ed85-c6c4-8fe2-ef3d8e9f2ee0/cover_-.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/eight-feat-suga/1511885175?i=1511885178&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '에잇' AS alias, '에잇' AS normalized UNION ALL SELECT @song_id, 'eight', 'eight' UNION ALL SELECT @song_id, '8', '8') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 8, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1726888402, 'Love wins all', 'Love wins all', 'lovewinsall', 'IU', '아이유', 409076743, 'Love wins all - Single', 'K-Pop', 'ETC', 2024, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/94/79/f5/9479f56a-ac54-6449-3603-0645090bb3c1/mzaf_7391528050042328078.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/e3/56/1e/e3561eb5-de12-790d-569b-53fa22e6b491/cover_KM0019422_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/love-wins-all/1726888401?i=1726888402&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, 'Love wins all' AS alias, 'lovewinsall' AS normalized UNION ALL SELECT @song_id, '러브윈즈올', '러브윈즈올') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 9, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1219218446, 'Through the Night', '밤편지', '밤편지', 'IU', '아이유', 409076743, 'Through the Night - Single', 'K-Pop', 'ETC', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/5a/43/d5/5a43d5c0-8b9a-2a91-dd9c-405bfd51b82f/mzaf_2888874735741039485.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music114/v4/dc/12/fe/dc12fe03-172b-a843-0d96-12819fa05b6c/cover-.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/through-the-night/1219218445?i=1219218446&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '밤편지' AS alias, '밤편지' AS normalized UNION ALL SELECT @song_id, 'Through the Night', 'throughthenight') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 10, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (409076748, 'Good Day', '좋은 날', '좋은날', 'IU', '아이유', 409076743, 'Real', 'K-Pop', 'ETC', 2010, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/12/de/86/12de86be-3968-e309-f4da-3e624ec4ff49/mzaf_11516704482831655132.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/6d/2e/c9/6d2ec954-d8d8-b26a-1a8f-def6026815c5/mzi.orccormf.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/good-day/409076726?i=409076748&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '좋은 날' AS alias, '좋은날' AS normalized UNION ALL SELECT @song_id, 'Good Day', 'goodday') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 11, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1229073408, 'Dear Name', '이름에게', '이름에게', 'IU', '아이유', 409076743, 'Palette', 'K-Pop', 'ETC', 2017, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/bf/82/5a/bf825a28-696f-956d-8f93-df71659b4459/mzaf_12347700217389212529.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music123/v4/94/ec/24/94ec2442-5add-d1ca-5eba-37f1298abfbc/cover_KM0005225_1.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/dear-name/1229073300?i=1229073408&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '이름에게' AS alias, '이름에게' AS normalized UNION ALL SELECT @song_id, 'Dear Name', 'dearname') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 12, 0);
INSERT INTO song (itunes_track_id, title, display_title, title_norm, artist, display_artist, artist_id, album, genre, category, release_year, preview_url, artwork_url, store_url, country) VALUES (1560113134, 'Lilac', '라일락', '라일락', 'IU', '아이유', 409076743, 'IU 5th Album ''LILAC''', 'K-Pop', 'ETC', 2021, 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/be/62/d2/be62d240-fe27-0514-9e20-b29645cc3dcb/mzaf_8930037822844249227.plus.aac.p.m4a', 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/35/9f/83/359f83b3-1423-3153-1641-98e948b7fc65/cover_-_EDAM_5_LILAC.jpg/100x100bb.jpg', 'https://music.apple.com/us/album/lilac/1560113132?i=1560113134&uo=4', 'US')
  ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
SET @song_id = LAST_INSERT_ID(), @is_new = ROW_COUNT() = 1;
INSERT IGNORE INTO song_stat (song_id) VALUES (@song_id);
INSERT INTO song_alias (song_id, alias, normalized) SELECT * FROM (SELECT @song_id AS song_id, '라일락' AS alias, '라일락' AS normalized UNION ALL SELECT @song_id, 'Lilac', 'lilac') AS a WHERE @is_new;
INSERT INTO quiz_set_item (set_id, song_id, order_no, start_ms) VALUES (@set_id, @song_id, 13, 0);
COMMIT;
