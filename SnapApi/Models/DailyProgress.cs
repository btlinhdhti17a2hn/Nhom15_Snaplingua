using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class DailyProgress
{
    public int ProgressId { get; set; }

    public int UserId { get; set; }

    public DateOnly ProgressDate { get; set; }

    public int NewTarget { get; set; }

    public int NewLearned { get; set; }

    public int ReviewDue { get; set; }

    public int ReviewDone { get; set; }

    public int Streak { get; set; }

    public int XpGained { get; set; }

    public bool IsFrozen { get; set; }

    public virtual User User { get; set; } = null!;
}
