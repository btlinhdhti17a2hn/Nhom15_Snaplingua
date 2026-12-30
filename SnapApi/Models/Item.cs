using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class Item
{
    public int ItemId { get; set; }

    public string Code { get; set; } = null!;

    public string Name { get; set; } = null!;

    public string? Description { get; set; }

    public int? CostScales { get; set; }

    public int? CostGems { get; set; }

    public DateTime CreatedAt { get; set; }

    public string ItemType { get; set; } = null!;

    public string? ImageUrl { get; set; }

    public int? DurationMinutes { get; set; }

    public decimal? XpMultiplier { get; set; }

    public virtual ICollection<UserInventory> UserInventories { get; set; } = new List<UserInventory>();
}
