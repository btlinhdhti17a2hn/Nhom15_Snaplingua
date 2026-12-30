using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class User
{
    public int UserId { get; set; }

    public string Email { get; set; } = null!;

    public string? DisplayName { get; set; }

    public string? AvatarUrl { get; set; }

    public string Role { get; set; } = null!;

    public string Status { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime? UpdatedAt { get; set; }

    public DateOnly? BirthDate { get; set; }

    public string? Gender { get; set; }

    public string? LearningPurpose { get; set; }

    public int ScalesBalance { get; set; }

    public int GemsBalance { get; set; }

    public virtual ICollection<AdminAction> AdminActionAdmins { get; set; } = new List<AdminAction>();

    public virtual ICollection<AdminAction> AdminActionTargetUsers { get; set; } = new List<AdminAction>();

    public virtual ICollection<AuthProvider> AuthProviders { get; set; } = new List<AuthProvider>();

    public virtual ICollection<CurrencyTransaction> CurrencyTransactions { get; set; } = new List<CurrencyTransaction>();

    public virtual ICollection<DailyProgress> DailyProgresses { get; set; } = new List<DailyProgress>();

    public virtual ICollection<DeviceToken> DeviceTokens { get; set; } = new List<DeviceToken>();

    public virtual ICollection<GroupMember> GroupMembers { get; set; } = new List<GroupMember>();

    public virtual ICollection<GroupMessage> GroupMessages { get; set; } = new List<GroupMessage>();

    public virtual ICollection<Group> Groups { get; set; } = new List<Group>();

    public virtual ICollection<LeagueMember> LeagueMembers { get; set; } = new List<LeagueMember>();

    public virtual NotificationSetting? NotificationSetting { get; set; }

    public virtual ICollection<Notification> Notifications { get; set; } = new List<Notification>();

    public virtual ICollection<PasswordResetToken> PasswordResetTokens { get; set; } = new List<PasswordResetToken>();

    public virtual ICollection<PersonalWord> PersonalWords { get; set; } = new List<PersonalWord>();

    public virtual ICollection<Photo> Photos { get; set; } = new List<Photo>();

    public virtual ICollection<PostComment> PostComments { get; set; } = new List<PostComment>();

    public virtual ICollection<PostLike> PostLikes { get; set; } = new List<PostLike>();

    public virtual ICollection<PostReport> PostReportHandledByNavigations { get; set; } = new List<PostReport>();

    public virtual ICollection<PostReport> PostReportReporters { get; set; } = new List<PostReport>();

    public virtual ICollection<Post> Posts { get; set; } = new List<Post>();

    public virtual ICollection<StudySession> StudySessions { get; set; } = new List<StudySession>();

    public virtual ICollection<Topic> Topics { get; set; } = new List<Topic>();

    public virtual ICollection<UserBadge> UserBadges { get; set; } = new List<UserBadge>();

    public virtual UserGoal? UserGoal { get; set; }

    public virtual ICollection<UserInventory> UserInventories { get; set; } = new List<UserInventory>();

    public virtual ICollection<UserQuestClaim> UserQuestClaims { get; set; } = new List<UserQuestClaim>();

    public virtual UserSecurity? UserSecurity { get; set; }

    public virtual ICollection<XpTransaction> XpTransactions { get; set; } = new List<XpTransaction>();
}
