using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class VLeagueRanking
{
    public int CycleId { get; set; }

    public int UserId { get; set; }

    public int WeeklyXp { get; set; }

    public long? RankNo { get; set; }
}
