using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class Notification
{
    public long NotificationId { get; set; }

    public int UserId { get; set; }

    public string Type { get; set; } = null!;

    public string? Payload { get; set; }

    public DateTime SentAt { get; set; }

    public DateTime? ReadAt { get; set; }

    public virtual User User { get; set; } = null!;
}
