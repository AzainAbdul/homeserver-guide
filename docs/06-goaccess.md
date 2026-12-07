# 6. GoAccess dashboard

GoAccess reads NPM's per-site access logs and shows requests, visitors, devices, status codes and errors.

## 6.1 How it reads the logs

NPM writes one log per proxy host to `npm/data/npm_data/logs/` (`proxy-host-1_access.log`, `proxy-host-2_access.log`, …). The GoAccess container mounts that folder read-only at `/opt/log`.

Check both sides point at the same folder:

```bash
docker inspect nginx_proxy_manager --format '{{range .Mounts}}{{.Source}} -> {{.Destination}}{{"\n"}}{{end}}'
docker inspect goaccess --format '{{range .Mounts}}{{.Source}} -> {{.Destination}}{{"\n"}}{{end}}'
ls -l ~/docker/npm/data/npm_data/logs/
```

GoAccess picks up log files when it starts. After adding a proxy host, restart it:

```bash
docker restart goaccess
```

## 6.2 Access it securely

In this repo's compose file GoAccess listens on `127.0.0.1:7880` with basic auth, so it is only reachable through NPM:

| Tab | Setting | Value |
|---|---|---|
| Details | Domain Names | `stats.example.com` |
| Details | Scheme / Forward host / Port | `http` / `127.0.0.1` / `7880` |
| Details | Websockets Support | On (live updates) |
| SSL | Certificate / Force SSL | `*.example.com` / On |

## 6.3 Reading it as a security check

The **Visitor Hostnames and IPs** panel should only list `100.x.x.x` Tailscale addresses. Any public IP there means something is reachable that shouldn't be.

## 6.4 Treat logs and exports as secrets

Vaultwarden's live-sync requests carry short-lived login tokens in the URL, and they end up in the access logs and in GoAccess exports. Don't share exports or raw logs. If one leaks, use **Account settings → Security → Deauthorize sessions** in Vaultwarden to log out every device.

Next: [Backups and maintenance](07-backups-and-maintenance.md)
