using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class PersonalWord
{
    public int PersonalWordId { get; set; }

    public int UserId { get; set; }

    public int? WordId { get; set; }

    public string? CustomHeadword { get; set; }

    public string? CustomIpa { get; set; }

    public string? CustomMeaningVi { get; set; }

    public string Status { get; set; } = null!;

    public string Source { get; set; } = null!;

    public int? SourcePhotoId { get; set; }

    public byte SrsStage { get; set; }

    public decimal SrsEase { get; set; }

    public DateTime SrsDueAt { get; set; }

    public int Repetitions { get; set; }

    public int WrongStreak { get; set; }

    public int ForgetCount { get; set; }

    public DateTime? LastReviewedAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public string? CustomExampleEn { get; set; }

    public virtual PersonalWordTopic? PersonalWordTopic { get; set; }

    public virtual ICollection<SessionItem> SessionItems { get; set; } = new List<SessionItem>();

    public virtual Photo? SourcePhoto { get; set; }

    public virtual SrsStage SrsStageNavigation { get; set; } = null!;

    public virtual User User { get; set; } = null!;

    public virtual DictionaryWord? Word { get; set; }
}
