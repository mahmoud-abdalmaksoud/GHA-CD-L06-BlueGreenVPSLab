namespace TicketFlow.Api.Services;

public sealed record TicketEvent(
    int Id,
    string Title,
    string Category,
    string Venue,
    decimal PriceUsd,
    int AvailableSeats);

public interface IEventCatalogService
{
    IReadOnlyList<TicketEvent> GetEvents();
    TicketEvent? GetById(int id);
}

public sealed class EventCatalogService : IEventCatalogService
{
    private static readonly IReadOnlyList<TicketEvent> Events =
    [
        new(1, "DevOps & Continuous Delivery Summit", "Tech", "Cairo Tech Arena", 120.00m, 42),
        new(2, "Zero-Downtime Architecture Live Workshop", "Engineering", "Alexandria Hall", 85.00m, 18),
        new(3, "Symphony Under the Stars", "Concerts", "Opera Open Theater", 65.00m, 95)
    ];

    public IReadOnlyList<TicketEvent> GetEvents() => Events;

    public TicketEvent? GetById(int id) => Events.FirstOrDefault(e => e.Id == id);
}
