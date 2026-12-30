using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class StudySession
{
    public int SessionId { get; set; }

    public int UserId { get; set; }

    public string SessionType { get; set; } = null!;

    public int PlannedCount { get; set; }

    public DateTime StartedAt { get; set; }

    public DateTime? EndedAt { get; set; }

    public virtual ICollection<SessionItem> SessionItems { get; set; } = new List<SessionItem>();

    public virtual User User { get; set; } = null!;
}
