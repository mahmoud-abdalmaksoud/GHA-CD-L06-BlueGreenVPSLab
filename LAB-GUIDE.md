# Lab Guide — Lesson 06: Blue-Green (Red-Green) Deployments on Production VPS

## Phase 0 — Establish Baseline
1. Run unit tests locally:
   ```powershell
   dotnet test tests/TicketFlow.UnitTests/TicketFlow.UnitTests.csproj
   ```
2. Optional local container smoke test:
   ```powershell
   docker compose -f deploy/docker-compose.local.yml up --build
   # Visit http://localhost:8080 and http://localhost:8080/api/version
   ```
3. Push to a disposable **Public** GitHub repository and configure GitHub Environments per `PREREQUISITES.md`.
4. Bootstrap Production VPS once:
   ```bash
   sudo ./deploy/scripts/bootstrap-prod-vps.sh deployer "<YOUR_STRONG_PREVIEW_TOKEN>"
   ```
5. Tag and push `v1.0.0` (or run `ci-baseline.yml` manually) to publish the first immutable Release on GitHub, and start `v1.0.0` on Slot `blue` as your live Production baseline.

## Milestones
- **Milestone 1:** Verify Production VPS Blue-Green Nginx topology (`active-upstream.conf -> upstream-blue.conf`) with `v1.0.0` live on `blue`.
- **Milestone 2:** Implement `detect-slots.sh`, `deploy-inactive-slot.sh`, and the Staging + Inactive Deploy + Playwright Preview jobs in `cd-bluegreen.yml`. Deploy `v2.0.0` to `green` and prove `blue` is untouched while Playwright verifies `green`.
- **Milestone 3:** Implement `switch-traffic.sh`, `cutover-prod`, and `rollback-switchback.yml`. Run `load-probe.ps1` / `load-probe.sh` during Cutover (`blue -> green`) and Switchback (`green -> blue`) and prove **0% dropped requests**.

## Experiments & Controlled Failures (Guided by AI Tutor)
- `EXP-L06-01`: Downtime comparison (In-place recreate vs Blue-Green under live load).
- `EXP-L06-02`: Measure MTTR during 1-second Switchback.
- `FAIL-L06-01`: Broken `v2.1.0` (`SIMULATE_UNHEALTHY=true`) blocked in Inactive Slot (0% user impact).
- `FAIL-L06-02`: Broken Nginx upstream syntax caught by `nginx -t` rollback trap.
- `FAIL-L06-03`: Switchback attempt when Standby Slot is stopped (must fail safely!).
