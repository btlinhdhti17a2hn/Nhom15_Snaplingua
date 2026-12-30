using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class LeagueTier
{
    public int TierId { get; set; }

    public string Name { get; set; } = null!;

    public int OrderIndex { get; set; }

    public string? XpCapRule { get; set; }

    public virtual ICollection<LeagueCycle> LeagueCycles { get; set; } = new List<LeagueCycle>();
}
