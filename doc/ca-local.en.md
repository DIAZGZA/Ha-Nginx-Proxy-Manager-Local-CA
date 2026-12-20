# Local CA manual

[🇪🇸 Español](ca-local.md) · **🇬🇧 English** · [🇫🇷 Français](ca-local.fr.md) · [🇮🇹 Italiano](ca-local.it.md) · [🇩🇪 Deutsch](ca-local.de.md) · [🇵🇹 Português](ca-local.pt.md)


The **local Certificate Authority (CA)** gives **HTTPS without browser warnings** to services that only live on your LAN (`ha.casa.lan`, `192.168.1.10`…), where Let's Encrypt cannot issue certificates. Public domains keep using Let's Encrypt as usual.

## When to use it

- You have services reachable only by private IP or internal `.lan` names.
- You want HTTPS on the LAN without the broken padlock or the "not secure" warning.
- You can install a root certificate on the devices you connect from.

## Enable it step by step

1. In the app, open **Configuration** and set `local_ca: true`.
2. Fill in `local_ca_name`, `local_ca_domains` and/or `local_ca_ips`.
3. Save and restart the app. On every start the CA is created once and the server certificate is issued or renewed (if missing, its names change, or it expires within 30 days).

## Options

| Option | Description |
| --- | --- |
| `local_ca` | Enable the local CA (default `false`) |
| `local_ca_name` | Name shown on the root certificate |
| `local_ca_domains` | Names for the server certificate, e.g. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | IP addresses for the server certificate |
| `local_ca_cert_days` | Server certificate validity, max. 825 (Apple limit) |
| `local_ca_constraint_domain` | Optional, e.g. `casa.lan`: limits the CA to it and private IPv4 (fixed at creation) |
| `local_ca_npm_cert_id` | Optional. ID of an NPM custom certificate to keep updated |

## Generated files

In `/ssl/local-ca` (reachable from the Samba or SSH apps):

- `ca.crt` / `ca.cer` — root certificate to install on your devices (PEM / DER)
- `server.crt` / `server.key` — certificate and key for NPM
- `ca.key` — **keep private**: whoever has it can impersonate any site for your devices. It is included in Home Assistant backups

## Using it in NPM

1. In NPM, **SSL Certificates → Add SSL Certificate → Custom**, upload `server.crt` as *Certificate* and `server.key` as *Certificate Key*.
2. Note the certificate ID (in the URL or the list) and set it in `local_ca_npm_cert_id`. From then on, renewals are copied automatically on restart.
3. Pick that certificate in your proxy hosts.

## Trusting the CA on your devices

- **iPhone / iPad**: open `ca.crt`, install the profile in *Settings → Profile Downloaded*, then enable it in *Settings → General → About → Certificate Trust Settings*.
- **Android**: *Settings → Security → Encryption & credentials → Install a certificate → CA certificate*. Since Android 7 only apps that opt in trust user CAs.
- **Windows**: double-click `ca.cer` → *Install certificate* → *Trusted Root Certification Authorities*.
- **macOS**: add `ca.crt` to the *System* keychain and set it to *Always Trust*.

## DNS

Your DNS (router or Home Assistant) must resolve those names to the NPM host, so the certificate matches the name you type in the browser.

## Limits

The local CA **does not help** devices that cannot install a custom CA (e.g. many Smart TVs): the warning will remain there. For those, use a public domain with Let's Encrypt.
