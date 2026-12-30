#!/usr/bin/env bash
# Deploy immutable release into the INACTIVE slot only, run bounded readiness polling, and warm up.
set -euo pipefail

: "${TARGET_SLOT:?TARGET_SLOT is required (blue|green)}"
: "${TARGET_API_PORT:?TARGET_API_PORT is required (5001|5002)}"
: "${TARGET_WEB_PORT:?TARGET_WEB_PORT is required (5101|5102)}"
: "${APP_VERSION:?APP_VERSION is required}"
: "${API_IMAGE_REF:?API_IMAGE_REF with @sha256 digest is required}"
: "${WEB_IMAGE_REF:?WEB_IMAGE_REF with @sha256 digest is required}"
: "${COMPOSE_FILE:?COMPOSE_FILE path is required}"

if [[ "$TARGET_SLOT" != "blue" && "$TARGET_SLOT" != "green" ]]; then
  echo "ERROR: Invalid TARGET_SLOT '${TARGET_SLOT}'. Expected 'blue' or 'green'." >&2
  exit 1
fi

MAX_ATTEMPTS="${MAX_ATTEMPTS:-30}"
SLEEP_SECONDS="${SLEEP_SECONDS:-2}"
UPPER_SLOT="$(echo "$TARGET_SLOT" | tr '[:lower:]' '[:upper:]')"
CONFIG_DIR="/opt/ticketflow/config/${TARGET_SLOT}"

echo "==> Preparing runtime Angular config.json for slot '${TARGET_SLOT}' (${APP_VERSION})"
mkdir -p "$CONFIG_DIR"
chmod 0755 /opt/ticketflow/config "$CONFIG_DIR"
cat <<EOF > "${CONFIG_DIR}/config.json"
{
  "environmentLabel": "PRODUCTION",
  "slotBadge": "${TARGET_SLOT}",
  "bannerText": "TicketFlow — Production (Slot: ${UPPER_SLOT})"
}
EOF
chmod 0644 "${CONFIG_DIR}/config.json"

echo "==> Pulling immutable images & starting isolated project ticketflow-${TARGET_SLOT}"
export COMPOSE_PROJECT_NAME="ticketflow-${TARGET_SLOT}"
export APP_ENV="Production"
export SLOT_NAME="${TARGET_SLOT}"
export APP_VERSION
export API_IMAGE_REF
export WEB_IMAGE_REF
export API_PORT="${TARGET_API_PORT}"
export WEB_PORT="${TARGET_WEB_PORT}"
export CONFIG_DIR
export SIMULATE_UNHEALTHY="${SIMULATE_UNHEALTHY:-false}"
export SIMULATE_STARTUP_DELAY_SECONDS="${SIMULATE_STARTUP_DELAY_SECONDS:-0}"

docker compose -f "${COMPOSE_FILE}" pull
docker compose -f "${COMPOSE_FILE}" up -d --remove-orphans

echo "==> Bounded readiness polling on http://127.0.0.1:${TARGET_API_PORT}/health/ready (max ${MAX_ATTEMPTS} x ${SLEEP_SECONDS}s)"
READY_URL="http://127.0.0.1:${TARGET_API_PORT}/health/ready"
IS_READY=false

for ((i = 1; i <= MAX_ATTEMPTS; i++)); do
  RESPONSE="$(curl -fsS --max-time 5 "$READY_URL" 2>/dev/null || true)"
  STATUS="$(echo "$RESPONSE" | jq -r '.status // empty' 2>/dev/null || true)"
  if [[ "$STATUS" == "Healthy" ]]; then
    echo "Slot '${TARGET_SLOT}' is Healthy on attempt ${i}/${MAX_ATTEMPTS}."
    IS_READY=true
    break
  fi
  echo "Attempt ${i}/${MAX_ATTEMPTS}: not ready yet (status='${STATUS:-unreachable}')."
  sleep "$SLEEP_SECONDS"
done

if [[ "$IS_READY" != "true" ]]; then
  echo "ERROR: Slot '${TARGET_SLOT}' failed readiness check after ${MAX_ATTEMPTS} attempts." >&2
  docker compose -f "${COMPOSE_FILE}" ps >&2 || true
  docker compose -f "${COMPOSE_FILE}" logs --tail=50 api >&2 || true
  exit 1
fi

echo "==> Running 5 warm-up requests against http://127.0.0.1:${TARGET_API_PORT}/api/events"
for ((w = 1; w <= 5; w++)); do
  curl -fsS --max-time 5 "http://127.0.0.1:${TARGET_API_PORT}/api/events" >/dev/null
  echo "Warm-up ${w}/5 OK"
done

echo "==> Inactive slot '${TARGET_SLOT}' deployed and warmed up for ${APP_VERSION}."
