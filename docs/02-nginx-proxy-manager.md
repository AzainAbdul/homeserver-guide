# 2. Nginx Proxy Manager

Nginx Proxy Manager (NPM) receives every HTTPS request, terminates TLS with the wildcard certificate, and forwards the request to the right service.

## 2.1 Host networking

NPM runs with `network_mode: host`: it uses the Pi's network directly. Two consequences:

- The `ports:` section is ignored in host mode, so the compose file has none. NPM listens on 80, 443 and 81 on the Pi.
- Inside NPM, `127.0.0.1` means the Pi itself. Every service publishes a port on `127.0.0.1` only, and NPM forwards to it.

## 2.2 Check the ports are free

```bash
sudo ss -tlnp | grep -E ':(80|81|443) '   # should print nothing
```

## 2.3 Compose file

Copy [`npm/docker-compose.yml`](../npm/docker-compose.yml) to `~/docker/npm/docker-compose.yml`, then:

- set `INITIAL_ADMIN_EMAIL` and `INITIAL_ADMIN_PASSWORD` to your own values (or delete both lines and create the admin account on the first-run screen)
- set the GoAccess `BASIC_AUTH_USERNAME` / `BASIC_AUTH_PASSWORD`

```bash
cd ~/docker/npm
docker compose up -d
docker compose logs -f nginx_proxy_manager    # Ctrl+C when it settles
```

Check the timezone took effect:

```bash
docker exec nginx_proxy_manager date          # should end in IST
```

Changing `TZ` (or any setting) and running `docker compose up -d` recreates the container but keeps certificates and settings, because they live in the mounted `data/` folders.

## 2.4 First login

From a device on your tailnet, open `http://100.x.y.z:81` and log in with the admin email and password from the compose file. Change the password if you used a placeholder.

## 2.5 Keep it off the internet

Do **not** forward ports 80, 443, 81 or 7880 on your router. Without forwarding, only your home network and your tailnet can reach the Pi. Let's Encrypt never needs to reach the Pi, because certificates use the DNS challenge.

Next: [Move DNS to Cloudflare](03-cloudflare-dns.md)
