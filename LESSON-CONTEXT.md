# Lesson Context — L06

- **Course:** Continuous Delivery & Release Engineering on Dual-VPS Infrastructure (v1.0)
- **Lesson:** Lesson 06 – Zero-Downtime Blue-Green (Red-Green) Deployments on Production VPS
- **Primary Sources:**
  - *GitHub Actions in Action* (2024): §9.3.7 Red–green deployments (pp. 185–189, Fig. 9.5, Listing 9.10 — VPS-adapted)
  - *Continuous Delivery* (2010): Ch. 10 Blue-Green Deployments (pp. 261–262, Fig. 10.2) & Rolling Back (p. 260)
- **Assumed Prerequisites (not yet verified unless handoff supplied):** Lessons 01–05 (Release-driven CD, Health/Playwright verification, GitHub Environments & Approvals, Hardened SSH/Symlinks, Graceful `SIGTERM` draining).
- **Definition of Done:** Two full bidirectional Blue-Green cycles (`blue -> green -> blue`) with `0% errors` under live load, Pre-Cutover Playwright verification via Preview headers, Instant Switchback + Standby Health Guard, Controlled Failures diagnosed, and ≥ 85% Final Assessment.
