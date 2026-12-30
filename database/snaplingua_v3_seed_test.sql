/* SnapLingua - Seed dữ liệu mẫu để TEST (chạy sau snaplingua_v3_patch.sql).
   AN TOÀN: Không xoá dữ liệu cũ, chạy lại nhiều lần không bị trùng.
   Mặc định: tự động chọn tài khoản MỚI NHẤT trong bảng users (hoặc sửa @target_email thành email của bạn). */
USE SnapLingua;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ===== 1. Thêm từ vựng mẫu vào dictionary_words (cho học từ mới & thư viện) ===== */
DECLARE @words TABLE (
    headword   NVARCHAR(100),
    ipa        NVARCHAR(100),
    pos        VARCHAR(20),
    meaning_vi NVARCHAR(500),
    example_en NVARCHAR(500),
    example_vi NVARCHAR(500)
);
INSERT INTO @words VALUES
    (N'zebra',         N'/ˈzebrə/',        'noun', N'ngựa vằn',            N'The zebra has black and white stripes.',          N'Con ngựa vằn có các sọc đen và trắng.'),
    (N'giraffe',       N'/dʒəˈrɑːf/',      'noun', N'hươu cao cổ',         N'The giraffe eats leaves from tall trees.',        N'Hươu cao cổ ăn lá từ những cái cây cao.'),
    (N'elephant',      N'/ˈelɪfənt/',      'noun', N'con voi',             N'The elephant is the largest land animal.',        N'Con voi là loài động vật trên cạn lớn nhất.'),
    (N'penguin',       N'/ˈpeŋɡwɪn/',      'noun', N'chim cánh cụt',       N'A penguin loves swimming in cold water.',         N'Chim cánh cụt thích bơi trong nước lạnh.'),
    (N'tiger',         N'/ˈtaɪɡər/',       'noun', N'con hổ',              N'The tiger lives in the jungle.',                  N'Con hổ sống trong rừng rậm.'),
    (N'lion',          N'/ˈlaɪən/',        'noun', N'sư tử',               N'The lion is the king of the jungle.',             N'Sư tử là chúa tể rừng xanh.'),
    (N'dog',           N'/dɒɡ/',           'noun', N'con chó',             N'The dog is playing in the garden.',               N'Con chó đang chơi trong vườn.'),
    (N'cat',           N'/kæt/',           'noun', N'con mèo',             N'The cat is sleeping on the sofa.',                N'Con mèo đang ngủ trên ghế sofa.'),
    (N'accommodation', N'/əˌkɑːməˈdeɪʃən/','noun', N'chỗ ở',               N'We booked comfortable accommodation near the beach.', N'Chúng tôi đặt chỗ ở thoải mái gần bãi biển.'),
    (N'accept',        N'/əkˈsept/',       'verb', N'chấp nhận',           N'She decided to accept the job offer.',            N'Cô ấy quyết định chấp nhận lời mời làm việc.'),
    (N'extraordinary', N'/ɪkˈstrɔːrdəneri/','adj', N'đặc biệt',            N'That was an extraordinary performance.',          N'Đó là một màn trình diễn đặc biệt.'),
    (N'notebook',      N'/ˈnoʊtbʊk/',      'noun', N'quyển vở',            N'Write the new words in your notebook.',           N'Hãy viết từ mới vào quyển vở của bạn.'),
    (N'library',       N'/ˈlaɪbreri/',     'noun', N'thư viện',            N'I study English at the library every afternoon.', N'Tôi học tiếng Anh ở thư viện mỗi chiều.'),
    (N'journey',       N'/ˈdʒɜːrni/',      'noun', N'hành trình',          N'Learning a language is a wonderful journey.',     N'Học ngôn ngữ là một hành trình tuyệt vời.'),
    (N'camera',        N'/ˈkæmərə/',       'noun', N'máy ảnh',             N'Take a photo with your camera to learn words.',   N'Chụp ảnh bằng máy ảnh để học từ vựng.');

INSERT INTO dbo.dictionary_words (headword, ipa, pos, meaning_vi, example_en, example_vi, created_by)
SELECT w.headword, w.ipa, w.pos, w.meaning_vi, w.example_en, w.example_vi, 'system'
FROM @words w
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.dictionary_words d
    WHERE d.normalized_headword = LOWER(LTRIM(RTRIM(w.headword)))
);
GO

/* ===== 2. Thêm chủ đề hệ thống (theo Figma) ===== */
IF NOT EXISTS (SELECT 1 FROM dbo.topics WHERE owner_id IS NULL AND name = N'Con người & phụ kiện')
    INSERT INTO dbo.topics (name, icon, owner_id, visibility) VALUES (N'Con người & phụ kiện', N'person', NULL, 'public');

IF NOT EXISTS (SELECT 1 FROM dbo.topics WHERE owner_id IS NULL AND name = N'Động vật')
    INSERT INTO dbo.topics (name, icon, owner_id, visibility) VALUES (N'Động vật', N'pets', NULL, 'public');

IF NOT EXISTS (SELECT 1 FROM dbo.topics WHERE owner_id IS NULL AND name = N'Trái cây')
    INSERT INTO dbo.topics (name, icon, owner_id, visibility) VALUES (N'Trái cây', N'apple', NULL, 'public');

IF NOT EXISTS (SELECT 1 FROM dbo.topics WHERE owner_id IS NULL AND name = N'Nội thất & gia dụng')
    INSERT INTO dbo.topics (name, icon, owner_id, visibility) VALUES (N'Nội thất & gia dụng', N'chair', NULL, 'public');
GO

/* ===== 3. Seed dữ liệu test cho 1 tài khoản ===== */
DECLARE @target_email NVARCHAR(255) = NULL; -- Đổi thành email của bạn nếu muốn, vd N'abc@gmail.com'
DECLARE @user_id INT;

IF @target_email IS NOT NULL
    SELECT @user_id = user_id FROM dbo.users WHERE email = LOWER(LTRIM(RTRIM(@target_email)));
ELSE
    SELECT TOP 1 @user_id = user_id FROM dbo.users ORDER BY user_id DESC;

IF @user_id IS NULL
BEGIN
    PRINT N'Không tìm thấy user nào để seed!';
    RETURN;
END

PRINT N'Đang seed dữ liệu test cho user_id = ' + CAST(@user_id AS NVARCHAR(20));

-- 3.1. Số dư Vảy cá / Đá quý (chỉ cộng nếu đang bằng 0)
IF EXISTS (SELECT 1 FROM dbo.users WHERE user_id = @user_id AND scales_balance = 0 AND gems_balance = 0)
BEGIN
    UPDATE dbo.users
    SET scales_balance = 500,
        gems_balance   = 10,
        updated_at     = SYSUTCDATETIME()
    WHERE user_id = @user_id;

    INSERT INTO dbo.currency_transactions (user_id, currency, amount, source_type, note)
    VALUES
        (@user_id, 'scales', 500, 'seed_bonus', N'Vảy cá test ban đầu'),
        (@user_id, 'gems',   10,  'seed_bonus', N'Đá quý test ban đầu');
END

-- 3.2. Mục tiêu học tập
IF NOT EXISTS (SELECT 1 FROM dbo.user_goals WHERE user_id = @user_id)
    INSERT INTO dbo.user_goals (user_id, daily_new_target, daily_review_target, daily_minutes, time_zone)
    VALUES (@user_id, 15, 30, 15, 'Asia/Ho_Chi_Minh');

-- 3.3. Tiến độ & Lịch Streak trong tháng hiện tại (giờ VN)
DECLARE @now_vn DATE = CAST(DATEADD(HOUR, 7, SYSUTCDATETIME()) AS DATE);
DECLARE @m_start DATE = DATEFROMPARTS(YEAR(@now_vn), MONTH(@now_vn), 1);

DECLARE @days TABLE (d DATE, new_l INT, rev_d INT, stk INT, xp INT, frz BIT);
INSERT INTO @days VALUES
    (@now_vn,                        9,  12, 7, 90, 0),
    (DATEADD(DAY, -1, @now_vn),     15,  20, 6, 120, 0),
    (DATEADD(DAY, -2, @now_vn),     12,  15, 5, 100, 0),
    (DATEADD(DAY, -3, @now_vn),      0,   0, 4, 0,   1), -- ngày đóng băng
    (DATEADD(DAY, -4, @now_vn),     15,  10, 4, 110, 0),
    (DATEADD(DAY, -5, @now_vn),     10,   5, 3, 70,  0),
    (DATEADD(DAY, -6, @now_vn),      0,   0, 2, 0,   1), -- ngày đóng băng
    (DATEADD(DAY, -7, @now_vn),     15,  18, 2, 115, 0);

INSERT INTO dbo.daily_progress (user_id, progress_date, new_target, new_learned, review_due, review_done, streak, xp_gained, is_frozen)
SELECT @user_id, x.d, 15, x.new_l, 30, x.rev_d, x.stk, x.xp, x.frz
FROM @days x
WHERE x.d >= @m_start
  AND NOT EXISTS (
      SELECT 1 FROM dbo.daily_progress dp
      WHERE dp.user_id = @user_id AND dp.progress_date = x.d
  );

-- 3.4. Giao dịch XP mẫu (chỉ thêm nếu user chưa có XP)
IF NOT EXISTS (SELECT 1 FROM dbo.xp_transactions WHERE user_id = @user_id)
BEGIN
    INSERT INTO dbo.xp_transactions (user_id, source_type, amount, note)
    VALUES
        (@user_id, 'learn_round', 150, N'Hoàn thành bài học từ mới'),
        (@user_id, 'review',      120, N'Hoàn thành ôn tập ngày hôm qua'),
        (@user_id, 'learn_round', 90,  N'Học từ mới hôm nay'),
        (@user_id, 'streak_bonus',66,  N'Thưởng duy trì chuỗi streak');
END

-- 3.5. Sổ từ cá nhân + gắn chủ đề Động vật (vài từ camera hôm nay để test nhiệm vụ ngày)
DECLARE @animal_topic_id INT = (SELECT TOP 1 topic_id FROM dbo.topics WHERE owner_id IS NULL AND name = N'Động vật');

DECLARE @seed_pw TABLE (headword NVARCHAR(100), status VARCHAR(10), source VARCHAR(10));
INSERT INTO @seed_pw VALUES
    (N'zebra',    'learning', 'camera'),
    (N'giraffe',  'learning', 'camera'),
    (N'elephant', 'learning', 'camera'),
    (N'penguin',  'learned',  'manual'),
    (N'tiger',    'learned',  'manual'),
    (N'lion',     'learned',  'manual'),
    (N'dog',      'learning', 'manual'),
    (N'cat',      'learning', 'manual');

INSERT INTO dbo.personal_words (user_id, word_id, status, source, srs_stage, srs_due_at, repetitions)
SELECT @user_id, d.word_id, sp.status, sp.source,
       CASE WHEN sp.status = 'learned' THEN 3 ELSE 0 END,
       CASE WHEN sp.status = 'learned' THEN DATEADD(DAY, 7, SYSUTCDATETIME()) ELSE SYSUTCDATETIME() END,
       CASE WHEN sp.status = 'learned' THEN 4 ELSE 1 END
FROM @seed_pw sp
JOIN dbo.dictionary_words d ON d.normalized_headword = LOWER(sp.headword)
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.personal_words pw
    WHERE pw.user_id = @user_id AND pw.word_id = d.word_id
);

IF @animal_topic_id IS NOT NULL
BEGIN
    INSERT INTO dbo.personal_word_topics (personal_word_id, topic_id, is_primary)
    SELECT pw.personal_word_id, @animal_topic_id, 1
    FROM dbo.personal_words pw
    JOIN dbo.dictionary_words d ON d.word_id = pw.word_id
    JOIN @seed_pw sp ON d.normalized_headword = LOWER(sp.headword)
    WHERE pw.user_id = @user_id
      AND NOT EXISTS (
          SELECT 1 FROM dbo.personal_word_topics pwt
          WHERE pwt.personal_word_id = pw.personal_word_id
      );
END

-- 3.6. Vật phẩm trong túi đồ (Cửa hàng)
DECLARE @freeze_id INT = (SELECT TOP 1 item_id FROM dbo.items WHERE code = 'STREAK_FREEZE');
DECLARE @boost_id  INT = (SELECT TOP 1 item_id FROM dbo.items WHERE code = 'XP_BOOST');

IF @freeze_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.user_inventory WHERE user_id = @user_id AND item_id = @freeze_id)
    INSERT INTO dbo.user_inventory (user_id, item_id, quantity) VALUES (@user_id, @freeze_id, 2);

IF @boost_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.user_inventory WHERE user_id = @user_id AND item_id = @boost_id)
    INSERT INTO dbo.user_inventory (user_id, item_id, quantity) VALUES (@user_id, @boost_id, 1);

-- 3.7. Thông báo mẫu (chỉ thêm nếu user chưa có thông báo)
IF NOT EXISTS (SELECT 1 FROM dbo.notifications WHERE user_id = @user_id)
BEGIN
    INSERT INTO dbo.notifications (user_id, type, payload, sent_at)
    VALUES
        (@user_id, 'streak',   N'{"title":"Chúc mừng bạn đã được 7 ngày streak!","message":"Tiếp tục giữ vững phong độ nhé."}', DATEADD(HOUR, -2, SYSUTCDATETIME())),
        (@user_id, 'rank_up',  N'{"title":"Chúc mừng thăng hạng Igloo Vàng!","message":"Bạn vừa lên hạng mới trong tuần này."}', DATEADD(DAY, -1, SYSUTCDATETIME())),
        (@user_id, 'top_rank', N'{"title":"Chúc mừng bạn đã đạt Top 1!","message":"Cố gắng duy trì vị trí dẫn đầu."}', DATEADD(DAY, -2, SYSUTCDATETIME()));
END

-- 3.8. Nhóm học tập mẫu (để Trang cá nhân hiện tên nhóm)
DECLARE @group_id INT = (SELECT TOP 1 group_id FROM dbo.groups WHERE name = N'Câu lạc bộ từ vựng');
IF @group_id IS NULL
BEGIN
    INSERT INTO dbo.groups (name, description, created_by)
    VALUES (N'Câu lạc bộ từ vựng', N'Ghi nhớ nhanh, chia sẻ đều mỗi ngày', @user_id);
    SET @group_id = SCOPE_IDENTITY();
END

IF NOT EXISTS (SELECT 1 FROM dbo.group_members WHERE group_id = @group_id AND user_id = @user_id)
    INSERT INTO dbo.group_members (group_id, user_id, role, status) VALUES (@group_id, @user_id, 'member', 'active');

-- 3.9. Bảng xếp hạng / Rank hiện tại (để Trang cá nhân hiện Rank)
DECLARE @tier_id INT = (SELECT TOP 1 tier_id FROM dbo.league_tiers WHERE name = N'Igloo Vàng');
IF @tier_id IS NULL
BEGIN
    DECLARE @next_order INT = ISNULL((SELECT MAX(order_index) FROM dbo.league_tiers), 0) + 1;
    INSERT INTO dbo.league_tiers (name, order_index) VALUES (N'Igloo Vàng', @next_order);
    SET @tier_id = SCOPE_IDENTITY();
END

DECLARE @cycle_id INT = (
    SELECT TOP 1 cycle_id FROM dbo.league_cycles
    WHERE tier_id = @tier_id AND status = 'running'
    ORDER BY start_at DESC
);
IF @cycle_id IS NULL
BEGIN
    INSERT INTO dbo.league_cycles (tier_id, start_at, end_at, status)
    VALUES (@tier_id, DATEADD(DAY, -2, SYSUTCDATETIME()), DATEADD(DAY, 5, SYSUTCDATETIME()), 'running');
    SET @cycle_id = SCOPE_IDENTITY();
END

IF NOT EXISTS (SELECT 1 FROM dbo.league_members WHERE cycle_id = @cycle_id AND user_id = @user_id)
    INSERT INTO dbo.league_members (cycle_id, user_id) VALUES (@cycle_id, @user_id);

PRINT N'Hoàn tất seed dữ liệu test cho SnapLingua!';
GO

-- Xem nhanh số dòng sau khi seed
SELECT N'dictionary_words' AS bang, COUNT(*) AS so_dong FROM dbo.dictionary_words
UNION ALL SELECT N'topics', COUNT(*) FROM dbo.topics
UNION ALL SELECT N'personal_words', COUNT(*) FROM dbo.personal_words
UNION ALL SELECT N'daily_progress', COUNT(*) FROM dbo.daily_progress
UNION ALL SELECT N'xp_transactions', COUNT(*) FROM dbo.xp_transactions
UNION ALL SELECT N'currency_transactions', COUNT(*) FROM dbo.currency_transactions
UNION ALL SELECT N'user_inventory', COUNT(*) FROM dbo.user_inventory
UNION ALL SELECT N'notifications', COUNT(*) FROM dbo.notifications
UNION ALL SELECT N'groups', COUNT(*) FROM dbo.groups
UNION ALL SELECT N'league_members', COUNT(*) FROM dbo.league_members;
GO
