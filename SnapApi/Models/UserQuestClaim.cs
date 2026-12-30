using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class UserQuestClaim
{
    public long ClaimId { get; set; }

    public int UserId { get; set; }

    public int QuestId { get; set; }

    public string PeriodKey { get; set; } = null!;

    public DateTime ClaimedAt { get; set; }

    public virtual QuestDefinition Quest { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
