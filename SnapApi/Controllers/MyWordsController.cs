using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SnapApi.Models;

namespace SnapApi.Controllers;

public record CreateTopicRequest(string Name, string? Icon = null);
public record CreateCustomWordRequest(string Headword, string MeaningVi, int? TopicId, string? Ipa = null, string? ExampleEn = null);
public record UpdateWordRequest(string Headword, string MeaningVi, string? Ipa = null, string? ExampleEn = null);

[ApiController]
[Authorize]
[OwnUser]
[Route("api/users/{userId:int}/words")]
public class MyWordsController(SnapContext db) : ControllerBase
{
    [HttpGet("topics")]
    public async Task<IActionResult> GetTopics(int userId)
    {
        var topics = await db.Topics
            .AsNoTracking()
            .Where(t => t.OwnerId == null || t.OwnerId == userId)
            .OrderBy(t => t.OwnerId == null ? 0 : 1)
            .ThenBy(t => t.TopicId)
            .Select(t => new
            {
                t.TopicId,
                t.Name,
                t.Icon,
                IsSystem = t.OwnerId == null,
                WordCount = t.PersonalWordTopics.Count(pwt =>
                    pwt.PersonalWord.UserId == userId &&
                    pwt.PersonalWord.Status != "archived"),
                LearnedCount = t.PersonalWordTopics.Count(pwt =>
                    pwt.PersonalWord.UserId == userId &&
                    pwt.PersonalWord.Status == "learned")
            })
            .ToListAsync();

        var items = topics.Select(t => new
        {
            t.TopicId,
            t.Name,
            t.Icon,
            t.IsSystem,
            t.WordCount,
            t.LearnedCount,
            ProgressPercent = t.WordCount == 0
                ? 0
                : (int)Math.Round(t.LearnedCount * 100.0 / t.WordCount)
        });

        return Ok(new { items });
    }

    [HttpPost("topics")]
    public async Task<IActionResult> CreateTopic(int userId, CreateTopicRequest req)
    {
        var name = (req.Name ?? string.Empty).Trim();
        if (string.IsNullOrWhiteSpace(name))
            return BadRequest(new { message = "Vui lòng nhập tên chủ đề" });
        if (name.Length > 100)
            return BadRequest(new { message = "Tên chủ đề tối đa 100 ký tự" });

        var nameLower = name.ToLower();
        var exists = await db.Topics.AnyAsync(t =>
            (t.OwnerId == null || t.OwnerId == userId) &&
            t.Name.ToLower() == nameLower);
        if (exists)
            return Conflict(new { message = "Chủ đề này đã tồn tại" });

        var topic = new Topic
        {
            Name = name,
            Icon = string.IsNullOrWhiteSpace(req.Icon) ? "book" : req.Icon.Trim(),
            OwnerId = userId,
            Visibility = "private"
        };
        db.Topics.Add(topic);
        await db.SaveChangesAsync();

        return Ok(new
        {
            message = "Đã thêm chủ đề",
            topicId = topic.TopicId,
            name = topic.Name,
            icon = topic.Icon
        });
    }

    [HttpGet]
    public async Task<IActionResult> Get(
        int userId,
        [FromQuery] string? q = null,
        [FromQuery] int? topicId = null)
    {
        var query = db.PersonalWords
            .AsNoTracking()
            .Where(p => p.UserId == userId && p.Status != "archived");

        if (topicId.HasValue)
        {
            query = query.Where(p =>
                p.PersonalWordTopic != null &&
                p.PersonalWordTopic.TopicId == topicId.Value);
        }

        if (!string.IsNullOrWhiteSpace(q))
        {
            var term = q.Trim().ToLower();
            query = query.Where(p =>
                (p.Word != null && (
                    p.Word.Headword.ToLower().Contains(term) ||
                    p.Word.MeaningVi.ToLower().Contains(term))) ||
                (p.CustomHeadword != null && p.CustomHeadword.ToLower().Contains(term)) ||
                (p.CustomMeaningVi != null && p.CustomMeaningVi.ToLower().Contains(term)));
        }

        var items = await query
            .OrderByDescending(p => p.CreatedAt)
            .Select(p => new
            {
                p.PersonalWordId,
                p.WordId,
                Headword = p.CustomHeadword ?? (p.Word != null ? p.Word.Headword : null),
                Ipa = p.CustomIpa ?? (p.Word != null ? p.Word.Ipa : null),
                MeaningVi = p.CustomMeaningVi ?? (p.Word != null ? p.Word.MeaningVi : null),
                ExampleEn = p.CustomExampleEn ?? (p.Word != null ? p.Word.ExampleEn : null),
                AudioUrl = p.Word != null ? p.Word.AudioUrl : null,
                p.Status,
                TopicId = p.PersonalWordTopic != null ? (int?)p.PersonalWordTopic.TopicId : null
            })
            .ToListAsync();

        return Ok(new { items });
    }

    [HttpPost("{wordId:int}")]
    public async Task<IActionResult> Add(int userId, int wordId)
    {
        if (!await db.DictionaryWords.AnyAsync(w => w.WordId == wordId))
            return NotFound(new { message = "Không có từ này" });

        var item = await db.PersonalWords
            .FirstOrDefaultAsync(p => p.UserId == userId && p.WordId == wordId);
        if (item == null)
            db.PersonalWords.Add(new PersonalWord { UserId = userId, WordId = wordId, Source = "manual" });
        else
            item.Status = "learning";

        await db.SaveChangesAsync();
        return Ok(new { message = "Đã lưu" });
    }

    [HttpPost("custom")]
    public async Task<IActionResult> AddCustom(int userId, CreateCustomWordRequest req)
    {
        var headword = (req.Headword ?? string.Empty).Trim();
        var meaningVi = (req.MeaningVi ?? string.Empty).Trim();

        if (string.IsNullOrWhiteSpace(headword) || string.IsNullOrWhiteSpace(meaningVi))
            return BadRequest(new { message = "Vui lòng nhập đầy đủ từ vựng và nghĩa" });
        if (headword.Length > 100 || meaningVi.Length > 500)
            return BadRequest(new { message = "Từ vựng hoặc nghĩa vượt quá độ dài cho phép" });

        if (req.TopicId.HasValue)
        {
            var topicExists = await db.Topics.AnyAsync(t =>
                t.TopicId == req.TopicId.Value &&
                (t.OwnerId == null || t.OwnerId == userId));
            if (!topicExists)
                return NotFound(new { message = "Không tìm thấy chủ đề" });
        }

        // Reuse existing dictionary word if headword matches (keeps unique index safe).
        var normalized = headword.ToLower();
        var dictWord = await db.DictionaryWords
            .FirstOrDefaultAsync(d => d.NormalizedHeadword == normalized);

        PersonalWord? item = null;
        if (dictWord != null)
        {
            item = await db.PersonalWords
                .Include(p => p.PersonalWordTopic)
                .FirstOrDefaultAsync(p => p.UserId == userId && p.WordId == dictWord.WordId);
        }

        if (item == null)
        {
            item = new PersonalWord
            {
                UserId = userId,
                WordId = dictWord?.WordId,
                CustomHeadword = dictWord == null ? headword : null,
                CustomMeaningVi = dictWord == null
                    ? meaningVi
                    : (string.Equals(dictWord.MeaningVi.Trim(), meaningVi, StringComparison.OrdinalIgnoreCase)
                        ? null
                        : meaningVi),
                CustomIpa = string.IsNullOrWhiteSpace(req.Ipa) ? null : req.Ipa.Trim(),
                CustomExampleEn = string.IsNullOrWhiteSpace(req.ExampleEn) ? null : req.ExampleEn.Trim(),
                Status = "learning",
                Source = "manual"
            };
            db.PersonalWords.Add(item);
            await db.SaveChangesAsync();
        }
        else
        {
            item.Status = "learning";
            if (!string.Equals(dictWord?.MeaningVi.Trim(), meaningVi, StringComparison.OrdinalIgnoreCase))
                item.CustomMeaningVi = meaningVi;
            if (!string.IsNullOrWhiteSpace(req.Ipa))
                item.CustomIpa = req.Ipa.Trim();
            if (!string.IsNullOrWhiteSpace(req.ExampleEn))
                item.CustomExampleEn = req.ExampleEn.Trim();
        }

        if (req.TopicId.HasValue)
        {
            var existingTopic = await db.PersonalWordTopics
                .FirstOrDefaultAsync(t => t.PersonalWordId == item.PersonalWordId);
            if (existingTopic == null)
            {
                db.PersonalWordTopics.Add(new PersonalWordTopic
                {
                    PersonalWordId = item.PersonalWordId,
                    TopicId = req.TopicId.Value,
                    IsPrimary = true
                });
            }
            else
            {
                existingTopic.TopicId = req.TopicId.Value;
                existingTopic.IsPrimary = true;
            }
        }

        await db.SaveChangesAsync();
        return Ok(new { message = "Đã thêm từ vựng", personalWordId = item.PersonalWordId });
    }

    [HttpPut("{personalWordId:int}")]
    public async Task<IActionResult> Update(int userId, int personalWordId, UpdateWordRequest req)
    {
        var headword = (req.Headword ?? string.Empty).Trim();
        var meaningVi = (req.MeaningVi ?? string.Empty).Trim();

        if (string.IsNullOrWhiteSpace(headword) || string.IsNullOrWhiteSpace(meaningVi))
            return BadRequest(new { message = "Vui lòng nhập đầy đủ từ vựng và nghĩa" });
        if (headword.Length > 100 || meaningVi.Length > 500)
            return BadRequest(new { message = "Từ vựng hoặc nghĩa vượt quá độ dài cho phép" });

        var item = await db.PersonalWords
            .FirstOrDefaultAsync(p => p.UserId == userId && p.PersonalWordId == personalWordId && p.Status != "archived");
        if (item == null)
            return NotFound(new { message = "Không tìm thấy từ vựng" });

        item.CustomHeadword = headword;
        item.CustomMeaningVi = meaningVi;
        if (req.Ipa != null)
            item.CustomIpa = string.IsNullOrWhiteSpace(req.Ipa) ? null : req.Ipa.Trim();
        if (req.ExampleEn != null)
            item.CustomExampleEn = string.IsNullOrWhiteSpace(req.ExampleEn) ? null : req.ExampleEn.Trim();

        await db.SaveChangesAsync();
        return Ok(new { message = "Đã cập nhật từ vựng" });
    }

    [HttpDelete("{personalWordId:int}")]
    public async Task<IActionResult> Remove(int userId, int personalWordId)
    {
        var item = await db.PersonalWords
            .FirstOrDefaultAsync(p => p.UserId == userId && p.PersonalWordId == personalWordId);
        if (item == null) return NotFound(new { message = "Không tìm thấy" });

        item.Status = "archived"; // giữ lịch sử học
        await db.SaveChangesAsync();
        return Ok(new { message = "Đã xoá" });
    }
}