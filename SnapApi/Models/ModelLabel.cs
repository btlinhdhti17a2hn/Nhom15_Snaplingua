using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class ModelLabel
{
    public int LabelId { get; set; }

    public string Label { get; set; } = null!;

    public int? WordId { get; set; }

    public virtual ICollection<DetectionWord> DetectionWords { get; set; } = new List<DetectionWord>();

    public virtual DictionaryWord? Word { get; set; }
}
