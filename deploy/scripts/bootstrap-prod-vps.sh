#!/usr/bin/env bash
# Run ONCE on Production VPS (with sudo) to prepare Blue-Green directories, Nginx symlink, and preview map.
set -euo pipefail

DEPLOY_USER="${1:-deployer}"
PREVIEW_TOKEN="${2:-}"

if [[ -z "$PREVIEW_TOKEN" ]]; then
  echo "Usage: sudo ./bootstrap-prod-vps.sh <deploy_user> <preview_token>" >&2
  exit 1
fi

mkdir -p /opt/ticketflow/{releases,logs,config/blue,config/green}
mkdir -p /etc/nginx/ticketflow

cp deploy/nginx/upstream-blue.conf /etc/nginx/ticketflow/upstream-blue.conf
cp deploy/nginx/upstream-green.conf /etc/nginx/ticketflow/upstream-green.conf
ln -sfn /etc/nginx/ticketflow/upstream-blue.conf /etc/nginx/ticketflow/active-upstream.conf

cat <<EOF > /etc/nginx/ticketflow/preview-token.map
map \$http_x_preview_token \$preview_authorized {
    default 0;
    "${PREVIEW_TOKEN}" 1;
}
EOF
chmod 640 /etc/nginx/ticketflow/preview-token.map
chown root:www-data /etc/nginx/ticketflow/preview-token.map

cp deploy/nginx/ticketflow-prod.conf /etc/nginx/sites-available/ticketflow
ln -sfn /etc/nginx/sites-available/ticketflow /etc/nginx/sites-enabled/ticketflow
rm -f /etc/nginx/sites-enabled/default

chown -R "${DEPLOY_USER}:${DEPLOY_USER}" /opt/ticketflow
# Allow deploy user to update ONLY the active-upstream symlink inside /etc/nginx/ticketflow
chown "${DEPLOY_USER}:${DEPLOY_USER}" /etc/nginx/ticketflow /etc/nginx/ticketflow/active-upstream.conf

cat <<EOF > /etc/sudoers.d/ticketflow-deployer
${DEPLOY_USER} ALL=(root) NOPASSWD: /usr/sbin/nginx -t, /usr/bin/systemctl reload nginx
EOF
chmod 440 /etc/sudoers.d/ticketflow-deployer
visudo -cf /etc/sudoers.d/ticketflow-deployer

nginx -t && systemctl reload nginx
echo "Production VPS bootstrapped. Active slot initialized to: BLUE"
