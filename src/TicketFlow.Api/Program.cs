using System.Diagnostics;
using System.Text.Json;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using TicketFlow.Api.Health;
using TicketFlow.Api.Services;

var builder = WebApplication.CreateBuilder(args);

// Lesson 05 baseline carried forward: graceful SIGTERM connection draining
builder.Services.Configure<HostOptions>(options =>
{
    options.ShutdownTimeout = TimeSpan.FromSeconds(25);
});

builder.Services.AddSingleton<IEventCatalogService, EventCatalogService>();
builder.Services.AddSingleton<ReadinessHealthCheck>();
builder.Services.AddHealthChecks()
    .AddCheck("liveness", () => HealthCheckResult.Healthy("Process is alive."), tags: ["live"])
    .AddCheck<ReadinessHealthCheck>("readiness", tags: ["ready"]);

var app = builder.Build();

var startedAtUtc = DateTimeOffset.UtcNow;
var appVersion = app.Configuration["APP_VERSION"] ?? "v1.0.0-local";
var slotName = (app.Configuration["SLOT_NAME"] ?? "blue").ToLowerInvariant();
var appEnv = app.Configuration["APP_ENV"] ?? app.Environment.EnvironmentName;
var hostname = Environment.MachineName;

static Task WriteHealthJson(HttpContext ctx, HealthReport report, string slot, string version)
{
    ctx.Response.ContentType = "application/json";
    var payload = new
    {
        status = report.Status.ToString(),
        slot,
        version,
        checkedAtUtc = DateTimeOffset.UtcNow,
        checks = report.Entries.ToDictionary(
            kvp => kvp.Key,
            kvp => new { status = kvp.Value.Status.ToString(), description = kvp.Value.Description })
    };
    return ctx.Response.WriteAsync(JsonSerializer.Serialize(payload));
}

// Separate Liveness (/health/live) vs Readiness (/health/ready)
app.MapHealthChecks("/health/live", new HealthCheckOptions
{
    Predicate = check => check.Tags.Contains("live"),
    ResponseWriter = (ctx, report) => WriteHealthJson(ctx, report, slotName, appVersion)
});

app.MapHealthChecks("/health/ready", new HealthCheckOptions
{
    Predicate = check => check.Tags.Contains("ready"),
    ResponseWriter = (ctx, report) => WriteHealthJson(ctx, report, slotName, appVersion)
});

app.MapGet("/api/version", () => Results.Ok(new
{
    service = "TicketFlow.Api",
    version = appVersion,
    slot = slotName,
    environment = appEnv,
    hostname,
    startedAtUtc
}));

app.MapGet("/api/events", (IEventCatalogService catalog) => Results.Ok(new
{
    version = appVersion,
    slot = slotName,
    environment = appEnv,
    events = catalog.GetEvents()
}));

// Simulated in-flight checkout request for testing zero-dropped-request cutover under load
app.MapGet("/api/checkout", async (int? delayMs, CancellationToken ct) =>
{
    var boundedDelay = Math.Clamp(delayMs ?? 300, 0, 5000);
    var sw = Stopwatch.StartNew();
    await Task.Delay(boundedDelay, ct);
    sw.Stop();
    return Results.Ok(new
    {
        status = "Confirmed",
        slot = slotName,
        version = appVersion,
        durationMs = sw.ElapsedMilliseconds,
        processedAtUtc = DateTimeOffset.UtcNow
    });
});

app.MapGet("/metrics", () =>
{
    using var proc = Process.GetCurrentProcess();
    return Results.Ok(new
    {
        slot = slotName,
        version = appVersion,
        workingSetMb = Math.Round(proc.WorkingSet64 / 1024d / 1024d, 2),
        uptimeSeconds = Math.Round((DateTimeOffset.UtcNow - startedAtUtc).TotalSeconds, 1)
    });
});

app.Run();
