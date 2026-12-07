# 1. Prepare the Pi

## 1.1 Flash the OS

Use Raspberry Pi Imager to write **Raspberry Pi OS Lite (64-bit)** to the SD card. In the imager's settings, set a username (this guide uses `pihomeserver`), enable SSH and set the hostname.

## 1.2 Update and confirm 64-bit

```bash
sudo apt update && sudo apt full-upgrade -y
uname -m          # must print aarch64
```

## 1.3 Install Tailscale

```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up
tailscale ip -4   # note this 100.x.y.z address
```

In the Tailscale admin console, open the Pi's machine menu and choose **Disable key expiry**. Without it the Pi drops off the tailnet when its key expires.

Install Tailscale on every device that should reach the server (laptop, phone) and log in with the same account.

## 1.4 Install Docker

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
```

Log out and back in, then check:

```bash
docker run --rm hello-world
docker compose version
```

## 1.5 Start everything at boot

```bash
sudo systemctl enable docker tailscaled
```

## 1.6 Limit Docker log size (protects the SD card)

Container logs grow without limit by default. Create `/etc/docker/daemon.json`:

```json
{
  "log-driver": "json-file",
  "log-opts": { "max-size": "10m", "max-file": "3" }
}
```

```bash
sudo systemctl restart docker
```

The limit applies to containers created after this. Recreate existing ones with `docker compose up -d --force-recreate` in each compose folder.

## 1.7 Folder layout

```bash
mkdir -p ~/docker/npm ~/docker/vault
```

```text
~/docker/
├── npm/      # Nginx Proxy Manager + GoAccess
└── vault/    # Vaultwarden
```

Next: [Nginx Proxy Manager](02-nginx-proxy-manager.md)
