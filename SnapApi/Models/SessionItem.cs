using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class SessionItem
{
    public int ItemId { get; set; }

    public int SessionId { get; set; }

    public int PersonalWordId { get; set; }

    public byte RoundNo { get; set; }

    public string QuestionType { get; set; } = null!;

    public bool FirstTryCorrect { get; set; }

    public int AttemptsCount { get; set; }

    public int? Score { get; set; }

    public string? Payload { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual PersonalWord PersonalWord { get; set; } = null!;

    public virtual StudySession Session { get; set; } = null!;
}
