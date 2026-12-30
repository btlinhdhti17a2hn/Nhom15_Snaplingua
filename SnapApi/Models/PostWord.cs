using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class PostWord
{
    public int PostWordId { get; set; }

    public int PostId { get; set; }

    public int? WordId { get; set; }

    public string MeaningSnapshot { get; set; } = null!;

    public string? ExampleSnapshot { get; set; }

    public string? AudioUrlSnapshot { get; set; }

    public virtual Post Post { get; set; } = null!;

    public virtual DictionaryWord? Word { get; set; }
}
