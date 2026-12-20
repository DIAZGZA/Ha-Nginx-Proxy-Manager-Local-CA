# Nginx Proxy Manager (Local CA)

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

[🇪🇸 Español](README.md) · **🇬🇧 English** · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

Expose your services easily and securely with the beautiful Nginx web GUI.
This app runs the **official** [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager) image directly.

## Features

- Free SSL via Let's Encrypt (HTTP-01 and DNS-01 challenges)
- Reverse proxy with custom locations, websocket support, and access lists
- Redirect and 404 hosts
- Web UI on port 81
- **Optional local CA** to give HTTPS to your LAN services (see below)

## Ports

| Port | Protocol | Description         |
| ---- | -------- | ------------------- |
| 80   | TCP      | HTTP proxy traffic  |
| 81   | TCP      | Admin web UI        |
| 443  | TCP      | HTTPS proxy traffic |

## Initial access

After it starts, open the admin UI at `http://<your-ha-ip>:81` and follow the
onboarding/login flow of the current Nginx Proxy Manager release.

## Data persistence

NPM's database and configuration are stored in `/data` and persist across restarts
and updates.

Let's Encrypt certificates are stored at `/ssl/nginxproxymanager` (HA's shared SSL
directory), reachable by other apps that map `ssl`:

```text
/ssl/nginxproxymanager/live/npm-1/fullchain.pem
/ssl/nginxproxymanager/live/npm-1/privkey.pem
```

## Local Certificate Authority (optional)

Gives **HTTPS without browser warnings** to services that only live on your LAN
(`ha.casa.lan`, `192.168.1.10`…), where Let's Encrypt cannot help.

| Option | Description |
| --- | --- |
| `local_ca` | Enable the local CA (default `false`) |
| `local_ca_name` | Name shown on the root certificate |
| `local_ca_domains` | Names for the server certificate, e.g. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | IP addresses for the server certificate |
| `local_ca_cert_days` | Server certificate validity, max. 825 (Apple limit) |
| `local_ca_constraint_domain` | Optional, e.g. `casa.lan`: limits the CA to it and private IPv4 (fixed at creation) |
| `local_ca_npm_cert_id` | Optional. ID of an NPM custom certificate to keep updated |

On every start the app creates the CA once and issues or renews the server
certificate (when it is missing, its names change, or it expires within 30 days).
Files in `/ssl/local-ca` (reachable from the Samba or SSH apps):

- `ca.crt` / `ca.cer` — root certificate to install on your devices (PEM / DER)
- `server.crt` / `server.key` — certificate and key for NPM
- `ca.key` — **keep private**: whoever has it can impersonate any site for your
  devices. It is included in Home Assistant backups

### Using it in NPM

1. In NPM, **SSL Certificates → Add SSL Certificate → Custom**, upload `server.crt`
   as *Certificate* and `server.key` as *Certificate Key*.
2. Note the certificate ID (in the URL or the list) and set it in
   `local_ca_npm_cert_id`. From then on, renewals are copied automatically on restart.
3. Pick that certificate in your proxy hosts.

### Trusting the CA on your devices

- **iPhone / iPad**: open `ca.crt` (AirDrop, Files or Safari), install the profile in
  *Settings → Profile Downloaded*, then enable it in
  *Settings → General → About → Certificate Trust Settings*.
- **Android**: *Settings → Security → Encryption & credentials → Install a certificate
  → CA certificate*. Since Android 7 only apps that opt in (Chrome, the Home Assistant
  app…) trust user CAs.
- **Windows**: double-click `ca.cer` → *Install certificate* →
  *Trusted Root Certification Authorities*.
- **macOS**: add `ca.crt` to the *System* keychain and set it to *Always Trust*.

Your DNS (router or Home Assistant) must resolve those names to the NPM host.

> The local CA **does not help** devices that cannot install a custom CA (e.g. many
> Smart TVs); for those, use a public domain with Let's Encrypt.

## Migrating from the original app

Home Assistant treats this as a different app with its own private data. Both share
`/ssl/nginxproxymanager` for Let's Encrypt files, so do not set up the new one from
scratch while the old certificates are there. The cleanest way is to clone the old
app's data:

1. Take a full Home Assistant backup.
2. Add this repository and install the app, **without starting it**.
3. Stop the old app and turn off its *Start on boot*.
4. With *Advanced SSH & Web Terminal* (protection mode off), run, replacing the
   slugs with the ones shown on each app's page:

```sh
   docker run --rm -v /mnt/data/supervisor/addons/data:/d alpine sh -c \
     'rm -rf /d/NEW_SLUG/* && cp -a /d/OLD_SLUG/. /d/NEW_SLUG/'
   ```

   Example: `OLD_SLUG` = `8b619a59_nginx-proxy-manager` (original app).

5. Start the new app and check hosts and certificates. When everything works,
   uninstall the old app and turn protection mode back on.

## Upgrading

Update the app through the Home Assistant UI when a new version is published. Your
data, configuration, and certificates live in `/data`, so they persist. After
upgrading, verify that: (1) the app starts, (2) the admin UI is reachable on port
81, and (3) your hosts, certificates, and settings are still present.

## Notes

- Ports 80 and 443 must be free on the host — disable HA's built-in nginx if it occupies them.
- This add-on does **not** use a HA base image; it uses the official NPM image directly.

## Credits

Based on [SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager) (MIT license) and
runs the official [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager) image. The icon and logo in
this repository are original work by DIAZGZA. The Let's Encrypt logo is a trademark of ISRG (Internet Security Research Group), used here only to indicate compatibility; this project is not affiliated with Let's Encrypt / ISRG.
