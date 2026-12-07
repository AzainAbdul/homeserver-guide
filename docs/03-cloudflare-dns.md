# 3. Move DNS from Squarespace to Cloudflare

## Why

Let's Encrypt can't use the normal HTTP check here: it would have to connect to the Pi, and a Tailscale IP is unreachable from the internet. The **DNS-01 challenge** works instead: NPM proves ownership by creating a temporary TXT record. That needs a DNS provider with an API, and Squarespace DNS has none. Cloudflare's free plan does.

The domain **stays registered at Squarespace**. Only its nameservers change.

## 3.1 One wildcard record does everything

A single record sends every subdomain to the Pi:

| Type | Name | Content | Proxy status |
|---|---|---|---|
| A | `*` | `100.x.y.z` (Pi's Tailscale IP) | **DNS only** (grey cloud) |

New services never need DNS changes: `vault.example.com`, `stats.example.com` or anything else resolves to the Pi automatically. It must stay **DNS only**: Cloudflare's proxy cannot reach a Tailscale IP. Cloudflare shows it as "DNS only – reserved IP", which is expected.

Publishing a Tailscale IP in public DNS is relatively harmless: anyone can look up the name, but the address comes from the 100.64.0.0/10 shared address space (RFC 6598), which isn't routed on the public internet, so only devices in your tailnet can connect. The names themselves are public, so don't put anything sensitive in a subdomain name. (See Tailscale's DNS documentation.)

## 3.2 Add the domain to Cloudflare

1. Sign up at dash.cloudflare.com.
2. **Add a domain** → enter `example.com` → keep **Quick scan for DNS records** → **Free** plan.
3. Review the scanned records:
   - Make sure the `*` A record is there and set to **DNS only**. Add it if the scan missed it.
   - If you don't use a Squarespace website, delete the Squarespace `@` A records and the `www` CNAME. If you do, keep them and set them to **DNS only**.
4. **Continue to activation** and copy the two nameservers (`xxxx.ns.cloudflare.com`).

## 3.3 Change nameservers in Squarespace

1. Squarespace → **Domains** → your domain.
2. If **DNSSEC** is on, turn it off and wait about an hour first. Switching nameservers with DNSSEC on can break the domain.
3. **Nameservers → Use custom nameservers** → enter the two Cloudflare nameservers → **Save**.
4. In Cloudflare, click **Check nameservers now**. It usually becomes **Active** within 15 minutes to 2 hours.

From now on, DNS records are managed **only in Cloudflare**. Records in Squarespace's DNS panel no longer have any effect.

## 3.4 Verify

```bash
dig NS example.com +short          # two *.ns.cloudflare.com names
dig anything.example.com +short    # 100.x.y.z
```

If `dig` returns nothing on home Wi-Fi but works on mobile data, the router's DNS-rebinding protection is blocking private IPs. Allow the domain in the router, or set Tailscale's DNS to use `1.1.1.1` for this domain.

Next: [Wildcard TLS certificate](04-tls-certificate.md)
