# 5. Vaultwarden

Vaultwarden is a lightweight server compatible with the official Bitwarden apps and browser extensions.

## 5.1 Compose file

Copy [`vault/docker-compose.yml`](../vault/docker-compose.yml) to `~/docker/vault/` and set `DOMAIN`.

### What `127.0.0.1:8000:80` means

| Part | Meaning |
|---|---|
| `127.0.0.1` | Listen only on the Pi's loopback address: no other device can connect directly |
| `8000` | Port on the Pi; NPM forwards here |
| `80` | Port Vaultwarden listens on inside the container |

Writing just `8000:80` would open plain HTTP on every interface, letting devices bypass NPM and HTTPS.

### Settings

| Setting | Value | Why |
|---|---|---|
| `DOMAIN` | `https://vault.example.com` | Needed for links, attachments and passkeys |
| `SIGNUPS_ALLOWED` | `true` → `false` | Open only while creating your account |
| `SHOW_PASSWORD_HINT` | `false` | Don't reveal hints on the login page |
| `ADMIN_TOKEN` | not set | Leaves the `/admin` panel disabled, the most secure choice |

```bash
cd ~/docker/vault
docker compose up -d
docker compose logs -f      # wait for "Rocket has launched", then Ctrl+C
```

## 5.2 Proxy host

| Tab | Setting | Value |
|---|---|---|
| Details | Domain Names | `vault.example.com` |
| Details | Scheme / Forward host / Port | `http` / `127.0.0.1` / `8000` |
| Details | Block Common Exploits | On |
| Details | **Websockets Support** | **On** (live sync; without it `/notifications/hub` returns 404) |
| SSL | Certificate | `*.example.com` |
| SSL | Force SSL, HTTP/2 Support | On |

## 5.3 Create your account, then lock it down

1. Open `https://vault.example.com` → **Create account**. Use a long passphrase as the master password. It cannot be recovered or reset, even by the server owner.
2. **Settings → Security → Two-step login → Authenticator app**. Save the recovery code on paper.
3. Close sign-ups: set `SIGNUPS_ALLOWED: "false"`, then `docker compose up -d`.
4. Check: in a private window, **Create account** should now fail.

## 5.4 Connect apps

In the Bitwarden browser extension and mobile apps, choose **Self-hosted** on the login screen and enter `https://vault.example.com`. Devices need Tailscale connected to sync; offline, the apps keep the last synced copy (read-only).

## 5.5 What to store, and what not to store only here

Good to store: server and service logins, API tokens, SSH keys (newer Bitwarden apps have an SSH key item type), notes with IPs and ports.

Keep these **outside** the vault too (paper or a second safe place), because you need them to rebuild it:

- Vaultwarden master password and two-step recovery code
- Tailscale account login
- The Pi's SSH password or key location
- The password protecting your vault exports

## 5.6 Optional: admin panel

If you ever need `/admin`, generate a hashed token:

```bash
docker run --rm -it vaultwarden/server:latest /vaultwarden hash
```

Put it in `~/docker/vault/.env` **with single quotes**:

```bash
VAULTWARDEN_ADMIN_TOKEN='$argon2id$v=19$m=65540,t=3,p=4$...'
```

Add `ADMIN_TOKEN: ${VAULTWARDEN_ADMIN_TOKEN}` under `environment:`, run `chmod 600 .env`, and confirm with `docker compose config | grep ADMIN_TOKEN` that the full `$argon2id$...` string survives. Remove it again when done.

## 5.7 Family members (later)

Share only the Pi from the Tailscale admin console (**Machines → ⋯ → Share**); give each person their own account by briefly re-enabling sign-ups; share common logins through a free Vaultwarden **Organization**.

Next: [GoAccess](06-goaccess.md)
