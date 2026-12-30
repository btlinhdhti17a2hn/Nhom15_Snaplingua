using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class WordMergeMap
{
    public int MergeId { get; set; }

    public int SourceWordId { get; set; }

    public int TargetWordId { get; set; }

    public string? Reason { get; set; }

    public DateTime MergedAt { get; set; }

    public virtual DictionaryWord SourceWord { get; set; } = null!;

    public virtual DictionaryWord TargetWord { get; set; } = null!;
}
