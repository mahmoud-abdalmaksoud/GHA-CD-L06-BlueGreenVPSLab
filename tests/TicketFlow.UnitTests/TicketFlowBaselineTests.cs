using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using TicketFlow.Api.Health;
using TicketFlow.Api.Services;
using Xunit;

namespace TicketFlow.UnitTests;

public sealed class TicketFlowBaselineTests
{
    [Fact]
    public void EventCatalog_ReturnsInitialEvents()
    {
        var service = new EventCatalogService();
        var events = service.GetEvents();

        Assert.NotEmpty(events);
        Assert.Equal(3, events.Count);
        Assert.NotNull(service.GetById(1));
    }

    [Fact]
    public async Task ReadinessCheck_ReturnsHealthy_ByDefault()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection().Build();
        var check = new ReadinessHealthCheck(config);

        var result = await check.CheckHealthAsync(new HealthCheckContext());

        Assert.Equal(HealthStatus.Healthy, result.Status);
    }

    [Fact]
    public async Task ReadinessCheck_ReturnsUnhealthy_WhenSimulated()
    {
        var config = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?> { ["SIMULATE_UNHEALTHY"] = "true" })
            .Build();
        var check = new ReadinessHealthCheck(config);

        var result = await check.CheckHealthAsync(new HealthCheckContext());

        Assert.Equal(HealthStatus.Unhealthy, result.Status);
    }
}
