using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore;

namespace SnapApi.Models;

public partial class SnapContext : DbContext
{
    public SnapContext()
    {
    }

    public SnapContext(DbContextOptions<SnapContext> options)
        : base(options)
    {
    }

    public virtual DbSet<AdminAction> AdminActions { get; set; }

    public virtual DbSet<AuthProvider> AuthProviders { get; set; }

    public virtual DbSet<Badge> Badges { get; set; }

    public virtual DbSet<CurrencyTransaction> CurrencyTransactions { get; set; }

    public virtual DbSet<DailyProgress> DailyProgresses { get; set; }

    public virtual DbSet<Detection> Detections { get; set; }

    public virtual DbSet<DetectionWord> DetectionWords { get; set; }

    public virtual DbSet<DeviceToken> DeviceTokens { get; set; }

    public virtual DbSet<DictionaryWord> DictionaryWords { get; set; }

    public virtual DbSet<Group> Groups { get; set; }

    public virtual DbSet<GroupMember> GroupMembers { get; set; }

    public virtual DbSet<GroupMessage> GroupMessages { get; set; }

    public virtual DbSet<Item> Items { get; set; }

    public virtual DbSet<LeagueCycle> LeagueCycles { get; set; }

    public virtual DbSet<LeagueMember> LeagueMembers { get; set; }

    public virtual DbSet<LeagueTier> LeagueTiers { get; set; }

    public virtual DbSet<ModelLabel> ModelLabels { get; set; }

    public virtual DbSet<Notification> Notifications { get; set; }

    public virtual DbSet<NotificationSetting> NotificationSettings { get; set; }

    public virtual DbSet<PasswordResetToken> PasswordResetTokens { get; set; }

    public virtual DbSet<PersonalWord> PersonalWords { get; set; }

    public virtual DbSet<PersonalWordTopic> PersonalWordTopics { get; set; }

    public virtual DbSet<Photo> Photos { get; set; }

    public virtual DbSet<Post> Posts { get; set; }

    public virtual DbSet<PostComment> PostComments { get; set; }

    public virtual DbSet<PostLike> PostLikes { get; set; }

    public virtual DbSet<PostReport> PostReports { get; set; }

    public virtual DbSet<PostWord> PostWords { get; set; }

    public virtual DbSet<QuestDefinition> QuestDefinitions { get; set; }

    public virtual DbSet<SessionItem> SessionItems { get; set; }

    public virtual DbSet<SrsStage> SrsStages { get; set; }

    public virtual DbSet<StudySession> StudySessions { get; set; }

    public virtual DbSet<Topic> Topics { get; set; }

    public virtual DbSet<User> Users { get; set; }

    public virtual DbSet<UserBadge> UserBadges { get; set; }

    public virtual DbSet<UserGoal> UserGoals { get; set; }

    public virtual DbSet<UserInventory> UserInventories { get; set; }

    public virtual DbSet<UserQuestClaim> UserQuestClaims { get; set; }

    public virtual DbSet<UserSecurity> UserSecurities { get; set; }

    public virtual DbSet<VDailyXp> VDailyXps { get; set; }

    public virtual DbSet<VLeagueRanking> VLeagueRankings { get; set; }

    public virtual DbSet<VSessionSummary> VSessionSummaries { get; set; }

    public virtual DbSet<WordMergeMap> WordMergeMaps { get; set; }

    public virtual DbSet<XpTransaction> XpTransactions { get; set; }

    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
        => optionsBuilder.UseSqlServer("Name=ConnectionStrings:Snap");

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<AdminAction>(entity =>
        {
            entity.HasKey(e => e.ActionId).HasName("PK__admin_ac__74EFC217E3BBFFFE");

            entity.ToTable("admin_actions");

            entity.Property(e => e.ActionId).HasColumnName("action_id");
            entity.Property(e => e.ActionName)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("action_name");
            entity.Property(e => e.AdminId).HasColumnName("admin_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.Reason)
                .HasMaxLength(300)
                .HasColumnName("reason");
            entity.Property(e => e.TargetCommentId).HasColumnName("target_comment_id");
            entity.Property(e => e.TargetPostId).HasColumnName("target_post_id");
            entity.Property(e => e.TargetUserId).HasColumnName("target_user_id");

            entity.HasOne(d => d.Admin).WithMany(p => p.AdminActionAdmins)
                .HasForeignKey(d => d.AdminId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__admin_act__admin__2610A626");

            entity.HasOne(d => d.TargetComment).WithMany(p => p.AdminActions)
                .HasForeignKey(d => d.TargetCommentId)
                .HasConstraintName("FK__admin_act__targe__28ED12D1");

            entity.HasOne(d => d.TargetPost).WithMany(p => p.AdminActions)
                .HasForeignKey(d => d.TargetPostId)
                .HasConstraintName("FK__admin_act__targe__27F8EE98");

            entity.HasOne(d => d.TargetUser).WithMany(p => p.AdminActionTargetUsers)
                .HasForeignKey(d => d.TargetUserId)
                .HasConstraintName("FK__admin_act__targe__2704CA5F");
        });

        modelBuilder.Entity<AuthProvider>(entity =>
        {
            entity.HasKey(e => e.ProviderId).HasName("PK__auth_pro__00E21310B1EF3A55");

            entity.ToTable("auth_providers");

            entity.HasIndex(e => new { e.Provider, e.ProviderUid }, "UQ__auth_pro__67C29E523D31112D").IsUnique();

            entity.Property(e => e.ProviderId).HasColumnName("provider_id");
            entity.Property(e => e.EmailVerified).HasColumnName("email_verified");
            entity.Property(e => e.LinkedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("linked_at");
            entity.Property(e => e.Provider)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("provider");
            entity.Property(e => e.ProviderUid)
                .HasMaxLength(128)
                .IsUnicode(false)
                .HasColumnName("provider_uid");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.User).WithMany(p => p.AuthProviders)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__auth_prov__user___534D60F1");
        });

        modelBuilder.Entity<Badge>(entity =>
        {
            entity.HasKey(e => e.BadgeId).HasName("PK__badges__E798965621BB5704");

            entity.ToTable("badges");

            entity.HasIndex(e => e.Code, "UQ__badges__357D4CF9DABD2D87").IsUnique();

            entity.Property(e => e.BadgeId).HasColumnName("badge_id");
            entity.Property(e => e.Code)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("code");
            entity.Property(e => e.ConditionType)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasColumnName("condition_type");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.Description)
                .HasMaxLength(300)
                .HasColumnName("description");
            entity.Property(e => e.IconUrl)
                .HasMaxLength(500)
                .HasColumnName("icon_url");
            entity.Property(e => e.Name)
                .HasMaxLength(100)
                .HasColumnName("name");
            entity.Property(e => e.StickerAnimated).HasColumnName("sticker_animated");
            entity.Property(e => e.StickerUrl)
                .HasMaxLength(500)
                .HasColumnName("sticker_url");
            entity.Property(e => e.Threshold).HasColumnName("threshold");
        });

        modelBuilder.Entity<CurrencyTransaction>(entity =>
        {
            entity.HasKey(e => e.TxId).HasName("PK__currency__65E44DD1A217287A");

            entity.ToTable("currency_transactions");

            entity.HasIndex(e => new { e.UserId, e.CreatedAt }, "ix_currency_tx_user_date").IsDescending(false, true);

            entity.Property(e => e.TxId).HasColumnName("tx_id");
            entity.Property(e => e.Amount).HasColumnName("amount");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.Currency)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("currency");
            entity.Property(e => e.Note)
                .HasMaxLength(200)
                .HasColumnName("note");
            entity.Property(e => e.SourceId).HasColumnName("source_id");
            entity.Property(e => e.SourceType)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("source_type");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.User).WithMany(p => p.CurrencyTransactions)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__currency___user___3DE82FB7");
        });

        modelBuilder.Entity<DailyProgress>(entity =>
        {
            entity.HasKey(e => e.ProgressId).HasName("PK__daily_pr__49B3D8C1B586F7B9");

            entity.ToTable("daily_progress");

            entity.HasIndex(e => new { e.UserId, e.ProgressDate }, "UQ__daily_pr__2F0426D6A5DFE944").IsUnique();

            entity.Property(e => e.ProgressId).HasColumnName("progress_id");
            entity.Property(e => e.IsFrozen).HasColumnName("is_frozen");
            entity.Property(e => e.NewLearned).HasColumnName("new_learned");
            entity.Property(e => e.NewTarget)
                .HasDefaultValue(15)
                .HasColumnName("new_target");
            entity.Property(e => e.ProgressDate).HasColumnName("progress_date");
            entity.Property(e => e.ReviewDone).HasColumnName("review_done");
            entity.Property(e => e.ReviewDue).HasColumnName("review_due");
            entity.Property(e => e.Streak).HasColumnName("streak");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.XpGained).HasColumnName("xp_gained");

            entity.HasOne(d => d.User).WithMany(p => p.DailyProgresses)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__daily_pro__user___72C60C4A");
        });

        modelBuilder.Entity<Detection>(entity =>
        {
            entity.HasKey(e => e.DetectionId).HasName("PK__detectio__0A81F52C3A7B4063");

            entity.ToTable("detections");

            entity.Property(e => e.DetectionId).HasColumnName("detection_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.ModelVersion)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("model_version");
            entity.Property(e => e.PhotoId).HasColumnName("photo_id");

            entity.HasOne(d => d.Photo).WithMany(p => p.Detections)
                .HasForeignKey(d => d.PhotoId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__detection__photo__0C85DE4D");
        });

        modelBuilder.Entity<DetectionWord>(entity =>
        {
            entity.HasKey(e => e.DetectionWordId).HasName("PK__detectio__1FCAD58DC7498B44");

            entity.ToTable("detection_words");

            entity.Property(e => e.DetectionWordId).HasColumnName("detection_word_id");
            entity.Property(e => e.BboxH).HasColumnName("bbox_h");
            entity.Property(e => e.BboxW).HasColumnName("bbox_w");
            entity.Property(e => e.BboxX).HasColumnName("bbox_x");
            entity.Property(e => e.BboxY).HasColumnName("bbox_y");
            entity.Property(e => e.Confidence)
                .HasColumnType("decimal(5, 4)")
                .HasColumnName("confidence");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.DetectionId).HasColumnName("detection_id");
            entity.Property(e => e.LabelId).HasColumnName("label_id");
            entity.Property(e => e.Selected).HasColumnName("selected");

            entity.HasOne(d => d.Detection).WithMany(p => p.DetectionWords)
                .HasForeignKey(d => d.DetectionId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__detection__detec__14270015");

            entity.HasOne(d => d.Label).WithMany(p => p.DetectionWords)
                .HasForeignKey(d => d.LabelId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__detection__label__151B244E");
        });

        modelBuilder.Entity<DeviceToken>(entity =>
        {
            entity.HasKey(e => e.TokenId).HasName("PK__device_t__CB3C9E17CCA95109");

            entity.ToTable("device_tokens");

            entity.Property(e => e.TokenId).HasColumnName("token_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.DeviceId)
                .HasMaxLength(200)
                .HasColumnName("device_id");
            entity.Property(e => e.DeviceType)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("device_type");
            entity.Property(e => e.FcmToken)
                .HasMaxLength(512)
                .IsUnicode(false)
                .HasColumnName("fcm_token");
            entity.Property(e => e.LastActiveAt).HasColumnName("last_active_at");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.User).WithMany(p => p.DeviceTokens)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__device_to__user___5DCAEF64");
        });

        modelBuilder.Entity<DictionaryWord>(entity =>
        {
            entity.HasKey(e => e.WordId).HasName("PK__dictiona__7FFA1D4047A7FB2B");

            entity.ToTable("dictionary_words");

            entity.HasIndex(e => e.NormalizedHeadword, "ix_dictionary_normalized");

            entity.Property(e => e.WordId).HasColumnName("word_id");
            entity.Property(e => e.AudioUrl)
                .HasMaxLength(500)
                .HasColumnName("audio_url");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.CreatedBy)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("system")
                .HasColumnName("created_by");
            entity.Property(e => e.ExampleEn)
                .HasMaxLength(500)
                .HasColumnName("example_en");
            entity.Property(e => e.ExampleVi)
                .HasMaxLength(500)
                .HasColumnName("example_vi");
            entity.Property(e => e.Headword)
                .HasMaxLength(100)
                .HasColumnName("headword");
            entity.Property(e => e.ImageUrl)
                .HasMaxLength(500)
                .HasColumnName("image_url");
            entity.Property(e => e.Ipa)
                .HasMaxLength(100)
                .HasColumnName("ipa");
            entity.Property(e => e.MeaningVi)
                .HasMaxLength(500)
                .HasColumnName("meaning_vi");
            entity.Property(e => e.NormalizedHeadword)
                .HasMaxLength(100)
                .HasComputedColumnSql("(lower(ltrim(rtrim([headword]))))", true)
                .HasColumnName("normalized_headword");
            entity.Property(e => e.Pos)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasColumnName("pos");
        });

        modelBuilder.Entity<Group>(entity =>
        {
            entity.HasKey(e => e.GroupId).HasName("PK__groups__D57795A06D1F5797");

            entity.ToTable("groups");

            entity.Property(e => e.GroupId).HasColumnName("group_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.Description)
                .HasMaxLength(500)
                .HasColumnName("description");
            entity.Property(e => e.Name)
                .HasMaxLength(100)
                .HasColumnName("name");
            entity.Property(e => e.RequireApproval).HasColumnName("require_approval");
            entity.Property(e => e.Status)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("active")
                .HasColumnName("status");

            entity.HasOne(d => d.CreatedByNavigation).WithMany(p => p.Groups)
                .HasForeignKey(d => d.CreatedBy)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__groups__created___74794A92");
        });

        modelBuilder.Entity<GroupMember>(entity =>
        {
            entity.HasKey(e => new { e.GroupId, e.UserId }).HasName("PK__group_me__3EEC76D0A104B68E");

            entity.ToTable("group_members");

            entity.Property(e => e.GroupId).HasColumnName("group_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.JoinedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("joined_at");
            entity.Property(e => e.Role)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("member")
                .HasColumnName("role");
            entity.Property(e => e.Status)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("active")
                .HasColumnName("status");

            entity.HasOne(d => d.Group).WithMany(p => p.GroupMembers)
                .HasForeignKey(d => d.GroupId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__group_mem__group__7A3223E8");

            entity.HasOne(d => d.User).WithMany(p => p.GroupMembers)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__group_mem__user___7B264821");
        });

        modelBuilder.Entity<GroupMessage>(entity =>
        {
            entity.HasKey(e => e.MessageId).HasName("PK__group_me__0BBF6EE612879EE2");

            entity.ToTable("group_messages");

            entity.Property(e => e.MessageId).HasColumnName("message_id");
            entity.Property(e => e.BadgeId).HasColumnName("badge_id");
            entity.Property(e => e.Content)
                .HasMaxLength(1000)
                .HasColumnName("content");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.GroupId).HasColumnName("group_id");
            entity.Property(e => e.MessageType)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("message_type");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.Badge).WithMany(p => p.GroupMessages)
                .HasForeignKey(d => d.BadgeId)
                .HasConstraintName("FK__group_mes__badge__05A3D694");

            entity.HasOne(d => d.Group).WithMany(p => p.GroupMessages)
                .HasForeignKey(d => d.GroupId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__group_mes__group__02C769E9");

            entity.HasOne(d => d.User).WithMany(p => p.GroupMessages)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__group_mes__user___03BB8E22");
        });

        modelBuilder.Entity<Item>(entity =>
        {
            entity.HasKey(e => e.ItemId).HasName("PK__items__52020FDD53FD6D9D");

            entity.ToTable("items");

            entity.HasIndex(e => e.Code, "UQ__items__357D4CF945D6DDBA").IsUnique();

            entity.Property(e => e.ItemId).HasColumnName("item_id");
            entity.Property(e => e.Code)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("code");
            entity.Property(e => e.CostGems).HasColumnName("cost_gems");
            entity.Property(e => e.CostScales).HasColumnName("cost_scales");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.Description)
                .HasMaxLength(300)
                .HasColumnName("description");
            entity.Property(e => e.DurationMinutes).HasColumnName("duration_minutes");
            entity.Property(e => e.ImageUrl)
                .HasMaxLength(500)
                .HasColumnName("image_url");
            entity.Property(e => e.ItemType)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("consumable", "df_items_item_type")
                .HasColumnName("item_type");
            entity.Property(e => e.Name)
                .HasMaxLength(100)
                .HasColumnName("name");
            entity.Property(e => e.XpMultiplier)
                .HasColumnType("decimal(4, 2)")
                .HasColumnName("xp_multiplier");
        });

        modelBuilder.Entity<LeagueCycle>(entity =>
        {
            entity.HasKey(e => e.CycleId).HasName("PK__league_c__5D955881B2C59852");

            entity.ToTable("league_cycles");

            entity.Property(e => e.CycleId).HasColumnName("cycle_id");
            entity.Property(e => e.EndAt).HasColumnName("end_at");
            entity.Property(e => e.StartAt).HasColumnName("start_at");
            entity.Property(e => e.Status)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("running")
                .HasColumnName("status");
            entity.Property(e => e.TierId).HasColumnName("tier_id");

            entity.HasOne(d => d.Tier).WithMany(p => p.LeagueCycles)
                .HasForeignKey(d => d.TierId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__league_cy__tier___0E391C95");
        });

        modelBuilder.Entity<LeagueMember>(entity =>
        {
            entity.HasKey(e => new { e.CycleId, e.UserId }).HasName("PK__league_m__B60EBBF183B69E53");

            entity.ToTable("league_members");

            entity.Property(e => e.CycleId).HasColumnName("cycle_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.Result)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("result");

            entity.HasOne(d => d.Cycle).WithMany(p => p.LeagueMembers)
                .HasForeignKey(d => d.CycleId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__league_me__cycle__13F1F5EB");

            entity.HasOne(d => d.User).WithMany(p => p.LeagueMembers)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__league_me__user___14E61A24");
        });

        modelBuilder.Entity<LeagueTier>(entity =>
        {
            entity.HasKey(e => e.TierId).HasName("PK__league_t__9D52AF9C37AA5E68");

            entity.ToTable("league_tiers");

            entity.HasIndex(e => e.Name, "UQ__league_t__72E12F1B440295C8").IsUnique();

            entity.HasIndex(e => e.OrderIndex, "UQ__league_t__BB0767F637517AD7").IsUnique();

            entity.Property(e => e.TierId).HasColumnName("tier_id");
            entity.Property(e => e.Name)
                .HasMaxLength(50)
                .HasColumnName("name");
            entity.Property(e => e.OrderIndex).HasColumnName("order_index");
            entity.Property(e => e.XpCapRule)
                .HasMaxLength(200)
                .HasColumnName("xp_cap_rule");
        });

        modelBuilder.Entity<ModelLabel>(entity =>
        {
            entity.HasKey(e => e.LabelId).HasName("PK__model_la__E44FFA58B60E7D45");

            entity.ToTable("model_labels");

            entity.HasIndex(e => e.Label, "UQ__model_la__4823FDB2AB85BB56").IsUnique();

            entity.Property(e => e.LabelId).HasColumnName("label_id");
            entity.Property(e => e.Label)
                .HasMaxLength(100)
                .HasColumnName("label");
            entity.Property(e => e.WordId).HasColumnName("word_id");

            entity.HasOne(d => d.Word).WithMany(p => p.ModelLabels)
                .HasForeignKey(d => d.WordId)
                .HasConstraintName("FK__model_lab__word___114A936A");
        });

        modelBuilder.Entity<Notification>(entity =>
        {
            entity.HasKey(e => e.NotificationId).HasName("PK__notifica__E059842FB825E422");

            entity.ToTable("notifications");

            entity.Property(e => e.NotificationId).HasColumnName("notification_id");
            entity.Property(e => e.Payload).HasColumnName("payload");
            entity.Property(e => e.ReadAt).HasColumnName("read_at");
            entity.Property(e => e.SentAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("sent_at");
            entity.Property(e => e.Type)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("type");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.User).WithMany(p => p.Notifications)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__notificat__user___6754599E");
        });

        modelBuilder.Entity<NotificationSetting>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("PK__notifica__B9BE370F2AE75663");

            entity.ToTable("notification_settings");

            entity.Property(e => e.UserId)
                .ValueGeneratedNever()
                .HasColumnName("user_id");
            entity.Property(e => e.ContextualAllowed).HasColumnName("contextual_allowed");
            entity.Property(e => e.EveningTime)
                .HasPrecision(0)
                .HasColumnName("evening_time");
            entity.Property(e => e.MorningTime)
                .HasPrecision(0)
                .HasColumnName("morning_time");
            entity.Property(e => e.PushEnabled)
                .HasDefaultValue(true)
                .HasColumnName("push_enabled");

            entity.HasOne(d => d.User).WithOne(p => p.NotificationSetting)
                .HasForeignKey<NotificationSetting>(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__notificat__user___628FA481");
        });

        modelBuilder.Entity<PasswordResetToken>(entity =>
        {
            entity.HasKey(e => e.TokenId).HasName("PK__password__CB3C9E178F6A87BD");

            entity.ToTable("password_reset_tokens");

            entity.HasIndex(e => new { e.UserId, e.ExpiresAt }, "ix_password_reset_user").IsDescending(false, true);

            entity.Property(e => e.TokenId).HasColumnName("token_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.ExpiresAt).HasColumnName("expires_at");
            entity.Property(e => e.TokenHash)
                .HasMaxLength(255)
                .IsUnicode(false)
                .HasColumnName("token_hash");
            entity.Property(e => e.UsedAt).HasColumnName("used_at");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.User).WithMany(p => p.PasswordResetTokens)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__password___user___54CB950F");
        });

        modelBuilder.Entity<PersonalWord>(entity =>
        {
            entity.HasKey(e => e.PersonalWordId).HasName("PK__personal__84BF1D8A66A1207F");

            entity.ToTable("personal_words");

            entity.HasIndex(e => new { e.UserId, e.WordId }, "ux_personal_word")
                .IsUnique()
                .HasFilter("([word_id] IS NOT NULL)");

            entity.Property(e => e.PersonalWordId).HasColumnName("personal_word_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.CustomExampleEn)
                .HasMaxLength(500)
                .HasColumnName("custom_example_en");
            entity.Property(e => e.CustomHeadword)
                .HasMaxLength(100)
                .HasColumnName("custom_headword");
            entity.Property(e => e.CustomIpa)
                .HasMaxLength(100)
                .HasColumnName("custom_ipa");
            entity.Property(e => e.CustomMeaningVi)
                .HasMaxLength(500)
                .HasColumnName("custom_meaning_vi");
            entity.Property(e => e.ForgetCount).HasColumnName("forget_count");
            entity.Property(e => e.LastReviewedAt).HasColumnName("last_reviewed_at");
            entity.Property(e => e.Repetitions).HasColumnName("repetitions");
            entity.Property(e => e.Source)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("source");
            entity.Property(e => e.SourcePhotoId).HasColumnName("source_photo_id");
            entity.Property(e => e.SrsDueAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("srs_due_at");
            entity.Property(e => e.SrsEase)
                .HasDefaultValue(2.50m)
                .HasColumnType("decimal(4, 2)")
                .HasColumnName("srs_ease");
            entity.Property(e => e.SrsStage).HasColumnName("srs_stage");
            entity.Property(e => e.Status)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("learning")
                .HasColumnName("status");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.WordId).HasColumnName("word_id");
            entity.Property(e => e.WrongStreak).HasColumnName("wrong_streak");

            entity.HasOne(d => d.SourcePhoto).WithMany(p => p.PersonalWords)
                .HasForeignKey(d => d.SourcePhotoId)
                .HasConstraintName("FK__personal___sourc__2180FB33");

            entity.HasOne(d => d.SrsStageNavigation).WithMany(p => p.PersonalWords)
                .HasForeignKey(d => d.SrsStage)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__personal___srs_s__236943A5");

            entity.HasOne(d => d.User).WithMany(p => p.PersonalWords)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__personal___user___1CBC4616");

            entity.HasOne(d => d.Word).WithMany(p => p.PersonalWords)
                .HasForeignKey(d => d.WordId)
                .HasConstraintName("FK__personal___word___1DB06A4F");
        });

        modelBuilder.Entity<PersonalWordTopic>(entity =>
        {
            entity.HasKey(e => new { e.PersonalWordId, e.TopicId }).HasName("PK__personal__09E2B7B48BD4820F");

            entity.ToTable("personal_word_topics");

            entity.HasIndex(e => e.PersonalWordId, "ux_primary_topic")
                .IsUnique()
                .HasFilter("([is_primary]=(1))");

            entity.Property(e => e.PersonalWordId).HasColumnName("personal_word_id");
            entity.Property(e => e.TopicId).HasColumnName("topic_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.IsPrimary).HasColumnName("is_primary");

            entity.HasOne(d => d.PersonalWord).WithOne(p => p.PersonalWordTopic)
                .HasForeignKey<PersonalWordTopic>(d => d.PersonalWordId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__personal___perso__32AB8735");

            entity.HasOne(d => d.Topic).WithMany(p => p.PersonalWordTopics)
                .HasForeignKey(d => d.TopicId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__personal___topic__339FAB6E");
        });

        modelBuilder.Entity<Photo>(entity =>
        {
            entity.HasKey(e => e.PhotoId).HasName("PK__photos__CB48C83DCF35F151");

            entity.ToTable("photos");

            entity.Property(e => e.PhotoId).HasColumnName("photo_id");
            entity.Property(e => e.ChecksumSha256)
                .HasMaxLength(64)
                .IsUnicode(false)
                .IsFixedLength()
                .HasColumnName("checksum_sha256");
            entity.Property(e => e.Format)
                .HasMaxLength(5)
                .IsUnicode(false)
                .HasColumnName("format");
            entity.Property(e => e.Height).HasColumnName("height");
            entity.Property(e => e.ImageUrl)
                .HasMaxLength(500)
                .HasColumnName("image_url");
            entity.Property(e => e.SizeBytes).HasColumnName("size_bytes");
            entity.Property(e => e.Source)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("source");
            entity.Property(e => e.TakenAt).HasColumnName("taken_at");
            entity.Property(e => e.UploadedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("uploaded_at");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.Width).HasColumnName("width");

            entity.HasOne(d => d.User).WithMany(p => p.Photos)
                .HasForeignKey(d => d.UserId)
                .HasConstraintName("FK__photos__user_id__06CD04F7");
        });

        modelBuilder.Entity<Post>(entity =>
        {
            entity.HasKey(e => e.PostId).HasName("PK__posts__3ED78766A34D8098");

            entity.ToTable("posts");

            entity.Property(e => e.PostId).HasColumnName("post_id");
            entity.Property(e => e.Caption)
                .HasMaxLength(1000)
                .HasColumnName("caption");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.PhotoId).HasColumnName("photo_id");
            entity.Property(e => e.Status)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("active")
                .HasColumnName("status");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.Visibility)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("public")
                .HasColumnName("visibility");

            entity.HasOne(d => d.Photo).WithMany(p => p.Posts)
                .HasForeignKey(d => d.PhotoId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__posts__photo_id__51300E55");

            entity.HasOne(d => d.User).WithMany(p => p.Posts)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__posts__user_id__503BEA1C");
        });

        modelBuilder.Entity<PostComment>(entity =>
        {
            entity.HasKey(e => e.CommentId).HasName("PK__post_com__E7957687038BD5F3");

            entity.ToTable("post_comments");

            entity.Property(e => e.CommentId).HasColumnName("comment_id");
            entity.Property(e => e.BadgeId).HasColumnName("badge_id");
            entity.Property(e => e.CommentType)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("comment_type");
            entity.Property(e => e.Content)
                .HasMaxLength(1000)
                .HasColumnName("content");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.PostId).HasColumnName("post_id");
            entity.Property(e => e.Status)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("active")
                .HasColumnName("status");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.Badge).WithMany(p => p.PostComments)
                .HasForeignKey(d => d.BadgeId)
                .HasConstraintName("FK__post_comm__badge__6442E2C9");

            entity.HasOne(d => d.Post).WithMany(p => p.PostComments)
                .HasForeignKey(d => d.PostId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__post_comm__post___6166761E");

            entity.HasOne(d => d.User).WithMany(p => p.PostComments)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__post_comm__user___625A9A57");
        });

        modelBuilder.Entity<PostLike>(entity =>
        {
            entity.HasKey(e => new { e.PostId, e.UserId }).HasName("PK__post_lik__D54C6416D01D0A36");

            entity.ToTable("post_likes");

            entity.Property(e => e.PostId).HasColumnName("post_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");

            entity.HasOne(d => d.Post).WithMany(p => p.PostLikes)
                .HasForeignKey(d => d.PostId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__post_like__post___5CA1C101");

            entity.HasOne(d => d.User).WithMany(p => p.PostLikes)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__post_like__user___5D95E53A");
        });

        modelBuilder.Entity<PostReport>(entity =>
        {
            entity.HasKey(e => e.ReportId).HasName("PK__post_rep__779B7C58030EB790");

            entity.ToTable("post_reports");

            entity.Property(e => e.ReportId).HasColumnName("report_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.Details)
                .HasMaxLength(500)
                .HasColumnName("details");
            entity.Property(e => e.HandledAt).HasColumnName("handled_at");
            entity.Property(e => e.HandledBy).HasColumnName("handled_by");
            entity.Property(e => e.PostId).HasColumnName("post_id");
            entity.Property(e => e.Reason)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("reason");
            entity.Property(e => e.ReporterId).HasColumnName("reporter_id");
            entity.Property(e => e.Status)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("open")
                .HasColumnName("status");

            entity.HasOne(d => d.HandledByNavigation).WithMany(p => p.PostReportHandledByNavigations)
                .HasForeignKey(d => d.HandledBy)
                .HasConstraintName("FK__post_repo__handl__6FB49575");

            entity.HasOne(d => d.Post).WithMany(p => p.PostReports)
                .HasForeignKey(d => d.PostId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__post_repo__post___6AEFE058");

            entity.HasOne(d => d.Reporter).WithMany(p => p.PostReportReporters)
                .HasForeignKey(d => d.ReporterId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__post_repo__repor__6BE40491");
        });

        modelBuilder.Entity<PostWord>(entity =>
        {
            entity.HasKey(e => e.PostWordId).HasName("PK__post_wor__11B6BAAF2600FD39");

            entity.ToTable("post_words");

            entity.Property(e => e.PostWordId).HasColumnName("post_word_id");
            entity.Property(e => e.AudioUrlSnapshot)
                .HasMaxLength(500)
                .HasColumnName("audio_url_snapshot");
            entity.Property(e => e.ExampleSnapshot)
                .HasMaxLength(500)
                .HasColumnName("example_snapshot");
            entity.Property(e => e.MeaningSnapshot)
                .HasMaxLength(500)
                .HasColumnName("meaning_snapshot");
            entity.Property(e => e.PostId).HasColumnName("post_id");
            entity.Property(e => e.WordId).HasColumnName("word_id");

            entity.HasOne(d => d.Post).WithMany(p => p.PostWords)
                .HasForeignKey(d => d.PostId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__post_word__post___58D1301D");

            entity.HasOne(d => d.Word).WithMany(p => p.PostWords)
                .HasForeignKey(d => d.WordId)
                .HasConstraintName("FK__post_word__word___59C55456");
        });

        modelBuilder.Entity<QuestDefinition>(entity =>
        {
            entity.HasKey(e => e.QuestId).HasName("PK__quest_de__9A0F00CD9BA87248");

            entity.ToTable("quest_definitions");

            entity.HasIndex(e => e.Code, "UQ__quest_de__357D4CF9D495A299").IsUnique();

            entity.Property(e => e.QuestId).HasColumnName("quest_id");
            entity.Property(e => e.Code)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("code");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.IsActive)
                .HasDefaultValue(true)
                .HasColumnName("is_active");
            entity.Property(e => e.MetricType)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("metric_type");
            entity.Property(e => e.QuestScope)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("quest_scope");
            entity.Property(e => e.RewardBadgeId).HasColumnName("reward_badge_id");
            entity.Property(e => e.RewardGems).HasColumnName("reward_gems");
            entity.Property(e => e.RewardScales).HasColumnName("reward_scales");
            entity.Property(e => e.TargetCount).HasColumnName("target_count");
            entity.Property(e => e.Title)
                .HasMaxLength(200)
                .HasColumnName("title");

            entity.HasOne(d => d.RewardBadge).WithMany(p => p.QuestDefinitions)
                .HasForeignKey(d => d.RewardBadgeId)
                .HasConstraintName("FK__quest_def__rewar__4A4E069C");
        });

        modelBuilder.Entity<SessionItem>(entity =>
        {
            entity.HasKey(e => e.ItemId).HasName("PK__session___52020FDD1539B09C");

            entity.ToTable("session_items");

            entity.Property(e => e.ItemId).HasColumnName("item_id");
            entity.Property(e => e.AttemptsCount)
                .HasDefaultValue(1)
                .HasColumnName("attempts_count");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.FirstTryCorrect).HasColumnName("first_try_correct");
            entity.Property(e => e.Payload).HasColumnName("payload");
            entity.Property(e => e.PersonalWordId).HasColumnName("personal_word_id");
            entity.Property(e => e.QuestionType)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("question_type");
            entity.Property(e => e.RoundNo).HasColumnName("round_no");
            entity.Property(e => e.Score).HasColumnName("score");
            entity.Property(e => e.SessionId).HasColumnName("session_id");

            entity.HasOne(d => d.PersonalWord).WithMany(p => p.SessionItems)
                .HasForeignKey(d => d.PersonalWordId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__session_i__perso__3E1D39E1");

            entity.HasOne(d => d.Session).WithMany(p => p.SessionItems)
                .HasForeignKey(d => d.SessionId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__session_i__sessi__3D2915A8");
        });

        modelBuilder.Entity<SrsStage>(entity =>
        {
            entity.HasKey(e => e.Stage).HasName("PK__srs_stag__A9374EEE7CF7C7A4");

            entity.ToTable("srs_stages");

            entity.Property(e => e.Stage).HasColumnName("stage");
            entity.Property(e => e.IntervalDays).HasColumnName("interval_days");
        });

        modelBuilder.Entity<StudySession>(entity =>
        {
            entity.HasKey(e => e.SessionId).HasName("PK__study_se__69B13FDC00368B7B");

            entity.ToTable("study_sessions");

            entity.Property(e => e.SessionId).HasColumnName("session_id");
            entity.Property(e => e.EndedAt).HasColumnName("ended_at");
            entity.Property(e => e.PlannedCount).HasColumnName("planned_count");
            entity.Property(e => e.SessionType)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("session_type");
            entity.Property(e => e.StartedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("started_at");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.User).WithMany(p => p.StudySessions)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__study_ses__user___3864608B");
        });

        modelBuilder.Entity<Topic>(entity =>
        {
            entity.HasKey(e => e.TopicId).HasName("PK__topics__D5DAA3E952FE051E");

            entity.ToTable("topics");

            entity.Property(e => e.TopicId).HasColumnName("topic_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.Icon)
                .HasMaxLength(200)
                .HasColumnName("icon");
            entity.Property(e => e.Name)
                .HasMaxLength(100)
                .HasColumnName("name");
            entity.Property(e => e.OwnerId).HasColumnName("owner_id");
            entity.Property(e => e.Visibility)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("private")
                .HasColumnName("visibility");

            entity.HasOne(d => d.Owner).WithMany(p => p.Topics)
                .HasForeignKey(d => d.OwnerId)
                .HasConstraintName("FK__topics__owner_id__2CF2ADDF");
        });

        modelBuilder.Entity<User>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("PK__users__B9BE370FB83DA673");

            entity.ToTable("users");

            entity.HasIndex(e => e.Email, "UQ__users__AB6E61647D9B69F3").IsUnique();

            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.AvatarUrl)
                .HasMaxLength(500)
                .HasColumnName("avatar_url");
            entity.Property(e => e.BirthDate).HasColumnName("birth_date");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.DisplayName)
                .HasMaxLength(100)
                .HasColumnName("display_name");
            entity.Property(e => e.Email)
                .HasMaxLength(255)
                .HasColumnName("email");
            entity.Property(e => e.GemsBalance).HasColumnName("gems_balance");
            entity.Property(e => e.Gender)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("gender");
            entity.Property(e => e.LearningPurpose)
                .HasMaxLength(100)
                .HasColumnName("learning_purpose");
            entity.Property(e => e.Role)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("user")
                .HasColumnName("role");
            entity.Property(e => e.ScalesBalance).HasColumnName("scales_balance");
            entity.Property(e => e.Status)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasDefaultValue("active")
                .HasColumnName("status");
            entity.Property(e => e.UpdatedAt).HasColumnName("updated_at");
        });

        modelBuilder.Entity<UserBadge>(entity =>
        {
            entity.HasKey(e => new { e.UserId, e.BadgeId }).HasName("PK__user_bad__C7C7BE6AA7C05141");

            entity.ToTable("user_badges");

            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.BadgeId).HasColumnName("badge_id");
            entity.Property(e => e.AwardedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("awarded_at");

            entity.HasOne(d => d.Badge).WithMany(p => p.UserBadges)
                .HasForeignKey(d => d.BadgeId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__user_badg__badge__4C6B5938");

            entity.HasOne(d => d.User).WithMany(p => p.UserBadges)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__user_badg__user___4B7734FF");
        });

        modelBuilder.Entity<UserGoal>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("PK__user_goa__B9BE370F33769F03");

            entity.ToTable("user_goals");

            entity.Property(e => e.UserId)
                .ValueGeneratedNever()
                .HasColumnName("user_id");
            entity.Property(e => e.DailyMinutes).HasColumnName("daily_minutes");
            entity.Property(e => e.DailyNewTarget)
                .HasDefaultValue(15)
                .HasColumnName("daily_new_target");
            entity.Property(e => e.DailyReviewTarget)
                .HasDefaultValue(30, "df_user_goals_review_target")
                .HasColumnName("daily_review_target");
            entity.Property(e => e.TimeZone)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasDefaultValue("Asia/Ho_Chi_Minh")
                .HasColumnName("time_zone");

            entity.HasOne(d => d.User).WithOne(p => p.UserGoal)
                .HasForeignKey<UserGoal>(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__user_goal__user___6C190EBB");
        });

        modelBuilder.Entity<UserInventory>(entity =>
        {
            entity.HasKey(e => new { e.UserId, e.ItemId }).HasName("PK__user_inv__7C9E17F2E82F4321");

            entity.ToTable("user_inventory");

            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.ItemId).HasColumnName("item_id");
            entity.Property(e => e.ExpiresAt).HasColumnName("expires_at");
            entity.Property(e => e.LastUsedAt).HasColumnName("last_used_at");
            entity.Property(e => e.Quantity).HasColumnName("quantity");

            entity.HasOne(d => d.Item).WithMany(p => p.UserInventories)
                .HasForeignKey(d => d.ItemId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__user_inve__item___214BF109");

            entity.HasOne(d => d.User).WithMany(p => p.UserInventories)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__user_inve__user___2057CCD0");
        });

        modelBuilder.Entity<UserQuestClaim>(entity =>
        {
            entity.HasKey(e => e.ClaimId).HasName("PK__user_que__F9CC0896761F4EC1");

            entity.ToTable("user_quest_claims");

            entity.HasIndex(e => new { e.UserId, e.QuestId, e.PeriodKey }, "uq_user_quest_period").IsUnique();

            entity.Property(e => e.ClaimId).HasColumnName("claim_id");
            entity.Property(e => e.ClaimedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("claimed_at");
            entity.Property(e => e.PeriodKey)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("period_key");
            entity.Property(e => e.QuestId).HasColumnName("quest_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.Quest).WithMany(p => p.UserQuestClaims)
                .HasForeignKey(d => d.QuestId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__user_ques__quest__50FB042B");

            entity.HasOne(d => d.User).WithMany(p => p.UserQuestClaims)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__user_ques__user___5006DFF2");
        });

        modelBuilder.Entity<UserSecurity>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("PK__user_sec__B9BE370F8A030265");

            entity.ToTable("user_security");

            entity.Property(e => e.UserId)
                .ValueGeneratedNever()
                .HasColumnName("user_id");
            entity.Property(e => e.LastPasswordChange).HasColumnName("last_password_change");
            entity.Property(e => e.PasswordHash)
                .HasMaxLength(255)
                .IsUnicode(false)
                .HasColumnName("password_hash");
            entity.Property(e => e.TwoFactorEnabled).HasColumnName("two_factor_enabled");
            entity.Property(e => e.TwoFactorMethod)
                .HasMaxLength(10)
                .IsUnicode(false)
                .HasColumnName("two_factor_method");
            entity.Property(e => e.TwoFactorSecret)
                .HasMaxLength(255)
                .IsUnicode(false)
                .HasColumnName("two_factor_secret");

            entity.HasOne(d => d.User).WithOne(p => p.UserSecurity)
                .HasForeignKey<UserSecurity>(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__user_secu__user___59063A47");
        });

        modelBuilder.Entity<VDailyXp>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("v_daily_xp");

            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.Xp).HasColumnName("xp");
            entity.Property(e => e.XpDate).HasColumnName("xp_date");
        });

        modelBuilder.Entity<VLeagueRanking>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("v_league_ranking");

            entity.Property(e => e.CycleId).HasColumnName("cycle_id");
            entity.Property(e => e.RankNo).HasColumnName("rank_no");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.WeeklyXp).HasColumnName("weekly_xp");
        });

        modelBuilder.Entity<VSessionSummary>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("v_session_summary");

            entity.Property(e => e.FirstTryAccuracy)
                .HasColumnType("numeric(38, 6)")
                .HasColumnName("first_try_accuracy");
            entity.Property(e => e.SessionId).HasColumnName("session_id");
            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.WordsCount).HasColumnName("words_count");
        });

        modelBuilder.Entity<WordMergeMap>(entity =>
        {
            entity.HasKey(e => e.MergeId).HasName("PK__word_mer__56C8C2DB1093377D");

            entity.ToTable("word_merge_map");

            entity.HasIndex(e => e.SourceWordId, "UQ__word_mer__E389304094C2949E").IsUnique();

            entity.Property(e => e.MergeId).HasColumnName("merge_id");
            entity.Property(e => e.MergedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("merged_at");
            entity.Property(e => e.Reason)
                .HasMaxLength(200)
                .HasColumnName("reason");
            entity.Property(e => e.SourceWordId).HasColumnName("source_word_id");
            entity.Property(e => e.TargetWordId).HasColumnName("target_word_id");

            entity.HasOne(d => d.SourceWord).WithOne(p => p.WordMergeMapSourceWord)
                .HasForeignKey<WordMergeMap>(d => d.SourceWordId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__word_merg__sourc__01142BA1");

            entity.HasOne(d => d.TargetWord).WithMany(p => p.WordMergeMapTargetWords)
                .HasForeignKey(d => d.TargetWordId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__word_merg__targe__02084FDA");
        });

        modelBuilder.Entity<XpTransaction>(entity =>
        {
            entity.HasKey(e => e.TxId).HasName("PK__xp_trans__65E44DD1174B4EFB");

            entity.ToTable("xp_transactions");

            entity.Property(e => e.TxId).HasColumnName("tx_id");
            entity.Property(e => e.Amount).HasColumnName("amount");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(sysutcdatetime())")
                .HasColumnName("created_at");
            entity.Property(e => e.Note)
                .HasMaxLength(200)
                .HasColumnName("note");
            entity.Property(e => e.SourceId).HasColumnName("source_id");
            entity.Property(e => e.SourceType)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasColumnName("source_type");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.User).WithMany(p => p.XpTransactions)
                .HasForeignKey(d => d.UserId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK__xp_transa__user___18B6AB08");
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
