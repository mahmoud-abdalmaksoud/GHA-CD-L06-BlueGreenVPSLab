#!/usr/bin/env bash
# ==============================================================================
# STUDENT TODO (Milestone 2): Deploy Release into Inactive Slot + Health + Warm-Up
# ==============================================================================
# Expected environment variables:
#   TARGET_SLOT      (blue | green)
#   TARGET_API_PORT  (5001 | 5002)
#   TARGET_WEB_PORT  (5101 | 5102)
#   APP_VERSION      (e.g. v2.0.0)
#   API_IMAGE_REF    (ghcr.io/.../ticketflow-api@sha256:...)
#   WEB_IMAGE_REF    (ghcr.io/.../ticketflow-web@sha256:...)
#   COMPOSE_FILE     (path to docker-compose.slot.yml)
#
# Requirements:
# 1. Generate runtime Angular config.json inside /opt/ticketflow/config/${TARGET_SLOT}/config.json
#    (never rebuild Angular!).
# 2. Pull immutable images and start ONLY the inactive slot using:
#      COMPOSE_PROJECT_NAME="ticketflow-${TARGET_SLOT}" docker compose -f ... up -d --remove-orphans
#    so the ACTIVE slot is 100% untouched!
# 3. Run BOUNDED readiness polling (e.g., max 30 attempts x 2s, curl -fsS --max-time 5)
#    against http://127.0.0.1:${TARGET_API_PORT}/health/ready checking .status == "Healthy".
#    (Remember: NEVER use an infinite `while true` loop!)
# 4. Run 5 warm-up requests against http://127.0.0.1:${TARGET_API_PORT}/api/events.
# ==============================================================================
set -euo pipefail

# TODO: Implement inactive-slot deployment, bounded health polling, and warm-up here
echo "ERROR: deploy-inactive-slot.sh is not implemented yet. Complete Milestone 2!" >&2
exit 1
