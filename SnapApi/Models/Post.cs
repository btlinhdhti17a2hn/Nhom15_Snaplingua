using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class Post
{
    public int PostId { get; set; }

    public int UserId { get; set; }

    public int PhotoId { get; set; }

    public string? Caption { get; set; }

    public string Visibility { get; set; } = null!;

    public string Status { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual ICollection<AdminAction> AdminActions { get; set; } = new List<AdminAction>();

    public virtual Photo Photo { get; set; } = null!;

    public virtual ICollection<PostComment> PostComments { get; set; } = new List<PostComment>();

    public virtual ICollection<PostLike> PostLikes { get; set; } = new List<PostLike>();

    public virtual ICollection<PostReport> PostReports { get; set; } = new List<PostReport>();

    public virtual ICollection<PostWord> PostWords { get; set; } = new List<PostWord>();

    public virtual User User { get; set; } = null!;
}
