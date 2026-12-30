using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class UserGoal
{
    public int UserId { get; set; }

    public int DailyNewTarget { get; set; }

    public string TimeZone { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
