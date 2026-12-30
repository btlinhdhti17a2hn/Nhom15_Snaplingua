using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class VDailyXp
{
    public int UserId { get; set; }

    public DateOnly? XpDate { get; set; }

    public int? Xp { get; set; }
}
