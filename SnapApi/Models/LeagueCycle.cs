using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class LeagueCycle
{
    public int CycleId { get; set; }

    public int TierId { get; set; }

    public DateTime StartAt { get; set; }

    public DateTime EndAt { get; set; }

    public string Status { get; set; } = null!;

    public virtual ICollection<LeagueMember> LeagueMembers { get; set; } = new List<LeagueMember>();

    public virtual LeagueTier Tier { get; set; } = null!;
}
