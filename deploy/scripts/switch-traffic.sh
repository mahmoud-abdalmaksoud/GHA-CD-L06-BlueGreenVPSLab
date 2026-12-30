#!/usr/bin/env bash
# Atomic Nginx Cutover & Safe Switchback with Pre-Check and Rollback Trap
# Usage: ./switch-traffic.sh <TARGET_SLOT> <APP_VERSION> <ACTION_LABEL>
set -euo pipefail

TARGET_SLOT="${1:-}"
APP_VERSION="${2:-unknown}"
ACTION_LABEL="${3:-cutover}"

SYMLINK_PATH="/etc/nginx/ticketflow/active-upstream.conf"
TARGET_UPSTREAM="/etc/nginx/ticketflow/upstream-${TARGET_SLOT}.conf"
AUDIT_LOG="/opt/ticketflow/logs/deployments.log"

if [[ "$TARGET_SLOT" != "blue" && "$TARGET_SLOT" != "green" ]]; then
  echo "ERROR: Invalid TARGET_SLOT '${TARGET_SLOT}'. Usage: ./switch-traffic.sh <blue|green> <version> <cutover|switchback>" >&2
  exit 1
fi

if [[ ! -f "$TARGET_UPSTREAM" ]]; then
  echo "ERROR: Upstream config '${TARGET_UPSTREAM}' does not exist." >&2
  exit 1
fi

if [[ "$TARGET_SLOT" == "blue" ]]; then
  TARGET_API_PORT=5001
else
  TARGET_API_PORT=5002
fi

echo "==> [1/6] Pre-check target slot '${TARGET_SLOT}' readiness (127.0.0.1:${TARGET_API_PORT}/health/ready)"
READY_RESP="$(curl -fsS --max-time 5 "http://127.0.0.1:${TARGET_API_PORT}/health/ready" 2>/dev/null || true)"
READY_STATUS="$(echo "$READY_RESP" | jq -r '.status // empty' 2>/dev/null || true)"
if [[ "$READY_STATUS" != "Healthy" ]]; then
  echo "ERROR: Target slot '${TARGET_SLOT}' is NOT Healthy (status='${READY_STATUS:-unreachable}'). Refusing to switch traffic!" >&2
  exit 1
fi
echo "Pre-check OK: slot '${TARGET_SLOT}' is Healthy."

echo "==> [2/6] Recording current active upstream symlink"
PREVIOUS_TARGET="$(readlink -f "$SYMLINK_PATH")"
case "$PREVIOUS_TARGET" in
  */upstream-blue.conf)  PREVIOUS_SLOT="blue" ;;
  */upstream-green.conf) PREVIOUS_SLOT="green" ;;
  *)                     PREVIOUS_SLOT="unknown" ;;
esac
echo "Previous target: ${PREVIOUS_SLOT} (${PREVIOUS_TARGET})"

echo "==> [3/6] Atomically relinking ${SYMLINK_PATH} -> ${TARGET_UPSTREAM}"
ln -sfn "$TARGET_UPSTREAM" "$SYMLINK_PATH"

echo "==> [4/6] Validating Nginx configuration (with automatic rollback trap)"
if ! sudo nginx -t; then
  echo "ERROR: nginx -t FAILED! Immediately restoring symlink to ${PREVIOUS_TARGET}..." >&2
  ln -sfn "$PREVIOUS_TARGET" "$SYMLINK_PATH"
  exit 1
fi

echo "==> [5/6] Gracefully reloading Nginx (zero-downtime worker swap)"
sudo systemctl reload nginx

echo "==> [6/6] Post-switch live smoke check against http://127.0.0.1/api/version"
LIVE_SLOT=""
LIVE_VERSION=""
for attempt in 1 2 3 4 5; do
  LIVE_RESP="$(curl -fsS --max-time 5 http://127.0.0.1/api/version 2>/dev/null || true)"
  LIVE_SLOT="$(echo "$LIVE_RESP" | jq -r '.slot // empty' 2>/dev/null || true)"
  LIVE_VERSION="$(echo "$LIVE_RESP" | jq -r '.version // empty' 2>/dev/null || true)"
  if [[ "$LIVE_SLOT" == "$TARGET_SLOT" ]]; then
    break
  fi
  sleep 1
done

if [[ "$LIVE_SLOT" != "$TARGET_SLOT" ]]; then
  echo "ERROR: Post-switch check failed! Expected slot='${TARGET_SLOT}', got slot='${LIVE_SLOT:-empty}'." >&2
  exit 1
fi

mkdir -p "$(dirname "$AUDIT_LOG")"
TIMESTAMP="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "${TIMESTAMP} | ${ACTION_LABEL} | ${APP_VERSION} | ${PREVIOUS_SLOT} -> ${TARGET_SLOT} | live_version=${LIVE_VERSION}" | tee -a "$AUDIT_LOG"

echo "==> Traffic successfully switched (${ACTION_LABEL}): ${PREVIOUS_SLOT} -> ${TARGET_SLOT} (live: ${LIVE_SLOT}:${LIVE_VERSION})."
echo "==> Old slot '${PREVIOUS_SLOT}' left running as Warm Standby for instant switchback."
