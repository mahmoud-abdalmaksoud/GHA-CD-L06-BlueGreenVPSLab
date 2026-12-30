#!/usr/bin/env bash
# ==============================================================================
# STUDENT TODO (Milestone 2): Detect Active Slot & Determine Inactive Target Slot
# ==============================================================================
# Requirements:
# 1. Inspect the Nginx symlink: /etc/nginx/ticketflow/active-upstream.conf
#    using `readlink -f`.
# 2. If it points to upstream-blue.conf:
#      ACTIVE_SLOT=blue, TARGET_SLOT=green, TARGET_API_PORT=5002, TARGET_WEB_PORT=5102
#    Else if it points to upstream-green.conf:
#      ACTIVE_SLOT=green, TARGET_SLOT=blue, TARGET_API_PORT=5001, TARGET_WEB_PORT=5101
#    Else:
#      Print clear error to stderr and exit 1 (never guess!).
# 3. Print key=value pairs to stdout so the GitHub Actions workflow can capture them
#    into $GITHUB_OUTPUT.
# ==============================================================================
set -euo pipefail

SYMLINK_PATH="/etc/nginx/ticketflow/active-upstream.conf"

# TODO: Implement deterministic slot detection here
echo "ERROR: detect-slots.sh is not implemented yet. Complete Milestone 2!" >&2
exit 1
