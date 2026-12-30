using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class DeviceToken
{
    public int TokenId { get; set; }

    public int UserId { get; set; }

    public string DeviceType { get; set; } = null!;

    public string? DeviceId { get; set; }

    public string FcmToken { get; set; } = null!;

    public DateTime? LastActiveAt { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual User User { get; set; } = null!;
}
