using System.Text.Json;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SnapApi.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc.Filters;


namespace SnapApi.Controllers;

public record UpdateProfileRequest(string DisplayName);
public record UpdateGoalRequest(int DailyNewTarget);
public record ChangePasswordRequest(string CurrentPassword, string NewPassword);

[ApiController]
[Authorize]
[OwnUser]
[Route("api/users")]
public class UsersController(SnapContext db) : ControllerBase
{
    [HttpGet("{userId:int}/profile")]
    public async Task<IActionResult> GetProfile(int userId)
    {
        var user = await db.Users
            .AsNoTracking()
            .FirstOrDefaultAsync(u => u.UserId == userId && u.Status != "deleted");

        if (user == null)
            return NotFound(new { message = "Không tìm thấy người dùng" });

        var postsCount = await db.Posts
            .CountAsync(p => p.UserId == userId && p.Status == "active");

        var recentPosts = await db.Posts
            .AsNoTracking()
            .Where(p => p.UserId == userId && p.Status == "active")
            .OrderByDescending(p => p.CreatedAt)
            .Select(p => p.Photo.ImageUrl)
            .Take(30)
            .ToListAsync();

        var latestStreak = await db.DailyProgresses
            .AsNoTracking()
            .Where(d => d.UserId == userId)
            .OrderByDescending(d => d.ProgressDate)
            .Select(d => (int?)d.Streak)
            .FirstOrDefaultAsync() ?? 0;

        var totalXp = await db.XpTransactions
            .Where(x => x.UserId == userId)
            .SumAsync(x => (int?)x.Amount) ?? 0;

        var rankName = await db.LeagueMembers
            .AsNoTracking()
            .Where(m => m.UserId == userId)
            .OrderByDescending(m => m.Cycle.StartAt)
            .Select(m => m.Cycle.Tier.Name)
            .FirstOrDefaultAsync() ?? "Chưa xếp hạng";

        var groupName = await db.GroupMembers
            .AsNoTracking()
            .Where(gm => gm.UserId == userId && gm.Status == "active")
            .OrderByDescending(gm => gm.JoinedAt)
            .Select(gm => gm.Group.Name)
            .FirstOrDefaultAsync() ?? "Chưa tham gia";

        var dailyNewTarget = await db.UserGoals
            .AsNoTracking()
            .Where(g => g.UserId == userId)
            .Select(g => (int?)g.DailyNewTarget)
            .FirstOrDefaultAsync() ?? 15;

        return Ok(new
        {
            user_id = user.UserId,
            email = user.Email,
            display_name = user.DisplayName ?? string.Empty,
            avatar_url = user.AvatarUrl,
            posts_count = postsCount,
            followers_count = 0,
            following_count = 0,
            rank_name = rankName,
            streak = latestStreak,
            group_name = groupName,
            xp = totalXp,
            daily_new_target = dailyNewTarget,
            recent_posts = recentPosts
        });
    }

    [HttpPut("{userId:int}/profile")]
    public async Task<IActionResult> UpdateProfile(int userId, UpdateProfileRequest req)
    {
        var displayName = (req.DisplayName ?? string.Empty).Trim();
        if (string.IsNullOrWhiteSpace(displayName))
            return BadRequest(new { message = "Tên không được để trống" });
        if (displayName.Length > 100)
            return BadRequest(new { message = "Tên tối đa 100 ký tự" });

        var user = await db.Users.FirstOrDefaultAsync(u => u.UserId == userId && u.Status != "deleted");
        if (user == null)
            return NotFound(new { message = "Không tìm thấy người dùng" });

        user.DisplayName = displayName;
        user.UpdatedAt = DateTime.UtcNow;
        await db.SaveChangesAsync();

        return Ok(new
        {
            user_id = user.UserId,
            email = user.Email,
            display_name = user.DisplayName,
            avatar_url = user.AvatarUrl
        });
    }

    [HttpPut("{userId:int}/goal")]
    public async Task<IActionResult> UpdateGoal(int userId, UpdateGoalRequest req)
    {
        if (req.DailyNewTarget <= 0)
            return BadRequest(new { message = "Mục tiêu phải lớn hơn 0" });

        var userExists = await db.Users.AnyAsync(u => u.UserId == userId && u.Status != "deleted");
        if (!userExists)
            return NotFound(new { message = "Không tìm thấy người dùng" });

        var goal = await db.UserGoals.FirstOrDefaultAsync(g => g.UserId == userId);
        if (goal == null)
        {
            goal = new UserGoal
            {
                UserId = userId,
                DailyNewTarget = req.DailyNewTarget,
                TimeZone = "Asia/Ho_Chi_Minh"
            };
            db.UserGoals.Add(goal);
        }
        else
        {
            goal.DailyNewTarget = req.DailyNewTarget;
        }

        await db.SaveChangesAsync();
        return Ok(new
        {
            user_id = userId,
            daily_new_target = goal.DailyNewTarget
        });
    }

    [HttpPut("{userId:int}/password")]
    public async Task<IActionResult> ChangePassword(int userId, ChangePasswordRequest req)
    {
        var currentPassword = req.CurrentPassword ?? string.Empty;
        var newPassword = req.NewPassword ?? string.Empty;

        if (string.IsNullOrEmpty(currentPassword) || newPassword.Length < 8)
            return BadRequest(new { message = "Mật khẩu mới cần ít nhất 8 ký tự" });

        var user = await db.Users
            .Include(u => u.UserSecurity)
            .FirstOrDefaultAsync(u => u.UserId == userId && u.Status == "active");
        if (user == null)
            return NotFound(new { message = "Không tìm thấy người dùng" });

        var hash = user.UserSecurity?.PasswordHash;
        if (hash == null || !hash.StartsWith("$2") || !BCrypt.Net.BCrypt.Verify(currentPassword, hash))
            return Unauthorized(new { message = "Mật khẩu hiện tại không đúng" });

        user.UserSecurity!.PasswordHash = BCrypt.Net.BCrypt.HashPassword(newPassword);
        user.UserSecurity.LastPasswordChange = DateTime.UtcNow;
        user.UpdatedAt = DateTime.UtcNow;
        await db.SaveChangesAsync();

        return Ok(new { message = "Đã đổi mật khẩu thành công" });
    }

    [HttpGet("{userId:int}/home-dashboard")]
    public async Task<IActionResult> GetHomeDashboard(int userId)
    {
        var userExists = await db.Users.AnyAsync(u => u.UserId == userId && u.Status != "deleted");
        if (!userExists)
            return NotFound(new { message = "Không tìm thấy người dùng" });

        var nowVn = DateTime.UtcNow.AddHours(7);
        var todayVn = DateOnly.FromDateTime(nowVn);
        var startOfTodayUtc = nowVn.Date.AddHours(-7);
        var endOfTodayUtc = startOfTodayUtc.AddDays(1);
        var monthStart = new DateOnly(todayVn.Year, todayVn.Month, 1);
        var monthEnd = monthStart.AddMonths(1);

        var goalTarget = await db.UserGoals
            .AsNoTracking()
            .Where(g => g.UserId == userId)
            .Select(g => (int?)g.DailyNewTarget)
            .FirstOrDefaultAsync() ?? 15;

        var todayProgress = await db.DailyProgresses
            .AsNoTracking()
            .FirstOrDefaultAsync(d => d.UserId == userId && d.ProgressDate == todayVn);

        var latestStreak = await db.DailyProgresses
            .AsNoTracking()
            .Where(d => d.UserId == userId)
            .OrderByDescending(d => d.ProgressDate)
            .Select(d => (int?)d.Streak)
            .FirstOrDefaultAsync() ?? 0;

        var reviewDueCount = todayProgress?.ReviewDue ?? await db.PersonalWords
            .CountAsync(w => w.UserId == userId && w.Status != "archived" && w.SrsDueAt <= DateTime.UtcNow);

        var newLearned = todayProgress?.NewLearned ?? 0;
        var newTarget = todayProgress?.NewTarget ?? goalTarget;
        var reviewDone = todayProgress?.ReviewDone ?? 0;
        var reviewTarget = reviewDueCount > 0 ? reviewDueCount : 30;

        var cameraWordsToday = await db.PersonalWords
            .CountAsync(w =>
                w.UserId == userId &&
                w.Source == "camera" &&
                w.CreatedAt >= startOfTodayUtc &&
                w.CreatedAt < endOfTodayUtc);

        var postsToday = await db.Posts
            .CountAsync(p =>
                p.UserId == userId &&
                p.Status == "active" &&
                p.CreatedAt >= startOfTodayUtc &&
                p.CreatedAt < endOfTodayUtc);

        var monthlyStudiedDays = await db.DailyProgresses
            .CountAsync(d =>
                d.UserId == userId &&
                d.ProgressDate >= monthStart &&
                d.ProgressDate < monthEnd &&
                (d.NewLearned > 0 || d.ReviewDone > 0));

        return Ok(new
        {
            coins = 0,
            gems = 0,
            streak = todayProgress?.Streak ?? latestStreak,
            new_learned = newLearned,
            new_target = newTarget > 0 ? newTarget : goalTarget,
            review_done = reviewDone,
            review_due = reviewDueCount,
            monthly_quest = new
            {
                id = $"monthly_{todayVn.Year}_{todayVn.Month}",
                title = $"Nhiệm vụ\ntháng {todayVn.Month}",
                current = monthlyStudiedDays,
                target = 20,
                mascot_asset = "assets/images/mascot/sticker_september.png"
            },
            daily_quests = new object[]
            {
                new
                {
                    id = "daily_camera_words",
                    title = "Lưu 5 từ mới qua hình ảnh",
                    current = cameraWordsToday,
                    target = 5,
                    mascot_asset = "assets/images/mascot/home_quest_chest.png"
                },
                new
                {
                    id = "daily_review_words",
                    title = $"Ôn tập {reviewTarget} từ vựng",
                    current = reviewDone,
                    target = reviewTarget,
                    mascot_asset = "assets/images/mascot/home_quest_chest.png"
                },
                new
                {
                    id = "daily_community_post",
                    title = "Đăng hình ảnh lên cộng đồng 1 lần",
                    current = postsToday,
                    target = 1,
                    mascot_asset = "assets/images/mascot/home_quest_chest.png"
                }
            }
        });
    }

    [HttpGet("{userId:int}/streak")]
    public async Task<IActionResult> GetStreak(int userId, [FromQuery] int? year, [FromQuery] int? month)
    {
        var userExists = await db.Users.AnyAsync(u => u.UserId == userId && u.Status != "deleted");
        if (!userExists)
            return NotFound(new { message = "Không tìm thấy người dùng" });

        var nowVn = DateTime.UtcNow.AddHours(7);
        var targetYear = year ?? nowVn.Year;
        var targetMonth = month is >= 1 and <= 12 ? month.Value : nowVn.Month;
        var startDate = new DateOnly(targetYear, targetMonth, 1);
        var endDate = startDate.AddMonths(1);

        var studiedDays = await db.DailyProgresses
            .AsNoTracking()
            .Where(d =>
                d.UserId == userId &&
                d.ProgressDate >= startDate &&
                d.ProgressDate < endDate &&
                (d.NewLearned > 0 || d.ReviewDone > 0))
            .Select(d => d.ProgressDate.Day)
            .OrderBy(day => day)
            .ToListAsync();

        var currentStreak = await db.DailyProgresses
            .AsNoTracking()
            .Where(d => d.UserId == userId)
            .OrderByDescending(d => d.ProgressDate)
            .Select(d => (int?)d.Streak)
            .FirstOrDefaultAsync() ?? 0;

        return Ok(new
        {
            year = targetYear,
            month = targetMonth,
            current_streak = currentStreak,
            studied_days = studiedDays,
            frozen_days = Array.Empty<int>()
        });
    }

    [HttpGet("{userId:int}/notifications")]
    public async Task<IActionResult> GetNotifications(int userId)
    {
        var userExists = await db.Users.AnyAsync(u => u.UserId == userId && u.Status != "deleted");
        if (!userExists)
            return NotFound(new { message = "Không tìm thấy người dùng" });

        var rows = await db.Notifications
            .AsNoTracking()
            .Where(n => n.UserId == userId)
            .OrderByDescending(n => n.SentAt)
            .Take(50)
            .ToListAsync();

        var result = rows.Select(n =>
        {
            Dictionary<string, object?>? payloadObj = null;
            if (!string.IsNullOrWhiteSpace(n.Payload))
            {
                try
                {
                    payloadObj = JsonSerializer.Deserialize<Dictionary<string, object?>>(n.Payload);
                }
                catch
                {
                    payloadObj = null;
                }
            }

            var (defaultTitle, defaultMessage) = n.Type switch
            {
                "review_due" => ("Đến giờ ôn tập!", "Bạn có từ vựng cần ôn tập hôm nay."),
                "streak" => ("Cập nhật chuỗi streak", "Hãy tiếp tục duy trì chuỗi học mỗi ngày nhé!"),
                "rank_up" => ("Chúc mừng thăng hạng!", "Bạn vừa lên hạng mới trong bảng xếp hạng."),
                "top_rank" => ("Chúc mừng đạt Top!", "Bạn đang dẫn đầu bảng xếp hạng tuần này."),
                "follow" => ("Người theo dõi mới", "Có người vừa theo dõi bạn."),
                _ => ("Thông báo", null)
            };

            string? ReadString(string key) =>
                payloadObj != null && payloadObj.TryGetValue(key, out var val) && val != null
                    ? val.ToString()
                    : null;

            return new
            {
                notification_id = n.NotificationId,
                type = n.Type,
                title = ReadString("title") ?? defaultTitle,
                message = ReadString("message") ?? defaultMessage,
                date_label = ReadString("date_label") ?? n.SentAt.AddHours(7).ToString("dd/MM/yyyy"),
                image_asset = ReadString("image_asset"),
                read_at = n.ReadAt,
                is_read = n.ReadAt != null,
                is_following_back = false
            };
        });

        return Ok(new { items = result });
    }

    [HttpGet("{userId:int}/shop")]
    public async Task<IActionResult> GetShop(int userId)
    {
        var userExists = await db.Users.AnyAsync(u => u.UserId == userId && u.Status != "deleted");
        if (!userExists)
            return NotFound(new { message = "Không tìm thấy người dùng" });

        var items = await db.Items
            .AsNoTracking()
            .OrderBy(i => i.ItemId)
            .Select(i => new
            {
                item_id = i.ItemId,
                code = i.Code,
                name = i.Name,
                description = i.Description ?? string.Empty,
                cost_scales = i.CostScales,
                cost_gems = i.CostGems,
                quantity = i.UserInventories
                    .Where(inv => inv.UserId == userId)
                    .Select(inv => (int?)inv.Quantity)
                    .FirstOrDefault() ?? 0
            })
            .ToListAsync();

        return Ok(new
        {
            scales = 0,
            gems = 0,
            items
        });
    }
}
public class OwnUserAttribute : Attribute, IAuthorizationFilter
{
    public void OnAuthorization(AuthorizationFilterContext context)
    {
        var mine = context.HttpContext.User.FindFirst("userId")?.Value;
        if (mine != context.RouteData.Values["userId"]?.ToString())
            context.Result = new ForbidResult();
    }
}
