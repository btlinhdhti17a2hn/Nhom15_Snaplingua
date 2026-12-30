using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class AdminAction
{
    public int ActionId { get; set; }

    public int AdminId { get; set; }

    public int? TargetUserId { get; set; }

    public int? TargetPostId { get; set; }

    public int? TargetCommentId { get; set; }

    public string ActionName { get; set; } = null!;

    public string? Reason { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual User Admin { get; set; } = null!;

    public virtual PostComment? TargetComment { get; set; }

    public virtual Post? TargetPost { get; set; }

    public virtual User? TargetUser { get; set; }
}
