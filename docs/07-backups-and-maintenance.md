# 7. Backups, power cuts and maintenance

## 7.1 Backup strategy

A backup stored on the same SD card dies with the card, so backups must leave the Pi. The data is small (a few MB), so the 32 GB card is not a constraint.

| Layer | What | How often | Where |
|---|---|---|---|
| 1 | Encrypted vault export | Monthly | Laptop + cloud storage |
| 2 | Server backup (`npm/` + `vault/`, without logs) | Nightly, 7 kept on the Pi | Copied off the Pi |
| 3 | Paper copy of master password, 2FA recovery code, Tailscale login | Once, update when changed | At home, somewhere safe |

### Layer 1: encrypted export

Web vault → **Tools → Export vault** → format **.json (Encrypted)** → **Password protected**. The file can be imported into any Bitwarden or Vaultwarden server, even if the Pi is gone.

### Layer 2: nightly server backup

Copy [`scripts/backup-homeserver.sh`](../scripts/backup-homeserver.sh) to the Pi:

```bash
sudo cp backup-homeserver.sh /usr/local/bin/
sudo chmod 700 /usr/local/bin/backup-homeserver.sh
sudo /usr/local/bin/backup-homeserver.sh        # test run
ls -lh ~/backups/homeserver
sudo crontab -e
```

```text
0 3 * * * /usr/local/bin/backup-homeserver.sh
```

The script briefly stops the containers (seconds) so the databases are copied consistently, archives `~/docker/npm` and `~/docker/vault` without logs, keeps 7 days, and optionally pushes the archive off the Pi with `rclone` (set `RCLONE_REMOTE`). Alternatively, pull backups to your Mac over Tailscale:

```bash
rsync -av pihomeserver@100.x.y.z:backups/homeserver/ ~/PiBackups/
```

### Restore

```bash
cd ~/docker/vault && docker compose down
cd ~/docker/npm && docker compose down
sudo tar -xzf ~/backups/homeserver/homeserver-YYYY-MM-DD.tar.gz -C ~/docker
cd ~/docker/npm && docker compose up -d
cd ~/docker/vault && docker compose up -d
```

Test a restore once (into a temporary folder is enough) so you know it works before you need it.

## 7.2 Power cuts and Ethernet

- **Ethernet**: the Tailscale IP does not change when switching from Wi-Fi to Ethernet, so DNS, certificates and NPM keep working. Optionally reserve the Pi's LAN IP in the router (DHCP reservation).
- **Recovery after power loss**: Docker and Tailscale start at boot (`systemctl enable`), and every container has `restart: unless-stopped`. Test it with `sudo reboot`.
- **SD card protection**: use the official 5V 3A power supply. A mini DC UPS powering both router and Pi rides through short cuts, which is the most common cause of SD card corruption.
- **If the Pi is down**: Bitwarden apps keep working offline with the last synced copy. Rebuild from this guide plus the latest backup, or temporarily import the encrypted export into bitwarden.com.

## 7.3 Maintenance schedule

| When | Task |
|---|---|
| Weekly (2 min) | Vault syncs on your devices; `df -h` shows enough free space |
| Monthly | Run the backup, then update (below); export the vault |
| Every 3 months | Test a restore; check NPM shows a renewed certificate expiry |
| On security releases | Update Vaultwarden promptly |

Update everything:

```bash
sudo /usr/local/bin/backup-homeserver.sh
sudo apt update && sudo apt full-upgrade -y
cd ~/docker/npm   && docker compose pull && docker compose up -d
cd ~/docker/vault && docker compose pull && docker compose up -d
docker image prune -f
```

Check disk usage:

```bash
df -h /
docker system df
du -sh ~/docker/npm/data/*
```

Next: [Adding a new service](08-adding-a-service.md)
