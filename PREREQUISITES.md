# Prerequisites — Lesson 06 (Blue-Green on Production VPS)

## Local Workstation
- `.NET 10 SDK`, `Node.js` (20/22/24), `Docker Desktop`, `Git`, `GitHub CLI (gh)`.

## GitHub Repository (Public Disposable Repo on GitHub Free)
Create a **Public** repo (e.g. `GHA-CD-L06-BlueGreenVPSLab`) so GitHub Environments Protection Rules (Required Reviewers) work for free.

### Required GitHub Environments & Variables/Secrets
Create these environments under **Settings → Environments**:
1. **`staging`** (no manual approval):
   - Variables: `VPS_HOST`, `VPS_USER`, `APP_PUBLIC_URL`
   - Secrets: `VPS_SSH_KEY`, `VPS_KNOWN_HOSTS`
2. **`production-preview`** (optional — no manual approval, restricted to `main` / `v*.*.*`, used to deploy & Playwright-verify the Inactive Slot safely before cutover):
   - Variables: `VPS_HOST`, `VPS_USER`, `APP_PUBLIC_URL`
   - Secrets: `VPS_SSH_KEY`, `VPS_KNOWN_HOSTS`, `PREVIEW_TOKEN`
3. **`production`** (**Required Reviewers = enabled!**, Deployment tag rule `v*.*.*` or `main` for `workflow_dispatch`):
   - Variables: `VPS_HOST`, `VPS_USER`, `APP_PUBLIC_URL`
   - Secrets: `VPS_SSH_KEY`, `VPS_KNOWN_HOSTS`, `PREVIEW_TOKEN`

> **Security Rule:** NEVER commit `VPS_SSH_KEY`, `PREVIEW_TOKEN`, or private production IPs to Git. Keep `staging` and `production` SSH keys completely separate!

## Production VPS (Ubuntu 22.04/24.04)
- RAM ≥ 2 GB (4 GB recommended for dual slots), Docker Engine + Docker Compose v2, Nginx, `jq`, `curl`.
- Non-root deploy user (`deployer`) in `docker` group.
- Firewall (`ufw`): allow ONLY ports `22`, `80`, `443` (slots `5001/5002/5101/5102` bind strictly to `127.0.0.1`).
