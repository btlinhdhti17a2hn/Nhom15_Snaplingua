using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class UserBadge
{
    public int UserId { get; set; }

    public int BadgeId { get; set; }

    public DateTime AwardedAt { get; set; }

    public virtual Badge Badge { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
