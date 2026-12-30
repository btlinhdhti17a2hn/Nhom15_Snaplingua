using Microsoft.EntityFrameworkCore;
using SnapApi.Models;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddDbContext<SnapContext>(o =>
    o.UseSqlServer(builder.Configuration.GetConnectionString("Snap")));

var app = builder.Build();

app.MapControllers();
app.Run();