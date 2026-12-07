# 9. Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| Site doesn't load / times out | Device not on Tailscale | Connect Tailscale on that device |
| `dig` returns nothing on home Wi-Fi only | Router DNS-rebinding protection | Allow the domain in the router or use Tailscale DNS → `1.1.1.1` |
| 502 Bad Gateway | Service down or wrong port in the proxy host | `docker ps`; check the forward port matches the middle number in `127.0.0.1:PORT:...` |
| Certificate request fails | Domain not Active in Cloudflare, or token for the wrong zone | Wait for Active; recreate the token for the right zone |
| Vault changes sync slowly; 404 on `/notifications/hub` | Websockets off on the Vaultwarden proxy host | Turn on **Websockets Support** |
| GoAccess shows nothing | Started before the log files existed, or wrong mount path | `docker restart goaccess`; compare the `docker inspect` mount paths |
| `permission denied` running `docker` | Not in the docker group yet | Log out and back in after `usermod -aG docker` |
| Pi missing from tailnet after months | Tailscale key expired | Disable key expiry for the Pi in the admin console |
| Argon2 admin token rejected | Quoting broke the `$` signs | Single-quote it in `.env`; check `docker compose config` |
| Times in NPM are UTC | No `TZ` set | Add `TZ: "Asia/Kolkata"` and `docker compose up -d` |

Useful commands:

```bash
docker ps
docker compose logs --tail 100 <service>
docker restart <container>
tailscale status
```
