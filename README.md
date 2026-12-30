# GHA-CD-L06-BlueGreenVPSLab

Independent Starter Project for **Lesson 06 – Zero-Downtime Blue-Green (Red-Green) Deployments on Production VPS** from the *Continuous Delivery & Release Engineering Dual-VPS Master Curriculum*.

## What Already Works in This Starter
- **TicketFlow.Api (`.NET 10`)**: `/api/version`, `/api/events`, `/api/checkout` (graceful shutdown enabled), `/health/live`, `/health/ready` (supports `SIMULATE_UNHEALTHY=true`), `/metrics`, and xUnit baseline tests.
- **ticketflow-web (`Angular 19` Standalone SPA)**: Build-once container reading runtime `/assets/config.json` + rendering `BLUE` / `GREEN` slot badge & events.
- **TicketFlow.E2E (`Playwright`)**: Ready to verify Staging or Production Inactive Slot via `X-Preview-Token` & `X-Target-Slot` headers + Markdown summary generator.
- **CI Baseline (`.github/workflows/ci-baseline.yml`)**: Runs tests, builds immutable GHCR images (`@sha256`), and publishes GitHub Release with `release-manifest.json` + `docker-compose.slot.yml`.
- **Nginx & Docker Dual-Slot Infrastructure (`deploy/`)**: `upstream-blue.conf`, `upstream-green.conf`, `ticketflow-prod.conf`, `docker-compose.slot.yml`, `bootstrap-prod-vps.sh`, and `load-probe.sh` / `load-probe.ps1`.

## What You Will Engineer (TODOs)
1. `deploy/scripts/detect-slots.sh` — Deterministic active/target slot discovery.
2. `deploy/scripts/deploy-inactive-slot.sh` — Deploy into inactive slot only + bounded readiness polling + warm-up.
3. `deploy/scripts/switch-traffic.sh` — Pre-switch health check + atomic `ln -sfn` + `nginx -t` rollback trap + `nginx reload` + audit log (retaining Warm Standby!).
4. `.github/workflows/cd-bluegreen.yml` — End-to-end Staging → Inactive Prod Deploy → Preview Playwright Verify → Approval-Gated Cutover.
5. `.github/workflows/rollback-switchback.yml` — 1-second instant switchback workflow with standby health guard.

See `PREREQUISITES.md` and `LAB-GUIDE.md` to start.
