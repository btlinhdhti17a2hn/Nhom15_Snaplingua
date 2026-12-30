using System;
using System.Collections.Generic;

namespace SnapApi.Models;

public partial class UserSecurity
{
    public int UserId { get; set; }

    public string? PasswordHash { get; set; }

    public bool TwoFactorEnabled { get; set; }

    public string? TwoFactorMethod { get; set; }

    public string? TwoFactorSecret { get; set; }

    public DateTime? LastPasswordChange { get; set; }

    public virtual User User { get; set; } = null!;
}
