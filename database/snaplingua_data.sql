/* Dữ liệu mẫu SnapLingua. Chạy một lần trên CSDL vừa tạo (các bảng còn trống). */
USE SnapLingua;
SET XACT_ABORT ON;
SET NOCOUNT ON;
IF EXISTS (SELECT 1 FROM users) BEGIN PRINT N'Đã có dữ liệu, không thêm nữa.'; SET NOEXEC ON; END
BEGIN TRANSACTION;

SET IDENTITY_INSERT users ON;
INSERT INTO users (user_id,email,display_name,role) VALUES
  (1,N'admin@example.com',N'Quản trị viên','admin'),
  (2,N'an@example.com',N'Nguyễn An','user'),
  (3,N'binh@example.com',N'Trần Bình','user');
SET IDENTITY_INSERT users OFF;

SET IDENTITY_INSERT auth_providers ON;
INSERT INTO auth_providers (provider_id,user_id,provider,provider_uid,email_verified) VALUES
  (1,1,'password','admin@example.com',1),
  (2,2,'password','an@example.com',1),
  (3,3,'google','demo-google-003',1);
SET IDENTITY_INSERT auth_providers OFF;

INSERT INTO user_security (user_id,password_hash) VALUES
  (1,'DEMO_HASH'),
  (2,'DEMO_HASH'),
  (3,NULL);

SET IDENTITY_INSERT device_tokens ON;
INSERT INTO device_tokens (token_id,user_id,device_type,fcm_token) VALUES
  (1,2,'android','demo-token-an'),
  (2,3,'android','demo-token-binh');
SET IDENTITY_INSERT device_tokens OFF;

INSERT INTO notification_settings (user_id,morning_time,evening_time) VALUES
  (2,'07:00','20:00'),
  (3,'08:00','21:00');

SET IDENTITY_INSERT notifications ON;
INSERT INTO notifications (notification_id,user_id,type) VALUES
  (1,2,'review_due'),
  (2,3,'streak');
SET IDENTITY_INSERT notifications OFF;

INSERT INTO user_goals (user_id,daily_new_target) VALUES
  (2,15),
  (3,10);

SET IDENTITY_INSERT daily_progress ON;
INSERT INTO daily_progress (progress_id,user_id,progress_date,new_learned,review_done,streak,xp_gained) VALUES
  (1,2,CAST(GETDATE() AS DATE),2,1,3,30),
  (2,3,CAST(GETDATE() AS DATE),1,0,1,10);
SET IDENTITY_INSERT daily_progress OFF;

SET IDENTITY_INSERT dictionary_words ON;
INSERT INTO dictionary_words (word_id,headword,ipa,pos,meaning_vi) VALUES
  (1,N'cup',N'/kʌp/','noun',N'cái cốc'),
  (2,N'laptop',N'/ˈlæptɒp/','noun',N'máy tính xách tay'),
  (3,N'book',N'/bʊk/','noun',N'quyển sách'),
  (4,N'mug',N'/mʌɡ/','noun',N'cốc có quai');
SET IDENTITY_INSERT dictionary_words OFF;

SET IDENTITY_INSERT word_merge_map ON;
INSERT INTO word_merge_map (merge_id,source_word_id,target_word_id,reason) VALUES
  (1,4,1,N'Dữ liệu mẫu gộp từ');
SET IDENTITY_INSERT word_merge_map OFF;

SET IDENTITY_INSERT photos ON;
INSERT INTO photos (photo_id,user_id,image_url,width,height,format,source) VALUES
  (1,2,N'https://example.com/cup.jpg',1080,1080,'jpg','camera'),
  (2,3,N'https://example.com/book.jpg',1080,1080,'jpg','gallery');
SET IDENTITY_INSERT photos OFF;

SET IDENTITY_INSERT detections ON;
INSERT INTO detections (detection_id,photo_id,model_version) VALUES
  (1,1,'yolo-demo'),
  (2,2,'yolo-demo');
SET IDENTITY_INSERT detections OFF;

SET IDENTITY_INSERT model_labels ON;
INSERT INTO model_labels (label_id,label,word_id) VALUES
  (1,N'cup',1),
  (2,N'laptop',2),
  (3,N'book',3);
SET IDENTITY_INSERT model_labels OFF;

SET IDENTITY_INSERT detection_words ON;
INSERT INTO detection_words (detection_word_id,detection_id,label_id,confidence,selected) VALUES
  (1,1,1,0.91,1),
  (2,2,3,0.87,1);
SET IDENTITY_INSERT detection_words OFF;

SET IDENTITY_INSERT personal_words ON;
INSERT INTO personal_words (personal_word_id,user_id,word_id,source,source_photo_id) VALUES
  (1,2,1,'camera',1),
  (2,2,2,'manual',NULL),
  (3,3,3,'camera',2);
SET IDENTITY_INSERT personal_words OFF;

SET IDENTITY_INSERT topics ON;
INSERT INTO topics (topic_id,name,owner_id,visibility) VALUES
  (1,N'Đồ dùng hằng ngày',NULL,'public'),
  (2,N'Học tập',2,'private');
SET IDENTITY_INSERT topics OFF;

INSERT INTO personal_word_topics (personal_word_id,topic_id,is_primary) VALUES
  (1,1,1),
  (2,2,1),
  (3,1,1);

SET IDENTITY_INSERT study_sessions ON;
INSERT INTO study_sessions (session_id,user_id,session_type,planned_count) VALUES
  (1,2,'new',2),
  (2,3,'review',1);
SET IDENTITY_INSERT study_sessions OFF;

SET IDENTITY_INSERT session_items ON;
INSERT INTO session_items (item_id,session_id,personal_word_id,round_no,question_type,first_try_correct) VALUES
  (1,1,1,1,'flashcard',1),
  (2,1,2,1,'flashcard',0),
  (3,2,3,1,'mcq',1);
SET IDENTITY_INSERT session_items OFF;

SET IDENTITY_INSERT badges ON;
INSERT INTO badges (badge_id,code,name,sticker_url,condition_type,threshold) VALUES
  (1,'FIRST_10',N'10 từ đầu tiên',N'https://example.com/s1.png','words_learned',10),
  (2,'STREAK_7',N'Chuỗi 7 ngày',N'https://example.com/s2.png','streak',7);
SET IDENTITY_INSERT badges OFF;

INSERT INTO user_badges (user_id,badge_id) VALUES
  (2,1),
  (3,2);

SET IDENTITY_INSERT posts ON;
INSERT INTO posts (post_id,user_id,photo_id,caption) VALUES
  (1,2,1,N'Cái cốc của mình'),
  (2,3,2,N'Sách đang đọc');
SET IDENTITY_INSERT posts OFF;

SET IDENTITY_INSERT post_words ON;
INSERT INTO post_words (post_word_id,post_id,word_id,meaning_snapshot) VALUES
  (1,1,1,N'cái cốc'),
  (2,2,3,N'quyển sách');
SET IDENTITY_INSERT post_words OFF;

INSERT INTO post_likes (post_id,user_id) VALUES
  (1,3),
  (2,2);

SET IDENTITY_INSERT post_comments ON;
INSERT INTO post_comments (comment_id,post_id,user_id,comment_type,content,badge_id) VALUES
  (1,1,3,'text',N'Hay quá!',NULL),
  (2,2,2,'sticker',NULL,1);
SET IDENTITY_INSERT post_comments OFF;

SET IDENTITY_INSERT post_reports ON;
INSERT INTO post_reports (report_id,post_id,reporter_id,reason) VALUES
  (1,2,2,'spam');
SET IDENTITY_INSERT post_reports OFF;

SET IDENTITY_INSERT groups ON;
INSERT INTO groups (group_id,name,created_by) VALUES
  (1,N'Nhóm học từ vựng',2);
SET IDENTITY_INSERT groups OFF;

INSERT INTO group_members (group_id,user_id,role) VALUES
  (1,2,'owner'),
  (1,3,'member');

SET IDENTITY_INSERT group_messages ON;
INSERT INTO group_messages (message_id,group_id,user_id,message_type,content) VALUES
  (1,1,2,'text',N'Chào cả nhóm'),
  (2,1,3,'text',N'Chào bạn');
SET IDENTITY_INSERT group_messages OFF;

SET IDENTITY_INSERT league_tiers ON;
INSERT INTO league_tiers (tier_id,name,order_index) VALUES
  (1,N'Đồng',1),
  (2,N'Bạc',2);
SET IDENTITY_INSERT league_tiers OFF;

SET IDENTITY_INSERT league_cycles ON;
INSERT INTO league_cycles (cycle_id,tier_id,start_at,end_at) VALUES
  (1,1,DATEADD(DAY,-1,SYSUTCDATETIME()),DATEADD(DAY,6,SYSUTCDATETIME()));
SET IDENTITY_INSERT league_cycles OFF;

INSERT INTO league_members (cycle_id,user_id) VALUES
  (1,2),
  (1,3);

SET IDENTITY_INSERT xp_transactions ON;
INSERT INTO xp_transactions (tx_id,user_id,source_type,amount) VALUES
  (1,2,'learn_round',30),
  (2,3,'review',10);
SET IDENTITY_INSERT xp_transactions OFF;

SET IDENTITY_INSERT items ON;
INSERT INTO items (item_id,code,name,cost_scales) VALUES
  (1,'STREAK_FREEZE',N'Giữ chuỗi ngày',100),
  (2,'XP_BOOST',N'Tăng điểm',150);
SET IDENTITY_INSERT items OFF;

INSERT INTO user_inventory (user_id,item_id,quantity) VALUES
  (2,1,2),
  (3,2,1);

SET IDENTITY_INSERT admin_actions ON;
INSERT INTO admin_actions (action_id,admin_id,target_post_id,action_name,reason) VALUES
  (1,1,2,'warn',N'Dữ liệu mẫu');
SET IDENTITY_INSERT admin_actions OFF;

COMMIT;
PRINT N'Đã thêm dữ liệu mẫu.';
GO
SET NOEXEC OFF;
GO
-- Đếm số dòng từng bảng
SELECT t.name AS bang, SUM(p.rows) AS so_dong
FROM sys.tables t JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0,1)
GROUP BY t.name ORDER BY t.name;
