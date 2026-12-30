using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class VSessionSummary
{
    public int SessionId { get; set; }

    public int UserId { get; set; }

    public int? WordsCount { get; set; }

    public decimal? FirstTryAccuracy { get; set; }
}
