# 8. Adding a new service

The wildcard DNS record and wildcard certificate mean a new service needs no DNS or certificate work.

1. **Create a folder** `~/docker/<service>/` with a `docker-compose.yml`.
2. **Publish its port on localhost only**, using a free port:

   ```yaml
   ports:
     - "127.0.0.1:8100:8096"   # Pi port 8100 -> container port 8096
   ```

   Check the port is free first: `sudo ss -tlnp | grep 8100`.
3. **Start it**: `docker compose up -d`.
4. **Add a proxy host in NPM**: `service.example.com` → `http` / `127.0.0.1` / `8100`, certificate `*.example.com`, Force SSL on. Turn on Websockets Support if the app uses live updates (most modern web apps do).
5. **Restart GoAccess** so it picks up the new log: `docker restart goaccess`.
6. **Add the folder to the backup script** if the service has data worth keeping.

## Ports in use

| Port (127.0.0.1) | Service |
|---|---|
| 81 | NPM admin |
| 7880 | GoAccess |
| 8000 | Vaultwarden |
