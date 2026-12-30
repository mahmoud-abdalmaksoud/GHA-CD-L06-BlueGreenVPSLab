#!/usr/bin/env bash
# Continuous load probe to verify 0% dropped requests across Blue-Green Cutover & Switchback.
# Usage: ./load-probe.sh http://<PROD_IP> 60
set -euo pipefail

BASE_URL="${1:?Usage: ./load-probe.sh <BASE_URL> [DURATION_SECONDS]}"
DURATION="${2:-60}"
END_TIME=$(( $(date +%s) + DURATION ))

TOTAL=0
SUCCESS=0
ERRORS=0
LAST_KEY=""

echo "Probing ${BASE_URL}/api/checkout?delayMs=250 for ${DURATION}s..."
while [[ $(date +%s) -lt $END_TIME ]]; do
  TOTAL=$((TOTAL + 1))
  BODY=$(curl -sS --max-time 5 -w "\n%{http_code}" "${BASE_URL}/api/checkout?delayMs=250" 2>/dev/null || echo -e "\n000")
  CODE=$(echo "$BODY" | tail -n1)
  JSON=$(echo "$BODY" | sed '$d')

  if [[ "$CODE" == "200" ]]; then
    SUCCESS=$((SUCCESS + 1))
    SLOT=$(echo "$JSON" | jq -r '.slot // "unknown"' 2>/dev/null || echo "unknown")
    VER=$(echo "$JSON" | jq -r '.version // "unknown"' 2>/dev/null || echo "unknown")
    KEY="${SLOT}:${VER}"
    if [[ "$KEY" != "$LAST_KEY" ]]; then
      echo "[$(date -u +%H:%M:%S)] TRAFFIC TRANSITION -> slot=${SLOT} version=${VER} (req #${TOTAL})"
      LAST_KEY="$KEY"
    fi
  else
    ERRORS=$((ERRORS + 1))
    echo "[$(date -u +%H:%M:%S)] ERROR http_code=${CODE} (req #${TOTAL})"
  fi
  sleep 0.2
done

echo "=========================================="
echo "Load Probe Complete: Total=${TOTAL} | Success=${SUCCESS} | Errors=${ERRORS}"
echo "=========================================="
[[ "$ERRORS" -eq 0 ]]
