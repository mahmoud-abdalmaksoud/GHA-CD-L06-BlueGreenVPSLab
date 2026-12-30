#!/usr/bin/env bash
# ==============================================================================
# STUDENT TODO (Milestone 3): Atomic Nginx Cutover & Safe Switchback Script
# ==============================================================================
# Usage: ./switch-traffic.sh <TARGET_SLOT> <APP_VERSION> <ACTION_LABEL>
#   TARGET_SLOT  : blue | green
#   APP_VERSION  : e.g. v2.0.0 (or "rollback")
#   ACTION_LABEL : cutover | switchback
#
# Requirements:
# 1. Validate TARGET_SLOT is either "blue" or "green".
# 2. BEFORE touching Nginx, verify that TARGET_SLOT is currently Healthy on
#    http://127.0.0.1:<TARGET_API_PORT>/health/ready (prevents switching to a dead standby slot!).
# 3. Record PREVIOUS_TARGET=$(readlink -f /etc/nginx/ticketflow/active-upstream.conf).
# 4. Atomically switch symlink:
#      ln -sfn "/etc/nginx/ticketflow/upstream-${TARGET_SLOT}.conf" /etc/nginx/ticketflow/active-upstream.conf
# 5. Validate with `sudo nginx -t`. If validation FAILS:
#      Restore symlink to $PREVIOUS_TARGET immediately and exit 1!
# 6. Execute `sudo systemctl reload nginx` (graceful zero-downtime reload).
# 7. Run post-switch smoke check against http://127.0.0.1/api/version confirming slot == TARGET_SLOT.
# 8. Append audit entry to /opt/ticketflow/logs/deployments.log.
# 9. IMPORTANT: Do NOT stop/delete the old slot immediately — keep it running as Warm Standby!
# ==============================================================================
set -euo pipefail

# TODO: Implement atomic Nginx traffic switch with pre-check and safety rollback trap
echo "ERROR: switch-traffic.sh is not implemented yet. Complete Milestone 3!" >&2
exit 1
