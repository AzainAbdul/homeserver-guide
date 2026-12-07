#!/bin/bash
# Nightly backup of Nginx Proxy Manager and Vaultwarden.
# Install: sudo cp backup-homeserver.sh /usr/local/bin/ && sudo chmod 700 /usr/local/bin/backup-homeserver.sh
# Schedule (sudo crontab -e):  0 3 * * * /usr/local/bin/backup-homeserver.sh
set -euo pipefail

USER_HOME=/home/pihomeserver
ROOT="$USER_HOME/docker"
DEST="$USER_HOME/backups/homeserver"
KEEP_DAYS=7
# Optional off-Pi copy with rclone, e.g. "gdrive:pi-backups". Leave empty to skip.
RCLONE_REMOTE=""

STAMP=$(date +%F)
ARCHIVE="$DEST/homeserver-$STAMP.tar.gz"
VW="$ROOT/vault/docker-compose.yml"
NPM="$ROOT/npm/docker-compose.yml"

mkdir -p "$DEST"

# Always bring the services back, even if the backup fails
start_all() {
  docker compose -f "$NPM" start || true
  docker compose -f "$VW" start || true
}
trap start_all EXIT

# Stop briefly so the SQLite databases are copied in a consistent state
docker compose -f "$VW" stop
docker compose -f "$NPM" stop

tar -czf "$ARCHIVE" -C "$ROOT" \
  --exclude='npm/data/npm_data/logs' \
  --exclude='npm/data/npm_logs' \
  npm vault

chown -R pihomeserver:pihomeserver "$DEST"
find "$DEST" -name 'homeserver-*.tar.gz' -mtime +"$KEEP_DAYS" -delete

if [ -n "$RCLONE_REMOTE" ]; then
  rclone copy "$ARCHIVE" "$RCLONE_REMOTE"
fi
