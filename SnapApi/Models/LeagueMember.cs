using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class LeagueMember
{
    public int CycleId { get; set; }

    public int UserId { get; set; }

    public string? Result { get; set; }

    public virtual LeagueCycle Cycle { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
