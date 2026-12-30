using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class Topic
{
    public int TopicId { get; set; }

    public string Name { get; set; } = null!;

    public string? Icon { get; set; }

    public int? OwnerId { get; set; }

    public string Visibility { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual User? Owner { get; set; }

    public virtual ICollection<PersonalWordTopic> PersonalWordTopics { get; set; } = new List<PersonalWordTopic>();
}
