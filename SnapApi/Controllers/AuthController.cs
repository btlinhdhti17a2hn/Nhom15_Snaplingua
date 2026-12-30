using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SnapApi.Models;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.IdentityModel.Tokens;

namespace SnapApi.Controllers;

public record AuthRequest(string Email, string Password);

[ApiController]
[Route("api/auth")]
public class AuthController(SnapContext db, IConfiguration config) : ControllerBase
{
    [HttpPost("register")]
    public async Task<IActionResult> Register(AuthRequest req)
    {
        var email = (req.Email ?? string.Empty).Trim().ToLowerInvariant();
        var password = req.Password ?? string.Empty;

        if (string.IsNullOrWhiteSpace(email) || !email.Contains('@') || email.Length > 128 || password.Length < 8)
            return BadRequest(new { message = "Email chưa đúng (tối đa 128 ký tự) hoặc mật khẩu dưới 8 ký tự" });
        if (await db.Users.AnyAsync(u => u.Email == email))
            return Conflict(new { message = "Email đã được dùng" });

        var user = new User
        {
            Email = email,
            UserSecurity = new UserSecurity
            {
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(password)
            },
            AuthProviders =
            [
                new AuthProvider
                {
                    Provider = "password",
                    ProviderUid = email,
                    EmailVerified = false
                }
            ]
        };
        db.Users.Add(user);
        await db.SaveChangesAsync();
        
        return Ok(new { user.UserId, user.Email, user.DisplayName, user.AvatarUrl, token = CreateToken(user.UserId) });
    }

    [HttpPost("login")]
    public async Task<IActionResult> Login(AuthRequest req)
    {
        var email = (req.Email ?? string.Empty).Trim().ToLowerInvariant();
        var password = req.Password ?? string.Empty;

        if (string.IsNullOrWhiteSpace(email) || string.IsNullOrEmpty(password))
            return BadRequest(new { message = "Vui lòng nhập email và mật khẩu" });

        var user = await db.Users.Include(u => u.UserSecurity)
            .FirstOrDefaultAsync(u => u.Email == email);
        var hash = user?.UserSecurity?.PasswordHash;

        if (user == null || user.Status != "active" || hash == null ||
            !hash.StartsWith("$2") || !BCrypt.Net.BCrypt.Verify(password, hash))
            return Unauthorized(new { message = "Sai email hoặc mật khẩu" });

        return Ok(new { user.UserId, user.Email, user.DisplayName, user.AvatarUrl, token = CreateToken(user.UserId) });
    }
        private string CreateToken(int userId) => new JwtSecurityTokenHandler().WriteToken(
        new JwtSecurityToken(
            claims: [new Claim("userId", userId.ToString())],
            expires: DateTime.UtcNow.AddDays(7),
            signingCredentials: new SigningCredentials(
                new SymmetricSecurityKey(Encoding.UTF8.GetBytes(config["Jwt:Key"]!)),
                SecurityAlgorithms.HmacSha256)));
}