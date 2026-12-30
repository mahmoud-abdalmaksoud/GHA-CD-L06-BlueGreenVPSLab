# Troubleshooting Guide — Lesson 06

## Quick Inspection Commands on Production VPS
- Check active Nginx symlink:
  `readlink -f /etc/nginx/ticketflow/active-upstream.conf`
- Validate Nginx syntax without reloading:
  `sudo nginx -t`
- Inspect both Blue & Green compose stacks independently:
  `docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"`
- Check API health directly on each slot (bypassing Nginx):
  `curl -i http://127.0.0.1:5001/health/ready` (blue)
  `curl -i http://127.0.0.1:5002/health/ready` (green)
- Verify Preview Header routing through Nginx:
  `curl -H "X-Preview-Token: <TOKEN>" -H "X-Target-Slot: green" http://127.0.0.1/api/version`
- Check sudoers permissions for deploy user:
  `sudo -l`
- Tail Nginx error logs:
  `sudo tail -n 50 /var/log/nginx/error.log`
