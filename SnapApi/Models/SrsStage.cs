using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class SrsStage
{
    public byte Stage { get; set; }

    public int IntervalDays { get; set; }

    public virtual ICollection<PersonalWord> PersonalWords { get; set; } = new List<PersonalWord>();
}
