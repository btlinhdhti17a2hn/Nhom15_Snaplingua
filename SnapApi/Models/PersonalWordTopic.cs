using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class PersonalWordTopic
{
    public int PersonalWordId { get; set; }

    public int TopicId { get; set; }

    public bool IsPrimary { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual PersonalWord PersonalWord { get; set; } = null!;

    public virtual Topic Topic { get; set; } = null!;
}
