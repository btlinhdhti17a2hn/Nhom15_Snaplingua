using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class DetectionWord
{
    public int DetectionWordId { get; set; }

    public int DetectionId { get; set; }

    public int LabelId { get; set; }

    public decimal Confidence { get; set; }

    public double? BboxX { get; set; }

    public double? BboxY { get; set; }

    public double? BboxW { get; set; }

    public double? BboxH { get; set; }

    public bool Selected { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual Detection Detection { get; set; } = null!;

    public virtual ModelLabel Label { get; set; } = null!;
}
