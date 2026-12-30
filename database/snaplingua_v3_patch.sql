/* SnapLingua - Bản vá bổ sung CSDL (phần lõi, CHƯA gồm Cộng đồng).
   AN TOÀN: Không xoá bảng, không xoá dữ liệu cũ, chạy lại nhiều lần không lỗi.
   Cách dùng: Mở SSMS -> New Query -> Paste toàn bộ file này -> Nhấn F5. */
USE SnapLingua;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ===== 1. Mở rộng bảng users (Survey 1-2 + Ví vảy cá / đá quý) ===== */
IF COL_LENGTH('dbo.users', 'birth_date') IS NULL
    ALTER TABLE dbo.users ADD birth_date DATE NULL;

IF COL_LENGTH('dbo.users', 'gender') IS NULL
    ALTER TABLE dbo.users ADD gender VARCHAR(10) NULL
        CONSTRAINT ck_users_gender CHECK (gender IS NULL OR gender IN ('male','female','other'));

IF COL_LENGTH('dbo.users', 'learning_purpose') IS NULL
    ALTER TABLE dbo.users ADD learning_purpose NVARCHAR(100) NULL;

IF COL_LENGTH('dbo.users', 'scales_balance') IS NULL
    ALTER TABLE dbo.users ADD scales_balance INT NOT NULL
        CONSTRAINT df_users_scales_balance DEFAULT 0
        CONSTRAINT ck_users_scales_balance CHECK (scales_balance >= 0);

IF COL_LENGTH('dbo.users', 'gems_balance') IS NULL
    ALTER TABLE dbo.users ADD gems_balance INT NOT NULL
        CONSTRAINT df_users_gems_balance DEFAULT 0
        CONSTRAINT ck_users_gems_balance CHECK (gems_balance >= 0);
GO

/* ===== 2. Mở rộng bảng user_goals (Survey 3 + Cài đặt Mục tiêu) ===== */
IF COL_LENGTH('dbo.user_goals', 'daily_review_target') IS NULL
    ALTER TABLE dbo.user_goals ADD daily_review_target INT NOT NULL
        CONSTRAINT df_user_goals_review_target DEFAULT 30
        CONSTRAINT ck_user_goals_review_target CHECK (daily_review_target > 0);

IF COL_LENGTH('dbo.user_goals', 'daily_minutes') IS NULL
    ALTER TABLE dbo.user_goals ADD daily_minutes INT NULL
        CONSTRAINT ck_user_goals_daily_minutes CHECK (daily_minutes IS NULL OR daily_minutes > 0);
GO

/* ===== 3. Mở rộng bảng daily_progress (Lịch sử ngày đóng băng Streak) ===== */
IF COL_LENGTH('dbo.daily_progress', 'is_frozen') IS NULL
    ALTER TABLE dbo.daily_progress ADD is_frozen BIT NOT NULL
        CONSTRAINT df_daily_progress_is_frozen DEFAULT 0;
GO

/* ===== 4. Mở rộng bảng personal_words (Ví dụ riêng khi thêm/sửa từ) ===== */
IF COL_LENGTH('dbo.personal_words', 'custom_example_en') IS NULL
    ALTER TABLE dbo.personal_words ADD custom_example_en NVARCHAR(500) NULL;
GO

/* ===== 5. Mở rộng bảng items (Phân loại đồ dùng / sticker, hiệu ứng XP) ===== */
IF COL_LENGTH('dbo.items', 'item_type') IS NULL
    ALTER TABLE dbo.items ADD item_type VARCHAR(20) NOT NULL
        CONSTRAINT df_items_item_type DEFAULT 'consumable'
        CONSTRAINT ck_items_item_type CHECK (item_type IN ('consumable','sticker'));

IF COL_LENGTH('dbo.items', 'image_url') IS NULL
    ALTER TABLE dbo.items ADD image_url NVARCHAR(500) NULL;

IF COL_LENGTH('dbo.items', 'duration_minutes') IS NULL
    ALTER TABLE dbo.items ADD duration_minutes INT NULL
        CONSTRAINT ck_items_duration_minutes CHECK (duration_minutes IS NULL OR duration_minutes > 0);

IF COL_LENGTH('dbo.items', 'xp_multiplier') IS NULL
    ALTER TABLE dbo.items ADD xp_multiplier DECIMAL(4,2) NULL
        CONSTRAINT ck_items_xp_multiplier CHECK (xp_multiplier IS NULL OR xp_multiplier > 0);
GO

/* ===== 6. Bảng lịch sử giao dịch Vảy cá / Đá quý ===== */
IF OBJECT_ID('dbo.currency_transactions', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.currency_transactions (
        tx_id       BIGINT IDENTITY PRIMARY KEY,
        user_id     INT NOT NULL REFERENCES dbo.users(user_id),
        currency    VARCHAR(10) NOT NULL CHECK (currency IN ('scales','gems')),
        amount      INT NOT NULL CHECK (amount <> 0), -- dương = cộng, âm = trừ
        source_type VARCHAR(30) NOT NULL,             -- vd: 'lesson_reward','quest_claim','shop_purchase'
        source_id   INT NULL,
        note        NVARCHAR(200) NULL,
        created_at  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
    CREATE INDEX ix_currency_tx_user_date ON dbo.currency_transactions(user_id, created_at DESC);
END
GO

/* ===== 7. Bảng nhiệm vụ & nhận thưởng (tránh nhận trùng, hỗ trợ Thưởng tháng) ===== */
IF OBJECT_ID('dbo.quest_definitions', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.quest_definitions (
        quest_id        INT IDENTITY PRIMARY KEY,
        code            VARCHAR(50) NOT NULL UNIQUE,
        title           NVARCHAR(200) NOT NULL,
        quest_scope     VARCHAR(10) NOT NULL CHECK (quest_scope IN ('daily','monthly')),
        metric_type     VARCHAR(30) NOT NULL, -- vd: 'camera_words','review_words','community_post','study_days'
        target_count    INT NOT NULL CHECK (target_count > 0),
        reward_scales   INT NOT NULL DEFAULT 0 CHECK (reward_scales >= 0),
        reward_gems     INT NOT NULL DEFAULT 0 CHECK (reward_gems >= 0),
        reward_badge_id INT NULL REFERENCES dbo.badges(badge_id),
        is_active       BIT NOT NULL DEFAULT 1,
        created_at      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

IF OBJECT_ID('dbo.user_quest_claims', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.user_quest_claims (
        claim_id   BIGINT IDENTITY PRIMARY KEY,
        user_id    INT NOT NULL REFERENCES dbo.users(user_id),
        quest_id   INT NOT NULL REFERENCES dbo.quest_definitions(quest_id),
        period_key VARCHAR(10) NOT NULL, -- daily: 'yyyy-MM-dd', monthly: 'yyyy-MM'
        claimed_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT uq_user_quest_period UNIQUE (user_id, quest_id, period_key)
    );
END
GO

/* ===== 8. Bảng Quên mật khẩu (OTP / token đặt lại mật khẩu) ===== */
IF OBJECT_ID('dbo.password_reset_tokens', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.password_reset_tokens (
        token_id   BIGINT IDENTITY PRIMARY KEY,
        user_id    INT NOT NULL REFERENCES dbo.users(user_id),
        token_hash VARCHAR(255) NOT NULL,
        expires_at DATETIME2 NOT NULL,
        used_at    DATETIME2 NULL,
        created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
    CREATE INDEX ix_password_reset_user ON dbo.password_reset_tokens(user_id, expires_at DESC);
END
GO

/* ===== 9. Mở rộng auth_providers.provider hỗ trợ thêm 'facebook' ===== */
IF NOT EXISTS (
    SELECT 1 FROM sys.check_constraints
    WHERE parent_object_id = OBJECT_ID('dbo.auth_providers')
      AND name = 'ck_auth_providers_provider'
)
BEGIN
    DECLARE @ck_provider SYSNAME;
    SELECT @ck_provider = cc.name
    FROM sys.check_constraints cc
    JOIN sys.columns col
      ON col.object_id = cc.parent_object_id
     AND col.column_id = cc.parent_column_id
    WHERE cc.parent_object_id = OBJECT_ID('dbo.auth_providers')
      AND col.name = 'provider';

    IF @ck_provider IS NOT NULL
    BEGIN
        DECLARE @drop_sql NVARCHAR(400) =
            N'ALTER TABLE dbo.auth_providers DROP CONSTRAINT ' + QUOTENAME(@ck_provider);
        EXEC sp_executesql @drop_sql;
    END

    ALTER TABLE dbo.auth_providers
        ADD CONSTRAINT ck_auth_providers_provider
        CHECK (provider IN ('password','google','facebook'));
END
GO

/* ===== 10. Cập nhật & thêm dữ liệu mẫu Cửa hàng + Nhiệm vụ (an toàn, không trùng) ===== */
UPDATE dbo.items
SET item_type = 'consumable',
    description = ISNULL(description, N'Giữ chuỗi streak khi nghỉ 1 ngày')
WHERE code = 'STREAK_FREEZE';

UPDATE dbo.items
SET item_type = 'consumable',
    duration_minutes = ISNULL(duration_minutes, 15),
    xp_multiplier = ISNULL(xp_multiplier, 2.00),
    description = ISNULL(description, N'Nhân đôi XP nhận được trong 15 phút')
WHERE code = 'XP_BOOST';

IF NOT EXISTS (SELECT 1 FROM dbo.items WHERE code = 'AURORA_POTION')
    INSERT INTO dbo.items (code, name, description, cost_gems, item_type, duration_minutes, xp_multiplier)
    VALUES ('AURORA_POTION', N'Bình cực quang', N'Tăng 25% XP toàn app trong 24 giờ', 2, 'consumable', 1440, 1.25);

IF NOT EXISTS (SELECT 1 FROM dbo.items WHERE code = 'STICKER_OK')
    INSERT INTO dbo.items (code, name, description, cost_gems, item_type)
    VALUES ('STICKER_OK', N'Sticker OK', N'Dùng sticker trong chat nhóm & bình luận', 2, 'sticker');

IF NOT EXISTS (SELECT 1 FROM dbo.items WHERE code = 'STICKER_LOVE')
    INSERT INTO dbo.items (code, name, description, cost_gems, item_type)
    VALUES ('STICKER_LOVE', N'Sticker yêu', N'Dùng sticker trong chat nhóm & bình luận', 2, 'sticker');

IF NOT EXISTS (SELECT 1 FROM dbo.quest_definitions WHERE code = 'daily_camera_words')
    INSERT INTO dbo.quest_definitions (code, title, quest_scope, metric_type, target_count, reward_scales, reward_gems)
    VALUES ('daily_camera_words', N'Lưu 5 từ mới qua hình ảnh', 'daily', 'camera_words', 5, 20, 0);

IF NOT EXISTS (SELECT 1 FROM dbo.quest_definitions WHERE code = 'daily_review_words')
    INSERT INTO dbo.quest_definitions (code, title, quest_scope, metric_type, target_count, reward_scales, reward_gems)
    VALUES ('daily_review_words', N'Ôn tập 30 từ vựng', 'daily', 'review_words', 30, 30, 0);

IF NOT EXISTS (SELECT 1 FROM dbo.quest_definitions WHERE code = 'daily_community_post')
    INSERT INTO dbo.quest_definitions (code, title, quest_scope, metric_type, target_count, reward_scales, reward_gems)
    VALUES ('daily_community_post', N'Đăng hình ảnh lên cộng đồng 1 lần', 'daily', 'community_post', 1, 20, 0);

IF NOT EXISTS (SELECT 1 FROM dbo.quest_definitions WHERE code = 'monthly_study_days')
    INSERT INTO dbo.quest_definitions (code, title, quest_scope, metric_type, target_count, reward_scales, reward_gems)
    VALUES ('monthly_study_days', N'Nhiệm vụ tháng', 'monthly', 'study_days', 20, 0, 1);
GO

PRINT N'Hoàn tất bổ sung CSDL SnapLingua v3 (không mất dữ liệu cũ).';
GO
