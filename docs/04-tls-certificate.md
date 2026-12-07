# 4. Wildcard TLS certificate

One certificate for `*.example.com` covers every service. NPM renews it automatically before it expires (Let's Encrypt certificates last 90 days).

## 4.1 Create a Cloudflare API token

1. Cloudflare → profile icon → **My Profile → API Tokens → Create Token**.
2. **Edit zone DNS** → **Use template**.
3. **Zone Resources**: Include → Specific zone → `example.com`.
4. **Continue to summary → Create Token**. Copy it now: it is shown once.

Store the token in Vaultwarden once it is running. Limited to one zone, a leaked token can change that domain's DNS but nothing else.

## 4.2 Request the certificate in NPM

1. NPM → **Certificates → Add Certificate → Let's Encrypt via DNS**.
2. **Domain Names**: type `*.example.com` and press Enter, then `example.com` and Enter.
3. **Key Type**: ECDSA 256 (supported by all current browsers and Bitwarden apps).
4. **DNS Provider**: Cloudflare. Replace the credentials content with:

   ```ini
   dns_cloudflare_api_token=YOUR_TOKEN
   ```

5. **Propagation Seconds** (if shown): `60`.
6. **Save** and wait 1–2 minutes.

The certificate appears in the list as **Not Used** until a proxy host uses it.

## 4.3 Test with the NPM admin panel

**Hosts → Proxy Hosts → Add Proxy Host**

| Tab | Setting | Value |
|---|---|---|
| Details | Domain Names | `npm.example.com` |
| Details | Scheme / Forward host / Port | `http` / `127.0.0.1` / `81` |
| Details | Block Common Exploits | On |
| SSL | Certificate | `*.example.com` |
| SSL | Force SSL, HTTP/2 Support | On |

Open `https://npm.example.com` from a device on Tailscale. A padlock means the chain works: Cloudflare DNS → Tailscale → NPM → certificate.

Next: [Vaultwarden](05-vaultwarden.md)
