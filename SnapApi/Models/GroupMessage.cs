using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class GroupMessage
{
    public long MessageId { get; set; }

    public int GroupId { get; set; }

    public int UserId { get; set; }

    public string MessageType { get; set; } = null!;

    public string? Content { get; set; }

    public int? BadgeId { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual Badge? Badge { get; set; }

    public virtual Group Group { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
