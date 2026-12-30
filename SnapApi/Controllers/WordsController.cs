using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SnapApi.Models;

namespace SnapApi.Controllers;

[ApiController]
[Route("api/words")]
public class WordsController(SnapContext db) : ControllerBase
{
    [HttpGet]
    public async Task<IActionResult> GetAll() =>
        Ok(await db.DictionaryWords
            .Select(w => new { w.WordId, w.Headword, w.Ipa, w.MeaningVi })
            .ToListAsync());
}