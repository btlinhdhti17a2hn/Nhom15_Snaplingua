using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class AuthProvider
{
    public int ProviderId { get; set; }

    public int UserId { get; set; }

    public string Provider { get; set; } = null!;

    public string ProviderUid { get; set; } = null!;

    public bool EmailVerified { get; set; }

    public DateTime LinkedAt { get; set; }

    public virtual User User { get; set; } = null!;
}
