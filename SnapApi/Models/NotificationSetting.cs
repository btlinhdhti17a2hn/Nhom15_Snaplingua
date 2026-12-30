using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class NotificationSetting
{
    public int UserId { get; set; }

    public bool PushEnabled { get; set; }

    public TimeOnly? MorningTime { get; set; }

    public TimeOnly? EveningTime { get; set; }

    public bool ContextualAllowed { get; set; }

    public virtual User User { get; set; } = null!;
}
