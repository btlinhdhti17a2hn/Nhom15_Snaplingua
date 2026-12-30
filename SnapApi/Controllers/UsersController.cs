using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SnapApi.Models;

namespace SnapApi.Controllers;

public record UpdateProfileRequest(string DisplayName);
public record UpdateGoalRequest(int DailyNewTarget);

[ApiController]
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
}
