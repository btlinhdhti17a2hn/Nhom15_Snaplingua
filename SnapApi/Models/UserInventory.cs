using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class UserInventory
{
    public int UserId { get; set; }

    public int ItemId { get; set; }

    public int Quantity { get; set; }

    public DateTime? ExpiresAt { get; set; }

    public DateTime? LastUsedAt { get; set; }

    public virtual Item Item { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
