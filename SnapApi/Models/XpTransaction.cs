using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class XpTransaction
{
    public long TxId { get; set; }

    public int UserId { get; set; }

    public string SourceType { get; set; } = null!;

    public int? SourceId { get; set; }

    public int Amount { get; set; }

    public string? Note { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual User User { get; set; } = null!;
}
