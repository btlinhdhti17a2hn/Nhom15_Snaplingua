/* SnapLingua - SQL Server. Chạy cả file một lần (F5).
   CHÚ Ý: nếu đã có CSDL SnapLingua thì file này XOÁ nó cùng dữ liệu rồi tạo lại. */
USE master;
GO
IF DB_ID('SnapLingua') IS NOT NULL
BEGIN
  ALTER DATABASE SnapLingua SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
  DROP DATABASE SnapLingua;
END
GO
CREATE DATABASE SnapLingua;
GO
USE SnapLingua;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
/* ===== 1. Tài khoản ===== */
CREATE TABLE users (
  user_id      INT IDENTITY PRIMARY KEY,
  email        NVARCHAR(255) NOT NULL UNIQUE,
  display_name NVARCHAR(100) NULL,
  avatar_url   NVARCHAR(500) NULL,
  role         VARCHAR(10) NOT NULL DEFAULT 'user'   CHECK (role IN ('user','admin')),
  status       VARCHAR(10) NOT NULL DEFAULT 'active' CHECK (status IN ('active','blocked','deleted')),
  created_at   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  updated_at   DATETIME2 NULL
);

CREATE TABLE auth_providers (
  provider_id    INT IDENTITY PRIMARY KEY,
  user_id        INT NOT NULL REFERENCES users,
  provider       VARCHAR(10) NOT NULL CHECK (provider IN ('password','google')),
  provider_uid   VARCHAR(128) NOT NULL,
  email_verified BIT NOT NULL DEFAULT 0,
  linked_at      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  UNIQUE (provider, provider_uid)
);
CREATE TABLE user_security (
  user_id              INT PRIMARY KEY REFERENCES users,
  password_hash        VARCHAR(255) NULL,  -- API băm bằng bcrypt
  two_factor_enabled   BIT NOT NULL DEFAULT 0,
  two_factor_method    VARCHAR(10) NULL CHECK (two_factor_method IN ('app','email')),
  two_factor_secret    VARCHAR(255) NULL,  -- mã hoá trước khi lưu
  last_password_change DATETIME2 NULL
);

CREATE TABLE device_tokens (
  token_id       INT IDENTITY PRIMARY KEY,
  user_id        INT NOT NULL REFERENCES users,
  device_type    VARCHAR(10) NOT NULL CHECK (device_type IN ('android','ios')),
  device_id      NVARCHAR(200) NULL,
  fcm_token      VARCHAR(512) NOT NULL,
  last_active_at DATETIME2 NULL,
  created_at     DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE TABLE notification_settings (
  user_id            INT PRIMARY KEY REFERENCES users,
  push_enabled       BIT NOT NULL DEFAULT 1,
  morning_time       TIME(0) NULL,
  evening_time       TIME(0) NULL,
  contextual_allowed BIT NOT NULL DEFAULT 0
);
CREATE TABLE notifications (
  notification_id BIGINT IDENTITY PRIMARY KEY,
  user_id   INT NOT NULL REFERENCES users,
  type      VARCHAR(30) NOT NULL,
  payload   NVARCHAR(MAX) NULL CHECK (payload IS NULL OR ISJSON(payload) = 1),
  sent_at   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  read_at   DATETIME2 NULL
);
CREATE TABLE user_goals (
  user_id          INT PRIMARY KEY REFERENCES users,
  daily_new_target INT NOT NULL DEFAULT 15 CHECK (daily_new_target > 0),
  time_zone        VARCHAR(50) NOT NULL DEFAULT 'Asia/Ho_Chi_Minh'
);

CREATE TABLE daily_progress (
  progress_id   INT IDENTITY PRIMARY KEY,
  user_id       INT NOT NULL REFERENCES users,
  progress_date DATE NOT NULL,
  new_target    INT NOT NULL DEFAULT 15,
  new_learned   INT NOT NULL DEFAULT 0,
  review_due    INT NOT NULL DEFAULT 0,
  review_done   INT NOT NULL DEFAULT 0,
  streak        INT NOT NULL DEFAULT 0,
  xp_gained     INT NOT NULL DEFAULT 0,
  UNIQUE (user_id, progress_date)
);

/* ===== 2. Ảnh, từ điển, nhận diện ===== */
CREATE TABLE dictionary_words (
  word_id     INT IDENTITY PRIMARY KEY,
  headword    NVARCHAR(100) NOT NULL,
  normalized_headword AS LOWER(LTRIM(RTRIM(headword))) PERSISTED,
  ipa         NVARCHAR(100) NULL,
  pos         VARCHAR(20) NULL,
  meaning_vi  NVARCHAR(500) NOT NULL,
  example_en  NVARCHAR(500) NULL,
  example_vi  NVARCHAR(500) NULL,
  audio_url   NVARCHAR(500) NULL,
  image_url   NVARCHAR(500) NULL,
  created_by  VARCHAR(10) NOT NULL DEFAULT 'system' CHECK (created_by IN ('system','user')),
  created_at  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE INDEX ix_dictionary_normalized ON dictionary_words(normalized_headword);

CREATE TABLE word_merge_map (
  merge_id       INT IDENTITY PRIMARY KEY,
  source_word_id INT NOT NULL UNIQUE REFERENCES dictionary_words,
  target_word_id INT NOT NULL REFERENCES dictionary_words,
  reason         NVARCHAR(200) NULL,
  merged_at      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  CHECK (source_word_id <> target_word_id)
);
CREATE TABLE photos (
  photo_id    INT IDENTITY PRIMARY KEY,
  user_id     INT NULL REFERENCES users,
  image_url   NVARCHAR(500) NOT NULL,
  width       INT NOT NULL,
  height      INT NOT NULL,
  format      VARCHAR(5) NOT NULL CHECK (format IN ('jpg','jpeg','png','webp')),
  size_bytes  BIGINT NULL,
  source      VARCHAR(10) NOT NULL CHECK (source IN ('camera','gallery')),
  checksum_sha256 CHAR(64) NULL,
  taken_at    DATETIME2 NULL,
  uploaded_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE TABLE detections (
  detection_id  INT IDENTITY PRIMARY KEY,
  photo_id      INT NOT NULL REFERENCES photos,
  model_version VARCHAR(50) NOT NULL,
  created_at    DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
-- Tách nhãn -> từ để tránh phụ thuộc bắc cầu trong detection_words
CREATE TABLE model_labels (
  label_id INT IDENTITY PRIMARY KEY,
  label    NVARCHAR(100) NOT NULL UNIQUE,
  word_id  INT NULL REFERENCES dictionary_words
);
CREATE TABLE detection_words (
  detection_word_id INT IDENTITY PRIMARY KEY,
  detection_id INT NOT NULL REFERENCES detections,
  label_id     INT NOT NULL REFERENCES model_labels,
  confidence   DECIMAL(5,4) NOT NULL CHECK (confidence BETWEEN 0 AND 1),
  bbox_x FLOAT NULL, bbox_y FLOAT NULL, bbox_w FLOAT NULL, bbox_h FLOAT NULL,
  selected     BIT NOT NULL DEFAULT 0,
  created_at   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

/* ===== 3. Sổ từ và học tập ===== */
CREATE TABLE srs_stages (
  stage         TINYINT PRIMARY KEY,
  interval_days INT NOT NULL
);
INSERT INTO srs_stages VALUES (0,1),(1,3),(2,7),(3,14),(4,30),(5,60),(6,120);

CREATE TABLE personal_words (
  personal_word_id  INT IDENTITY PRIMARY KEY,
  user_id           INT NOT NULL REFERENCES users,
  word_id           INT NULL REFERENCES dictionary_words,
  custom_headword   NVARCHAR(100) NULL,
  custom_ipa        NVARCHAR(100) NULL,
  custom_meaning_vi NVARCHAR(500) NULL,
  status            VARCHAR(10) NOT NULL DEFAULT 'learning' CHECK (status IN ('learning','learned','archived')),
  source            VARCHAR(10) NOT NULL CHECK (source IN ('camera','manual','community','import')),
  source_photo_id   INT NULL REFERENCES photos,
  srs_stage         TINYINT NOT NULL DEFAULT 0 REFERENCES srs_stages,
  srs_ease          DECIMAL(4,2) NOT NULL DEFAULT 2.50,
  srs_due_at        DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  repetitions       INT NOT NULL DEFAULT 0,
  wrong_streak      INT NOT NULL DEFAULT 0,
  forget_count      INT NOT NULL DEFAULT 0,
  last_reviewed_at  DATETIME2 NULL,
  created_at        DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  CHECK (word_id IS NOT NULL OR custom_headword IS NOT NULL)
);
CREATE UNIQUE INDEX ux_personal_word ON personal_words(user_id, word_id) WHERE word_id IS NOT NULL;

CREATE TABLE topics (
  topic_id   INT IDENTITY PRIMARY KEY,
  name       NVARCHAR(100) NOT NULL,
  icon       NVARCHAR(200) NULL,
  owner_id   INT NULL REFERENCES users,   -- NULL = chủ đề hệ thống
  visibility VARCHAR(10) NOT NULL DEFAULT 'private' CHECK (visibility IN ('public','private')),
  created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE TABLE personal_word_topics (
  personal_word_id INT NOT NULL REFERENCES personal_words,
  topic_id         INT NOT NULL REFERENCES topics,
  is_primary       BIT NOT NULL DEFAULT 0,
  created_at       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  PRIMARY KEY (personal_word_id, topic_id)
);
CREATE UNIQUE INDEX ux_primary_topic ON personal_word_topics(personal_word_id) WHERE is_primary = 1;

CREATE TABLE study_sessions (
  session_id    INT IDENTITY PRIMARY KEY,
  user_id       INT NOT NULL REFERENCES users,
  session_type  VARCHAR(10) NOT NULL CHECK (session_type IN ('new','review')),
  planned_count INT NOT NULL,
  started_at    DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  ended_at      DATETIME2 NULL
);
CREATE TABLE session_items (
  item_id           INT IDENTITY PRIMARY KEY,
  session_id        INT NOT NULL REFERENCES study_sessions,
  personal_word_id  INT NOT NULL REFERENCES personal_words,
  round_no          TINYINT NOT NULL CHECK (round_no BETWEEN 1 AND 3),
  question_type     VARCHAR(10) NOT NULL CHECK (question_type IN ('flashcard','mcq','cloze','matching','listening')),
  first_try_correct BIT NOT NULL,
  attempts_count    INT NOT NULL DEFAULT 1,
  score             INT NULL,
  payload           NVARCHAR(MAX) NULL CHECK (payload IS NULL OR ISJSON(payload) = 1),
  created_at        DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

/* ===== 4. Cộng đồng ===== */
CREATE TABLE badges (
  badge_id         INT IDENTITY PRIMARY KEY,
  code             VARCHAR(50) NOT NULL UNIQUE,
  name             NVARCHAR(100) NOT NULL,
  icon_url         NVARCHAR(500) NULL,
  sticker_url      NVARCHAR(500) NOT NULL,
  sticker_animated BIT NOT NULL DEFAULT 0,
  description      NVARCHAR(300) NULL,
  condition_type   VARCHAR(20) NOT NULL CHECK (condition_type IN ('words_learned','streak','weekly_xp')),
  threshold        INT NOT NULL,
  created_at       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE TABLE user_badges (
  user_id    INT NOT NULL REFERENCES users,
  badge_id   INT NOT NULL REFERENCES badges,
  awarded_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  PRIMARY KEY (user_id, badge_id)
);
CREATE TABLE posts (
  post_id    INT IDENTITY PRIMARY KEY,
  user_id    INT NOT NULL REFERENCES users,
  photo_id   INT NOT NULL REFERENCES photos,
  caption    NVARCHAR(1000) NULL,
  visibility VARCHAR(10) NOT NULL DEFAULT 'public' CHECK (visibility IN ('public','private')),
  status     VARCHAR(10) NOT NULL DEFAULT 'active' CHECK (status IN ('active','hidden')),
  created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE TABLE post_words (  -- *_snapshot: cố ý giữ giá trị tại lúc đăng
  post_word_id       INT IDENTITY PRIMARY KEY,
  post_id            INT NOT NULL REFERENCES posts,
  word_id            INT NULL REFERENCES dictionary_words,
  meaning_snapshot   NVARCHAR(500) NOT NULL,
  example_snapshot   NVARCHAR(500) NULL,
  audio_url_snapshot NVARCHAR(500) NULL
);
CREATE TABLE post_likes (
  post_id    INT NOT NULL REFERENCES posts,
  user_id    INT NOT NULL REFERENCES users,
  created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  PRIMARY KEY (post_id, user_id)
);
CREATE TABLE post_comments (
  comment_id   INT IDENTITY PRIMARY KEY,
  post_id      INT NOT NULL REFERENCES posts,
  user_id      INT NOT NULL REFERENCES users,
  comment_type VARCHAR(10) NOT NULL CHECK (comment_type IN ('text','sticker')),
  content      NVARCHAR(1000) NULL,
  badge_id     INT NULL REFERENCES badges,
  status       VARCHAR(10) NOT NULL DEFAULT 'active' CHECK (status IN ('active','hidden')),
  created_at   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  CHECK ((comment_type='text' AND content IS NOT NULL AND badge_id IS NULL)
      OR (comment_type='sticker' AND badge_id IS NOT NULL AND content IS NULL))
);
CREATE TABLE post_reports (
  report_id   INT IDENTITY PRIMARY KEY,
  post_id     INT NOT NULL REFERENCES posts,
  reporter_id INT NOT NULL REFERENCES users,
  reason      VARCHAR(10) NOT NULL CHECK (reason IN ('spam','harmful','privacy','nudity','other')),
  details     NVARCHAR(500) NULL,
  status      VARCHAR(10) NOT NULL DEFAULT 'open' CHECK (status IN ('open','resolved','rejected')),
  handled_by  INT NULL REFERENCES users,
  handled_at  DATETIME2 NULL,
  created_at  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE TABLE groups (
  group_id         INT IDENTITY PRIMARY KEY,
  name             NVARCHAR(100) NOT NULL,
  description      NVARCHAR(500) NULL,
  require_approval BIT NOT NULL DEFAULT 0,
  created_by       INT NOT NULL REFERENCES users,
  status           VARCHAR(10) NOT NULL DEFAULT 'active' CHECK (status IN ('active','archived')),
  created_at       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE TABLE group_members (
  group_id  INT NOT NULL REFERENCES groups,
  user_id   INT NOT NULL REFERENCES users,
  role      VARCHAR(10) NOT NULL DEFAULT 'member' CHECK (role IN ('owner','member')),
  status    VARCHAR(10) NOT NULL DEFAULT 'active' CHECK (status IN ('active','banned','pending')),
  joined_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  PRIMARY KEY (group_id, user_id)
);
CREATE TABLE group_messages (
  message_id   BIGINT IDENTITY PRIMARY KEY,
  group_id     INT NOT NULL REFERENCES groups,
  user_id      INT NOT NULL REFERENCES users,
  message_type VARCHAR(10) NOT NULL CHECK (message_type IN ('text','sticker')),
  content      NVARCHAR(1000) NULL,
  badge_id     INT NULL REFERENCES badges,
  created_at   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  CHECK ((message_type='text' AND content IS NOT NULL AND badge_id IS NULL)
      OR (message_type='sticker' AND badge_id IS NOT NULL AND content IS NULL))
);

/* ===== 5. Gamification và quản trị ===== */
CREATE TABLE league_tiers (
  tier_id     INT IDENTITY PRIMARY KEY,
  name        NVARCHAR(50) NOT NULL UNIQUE,
  order_index INT NOT NULL UNIQUE,
  xp_cap_rule NVARCHAR(200) NULL
);
CREATE TABLE league_cycles (
  cycle_id INT IDENTITY PRIMARY KEY,
  tier_id  INT NOT NULL REFERENCES league_tiers,
  start_at DATETIME2 NOT NULL,
  end_at   DATETIME2 NOT NULL,
  status   VARCHAR(10) NOT NULL DEFAULT 'running' CHECK (status IN ('running','closed')),
  CHECK (end_at > start_at)
);
CREATE TABLE league_members (
  cycle_id INT NOT NULL REFERENCES league_cycles,
  user_id  INT NOT NULL REFERENCES users,
  result   VARCHAR(10) NULL CHECK (result IN ('promoted','stayed','demoted')),
  PRIMARY KEY (cycle_id, user_id)
);
CREATE TABLE xp_transactions (
  tx_id       BIGINT IDENTITY PRIMARY KEY,
  user_id     INT NOT NULL REFERENCES users,
  source_type VARCHAR(20) NOT NULL,
  source_id   INT NULL,
  amount      INT NOT NULL,
  note        NVARCHAR(200) NULL,
  created_at  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE TABLE items (
  item_id     INT IDENTITY PRIMARY KEY,
  code        VARCHAR(50) NOT NULL UNIQUE,
  name        NVARCHAR(100) NOT NULL,
  description NVARCHAR(300) NULL,
  cost_scales INT NULL,
  cost_gems   INT NULL,
  created_at  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE TABLE user_inventory (
  user_id      INT NOT NULL REFERENCES users,
  item_id      INT NOT NULL REFERENCES items,
  quantity     INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
  expires_at   DATETIME2 NULL,
  last_used_at DATETIME2 NULL,
  PRIMARY KEY (user_id, item_id)
);
CREATE TABLE admin_actions (
  action_id         INT IDENTITY PRIMARY KEY,
  admin_id          INT NOT NULL REFERENCES users,
  target_user_id    INT NULL REFERENCES users,
  target_post_id    INT NULL REFERENCES posts,
  target_comment_id INT NULL REFERENCES post_comments,
  action_name       VARCHAR(10) NOT NULL CHECK (action_name IN ('hide','ban','unban','warn')),
  reason            NVARCHAR(300) NULL,
  created_at        DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  CHECK ((CASE WHEN target_user_id IS NULL THEN 0 ELSE 1 END)
       + (CASE WHEN target_post_id IS NULL THEN 0 ELSE 1 END)
       + (CASE WHEN target_comment_id IS NULL THEN 0 ELSE 1 END) = 1)
);
GO
/* ===== 6. View: số liệu tính ra, không lưu trùng ===== */
CREATE VIEW v_session_summary AS
SELECT s.session_id, s.user_id,
  COUNT(DISTINCT i.personal_word_id) AS words_count,
  AVG(CASE WHEN i.first_try_correct = 1 THEN 100.0 WHEN i.first_try_correct = 0 THEN 0 END) AS first_try_accuracy
FROM study_sessions s LEFT JOIN session_items i ON i.session_id = s.session_id
GROUP BY s.session_id, s.user_id;
GO
CREATE VIEW v_daily_xp AS   -- ngày theo giờ Việt Nam
SELECT user_id, CAST(DATEADD(HOUR, 7, created_at) AS DATE) AS xp_date, SUM(amount) AS xp
FROM xp_transactions
GROUP BY user_id, CAST(DATEADD(HOUR, 7, created_at) AS DATE);
GO
CREATE VIEW v_league_ranking AS
SELECT m.cycle_id, m.user_id, ISNULL(SUM(x.amount),0) AS weekly_xp,
  RANK() OVER (PARTITION BY m.cycle_id ORDER BY ISNULL(SUM(x.amount),0) DESC) AS rank_no
FROM league_members m
JOIN league_cycles c ON c.cycle_id = m.cycle_id
LEFT JOIN xp_transactions x ON x.user_id = m.user_id
  AND x.created_at >= c.start_at AND x.created_at < c.end_at
GROUP BY m.cycle_id, m.user_id;
GO
