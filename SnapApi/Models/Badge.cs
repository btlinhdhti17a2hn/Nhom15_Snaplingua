using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class Badge
{
    public int BadgeId { get; set; }

    public string Code { get; set; } = null!;

    public string Name { get; set; } = null!;

    public string? IconUrl { get; set; }

    public string StickerUrl { get; set; } = null!;

    public bool StickerAnimated { get; set; }

    public string? Description { get; set; }

    public string ConditionType { get; set; } = null!;

    public int Threshold { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual ICollection<GroupMessage> GroupMessages { get; set; } = new List<GroupMessage>();

    public virtual ICollection<PostComment> PostComments { get; set; } = new List<PostComment>();

    public virtual ICollection<QuestDefinition> QuestDefinitions { get; set; } = new List<QuestDefinition>();

    public virtual ICollection<UserBadge> UserBadges { get; set; } = new List<UserBadge>();
}
