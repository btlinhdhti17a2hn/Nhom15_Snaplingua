using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class DictionaryWord
{
    public int WordId { get; set; }

    public string Headword { get; set; } = null!;

    public string? NormalizedHeadword { get; set; }

    public string? Ipa { get; set; }

    public string? Pos { get; set; }

    public string MeaningVi { get; set; } = null!;

    public string? ExampleEn { get; set; }

    public string? ExampleVi { get; set; }

    public string? AudioUrl { get; set; }

    public string? ImageUrl { get; set; }

    public string CreatedBy { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual ICollection<ModelLabel> ModelLabels { get; set; } = new List<ModelLabel>();

    public virtual ICollection<PersonalWord> PersonalWords { get; set; } = new List<PersonalWord>();

    public virtual ICollection<PostWord> PostWords { get; set; } = new List<PostWord>();

    public virtual WordMergeMap? WordMergeMapSourceWord { get; set; }

    public virtual ICollection<WordMergeMap> WordMergeMapTargetWords { get; set; } = new List<WordMergeMap>();
}
