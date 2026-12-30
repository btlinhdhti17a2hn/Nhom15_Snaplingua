using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class Detection
{
    public int DetectionId { get; set; }

    public int PhotoId { get; set; }

    public string ModelVersion { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual ICollection<DetectionWord> DetectionWords { get; set; } = new List<DetectionWord>();

    public virtual Photo Photo { get; set; } = null!;
}
