using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class Photo
{
    public int PhotoId { get; set; }

    public int? UserId { get; set; }

    public string ImageUrl { get; set; } = null!;

    public int Width { get; set; }

    public int Height { get; set; }

    public string Format { get; set; } = null!;

    public long? SizeBytes { get; set; }

    public string Source { get; set; } = null!;

    public string? ChecksumSha256 { get; set; }

    public DateTime? TakenAt { get; set; }

    public DateTime UploadedAt { get; set; }

    public virtual ICollection<Detection> Detections { get; set; } = new List<Detection>();

    public virtual ICollection<PersonalWord> PersonalWords { get; set; } = new List<PersonalWord>();

    public virtual ICollection<Post> Posts { get; set; } = new List<Post>();

    public virtual User? User { get; set; }
}
