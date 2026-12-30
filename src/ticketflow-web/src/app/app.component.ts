import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { HttpClient } from '@angular/common/http';

interface RuntimeConfig {
  environmentLabel: string;
  slotBadge: string;
  bannerText: string;
}

interface VersionResponse {
  service: string;
  version: string;
  slot: string;
  environment: string;
  hostname: string;
}

interface TicketEvent {
  id: number;
  title: string;
  category: string;
  venue: string;
  priceUsd: number;
  availableSeats: number;
}

interface EventsResponse {
  version: string;
  slot: string;
  events: TicketEvent[];
}

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule],
  template: `
    <main style="max-width: 900px; margin: 2rem auto; padding: 1.5rem;">
      <header style="display:flex; justify-content:space-between; align-items:center; border-bottom:1px solid #334155; padding-bottom:1rem;">
        <div>
          <h1 style="margin:0;">{{ config?.bannerText || 'TicketFlow' }}</h1>
          <p style="margin:0.25rem 0 0; color:#94a3b8;">
            Environment: <strong data-testid="env-label">{{ config?.environmentLabel || versionInfo?.environment || 'loading...' }}</strong>
            | Version: <strong data-testid="app-version">{{ versionInfo?.version || 'loading...' }}</strong>
          </p>
        </div>
        <span
          data-testid="slot-badge"
          [style.background]="activeSlot === 'green' ? '#16a34a' : activeSlot === 'blue' ? '#2563eb' : '#d97706'"
          style="padding:0.5rem 1rem; border-radius:999px; font-weight:700; text-transform:uppercase; color:#fff;">
          SLOT: {{ activeSlot }}
        </span>
      </header>

      <section style="margin-top:1.5rem;">
        <h2>Upcoming Events</h2>
        @if (error) {
          <div data-testid="error-banner" style="padding:1rem; background:#7f1d1d; border-radius:8px;">{{ error }}</div>
        } @else {
          <div style="display:grid; gap:1rem;">
            @for (ev of events; track ev.id) {
              <article data-testid="event-card" style="padding:1rem; background:#1e293b; border-radius:10px; border:1px solid #334155;">
                <h3 style="margin:0 0 0.5rem;">{{ ev.title }}</h3>
                <p style="margin:0; color:#cbd5e1;">{{ ev.category }} • {{ ev.venue }} • \${{ ev.priceUsd }} • Seats: {{ ev.availableSeats }}</p>
              </article>
            }
          </div>
        }
      </section>
    </main>
  `
})
export class AppComponent implements OnInit {
  private readonly http = inject(HttpClient);
  config: RuntimeConfig | null = null;
  versionInfo: VersionResponse | null = null;
  events: TicketEvent[] = [];
  error = '';

  get activeSlot(): string {
    return (this.versionInfo?.slot || this.config?.slotBadge || 'unknown').toLowerCase();
  }

  ngOnInit(): void {
    // Build-once runtime config fetched at browser startup (never hardcoded at build time!)
    this.http.get<RuntimeConfig>('/assets/config.json').subscribe({
      next: cfg => (this.config = cfg),
      error: () => {}
    });

    this.http.get<VersionResponse>('/api/version').subscribe({
      next: v => (this.versionInfo = v),
      error: err => (this.error = `Failed to load /api/version: ${err.message}`)
    });

    this.http.get<EventsResponse>('/api/events').subscribe({
      next: res => (this.events = res.events),
      error: err => (this.error = `Failed to load /api/events: ${err.message}`)
    });
  }
}
