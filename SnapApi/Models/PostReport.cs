using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class PostReport
{
    public int ReportId { get; set; }

    public int PostId { get; set; }

    public int ReporterId { get; set; }

    public string Reason { get; set; } = null!;

    public string? Details { get; set; }

    public string Status { get; set; } = null!;

    public int? HandledBy { get; set; }

    public DateTime? HandledAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual User? HandledByNavigation { get; set; }

    public virtual Post Post { get; set; } = null!;

    public virtual User Reporter { get; set; } = null!;
}
