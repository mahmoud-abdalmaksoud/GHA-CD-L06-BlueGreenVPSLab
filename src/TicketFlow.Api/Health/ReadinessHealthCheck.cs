using Microsoft.Extensions.Diagnostics.HealthChecks;

namespace TicketFlow.Api.Health;

public sealed class ReadinessHealthCheck : IHealthCheck
{
    private readonly DateTimeOffset _readyAfterUtc;
    private readonly bool _simulateUnhealthy;

    public ReadinessHealthCheck(IConfiguration configuration)
    {
        var delaySeconds = int.TryParse(configuration["SIMULATE_STARTUP_DELAY_SECONDS"], out var d) ? Math.Max(0, d) : 0;
        _readyAfterUtc = DateTimeOffset.UtcNow.AddSeconds(delaySeconds);
        _simulateUnhealthy = string.Equals(configuration["SIMULATE_UNHEALTHY"], "true", StringComparison.OrdinalIgnoreCase);
    }

    public Task<HealthCheckResult> CheckHealthAsync(
        HealthCheckContext context,
        CancellationToken cancellationToken = default)
    {
        if (_simulateUnhealthy)
        {
            return Task.FromResult(HealthCheckResult.Unhealthy("Simulated dependency failure (SIMULATE_UNHEALTHY=true)."));
        }

        if (DateTimeOffset.UtcNow < _readyAfterUtc)
        {
            return Task.FromResult(HealthCheckResult.Unhealthy("Application is still warming up."));
        }

        return Task.FromResult(HealthCheckResult.Healthy("TicketFlow API is ready to receive traffic."));
    }
}
