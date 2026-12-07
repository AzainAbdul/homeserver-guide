# Private Home Server on a Raspberry Pi 4

A self-hosted home server on a Raspberry Pi 4, reachable **only over Tailscale**, with real HTTPS certificates on a custom domain.

Services running:

| Service | What it does | Address |
|---|---|---|
| Nginx Proxy Manager (NPM) | Reverse proxy + Let's Encrypt certificates | `https://npm.example.com` |
| Vaultwarden | Bitwarden-compatible password manager | `https://vault.example.com` |
| GoAccess | Traffic dashboard built from NPM's logs | `https://stats.example.com` |

Nothing is exposed to the internet: no router port forwarding, no public IP. The domain's DNS points at the Pi's **Tailscale IP**, so only devices on your tailnet can connect, and certificates are issued with the **DNS-01 challenge** through Cloudflare.

## How it fits together

```mermaid
flowchart LR
    D[Laptop / phone<br/>on Tailscale] -->|vault.example.com<br/>resolves to 100.x.y.z| T((Tailscale))
    T --> NPM[Nginx Proxy Manager<br/>:443 TLS on the Pi]
    NPM -->|127.0.0.1:8000| VW[Vaultwarden]
    NPM -->|127.0.0.1:7880| GA[GoAccess]
    NPM -->|127.0.0.1:81| ADM[NPM admin UI]
    CF[Cloudflare DNS<br/>*.example.com → 100.x.y.z] -.DNS lookup.-> D
    NPM -.DNS-01 challenge via API token.-> CF
```

## Guide

Follow the parts in order:

1. [Prepare the Pi](docs/01-prepare-pi.md): OS, updates, Tailscale, Docker
2. [Nginx Proxy Manager and GoAccess](docs/02-nginx-proxy-manager.md)
3. [Move DNS from Squarespace to Cloudflare](docs/03-cloudflare-dns.md)
4. [Wildcard TLS certificate](docs/04-tls-certificate.md)
5. [Vaultwarden](docs/05-vaultwarden.md)
6. [GoAccess dashboard](docs/06-goaccess.md)
7. [Backups, power cuts and maintenance](docs/07-backups-and-maintenance.md)
8. [Adding a new service](docs/08-adding-a-service.md)
9. [Troubleshooting](docs/09-troubleshooting.md)

## Repository layout

```text
.
├── README.md
├── docs/                         # step-by-step guide
├── npm/docker-compose.yml        # Nginx Proxy Manager + GoAccess
├── vault/docker-compose.yml      # Vaultwarden
├── scripts/backup-homeserver.sh  # nightly backup
└── .gitignore                    # keeps data, keys and secrets out of git
```

On the Pi these live under `~/docker/` (`~/docker/npm`, `~/docker/vault`).

## Placeholders used in this repo

| Placeholder | Replace with |
|---|---|
| `example.com` | Your domain |
| `100.x.y.z` | The Pi's Tailscale IP (`tailscale ip -4`) |
| `pihomeserver` | Your Pi username |
| `CHANGE_ME` | Your own values |

## Never commit

The data folders (`npm/data/`, `vault/vw-data/`), `.env` files, certificates, Cloudflare API tokens and log files. They hold private keys, password-vault data and access tokens. The included `.gitignore` excludes them.

## Hardware and software

- Raspberry Pi 4, 32 GB microSD card, Ethernet
- Raspberry Pi OS Lite (64-bit), Docker Engine with the Compose plugin
- Tailscale (free personal plan)
- Domain registered at Squarespace, DNS hosted on Cloudflare (free plan)

## Credits

- NPM setup based on [Securely Host Bitwarden For FREE With Vaultwarden NOW!](https://youtu.be/AwJXizTdth0?si=wzXgJr3AWQdisRYw) by Thomas Wilde
- [Nginx Proxy Manager](https://github.com/NginxProxyManager/nginx-proxy-manager)
- [Vaultwarden](https://github.com/dani-garcia/vaultwarden): an unofficial Bitwarden-compatible server.
  This project is not affiliated with Bitwarden, Inc. Report Vaultwarden issues to Vaultwarden, not to Bitwarden.
- [GoAccess](https://goaccess.io) and [goaccess-for-nginxproxymanager](https://github.com/xavier-hernandez/goaccess-for-nginxproxymanager)
- [Tailscale](https://tailscale.com), [Cloudflare](https://www.cloudflare.com), [Let's Encrypt](https://letsencrypt.org)
