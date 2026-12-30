using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class QuestDefinition
{
    public int QuestId { get; set; }

    public string Code { get; set; } = null!;

    public string Title { get; set; } = null!;

    public string QuestScope { get; set; } = null!;

    public string MetricType { get; set; } = null!;

    public int TargetCount { get; set; }

    public int RewardScales { get; set; }

    public int RewardGems { get; set; }

    public int? RewardBadgeId { get; set; }

    public bool IsActive { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual Badge? RewardBadge { get; set; }

    public virtual ICollection<UserQuestClaim> UserQuestClaims { get; set; } = new List<UserQuestClaim>();
}
