#!/usr/bin/env bash
# Deterministic Active/Inactive Slot Discovery from Nginx Symlink (Single Source of Truth)
set -euo pipefail

SYMLINK_PATH="/etc/nginx/ticketflow/active-upstream.conf"

if [[ ! -L "$SYMLINK_PATH" && ! -e "$SYMLINK_PATH" ]]; then
  echo "ERROR: Active upstream symlink not found at ${SYMLINK_PATH}." >&2
  exit 1
fi

CURRENT="$(readlink -f "$SYMLINK_PATH")"

case "$CURRENT" in
  */upstream-blue.conf)
    echo "active_slot=blue"
    echo "target_slot=green"
    echo "target_api_port=5002"
    echo "target_web_port=5102"
    ;;
  */upstream-green.conf)
    echo "active_slot=green"
    echo "target_slot=blue"
    echo "target_api_port=5001"
    echo "target_web_port=5101"
    ;;
  *)
    echo "ERROR: Unexpected active upstream target '${CURRENT}' from ${SYMLINK_PATH}. Refusing to guess." >&2
    exit 1
    ;;
esac
