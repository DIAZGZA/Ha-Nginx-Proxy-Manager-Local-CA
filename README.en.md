# Nginx Proxy Manager with Local CA

<p align="center"><img src="logo.png" alt="Nginx Proxy Manager Local CA" width="640"></p>

[🇪🇸 Español](README.md) · **🇬🇧 English** · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

[![Add repository to Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FDIAZGZA%2FHa-Nginx-Proxy-Manager-Local-CA)

**Nginx Proxy Manager** app for Home Assistant with an optional **local
Certificate Authority**, so services that only live on your LAN
(`ha.casa.lan`, `192.168.1.10`…) can use HTTPS **without browser warnings**.
Let's Encrypt keeps working as usual for public domains.

Maintained by [DIAZGZA](https://github.com/DIAZGZA). Based on
[SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager).

## Adding this repository to Home Assistant

Click the button above, or do it manually:

1. Go to **Settings → App Store**.
2. Click the menu (⋮) in the top-right and select **Repositories**.
3. Add this URL:

   ```text
   https://github.com/DIAZGZA/Ha-Nginx-Proxy-Manager-Local-CA
   ```

4. The app will appear in your store as **Nginx Proxy Manager (Local CA)**.

## What is the local CA for?

Many services and devices only exist inside your network (`192.168.x.x` IPs,
`.lan` names) and can't get a Let's Encrypt certificate. Enabling the **local
CA** makes the add-on create your own Certificate Authority and issue
certificates for those names/IPs, so you open them over **HTTPS with no "not
secure" warning** — once you install your CA's **root certificate** on your
devices (PC, phone). For public domains, Let's Encrypt works as before.

> Note: devices that **cannot** install a custom CA (e.g. many Smart TVs) will
> still show a warning; for those, use a public domain with Let's Encrypt.

## Coming from the original app

This is a **separate** app in Home Assistant: it does not replace or update an
existing Nginx Proxy Manager install, and **both cannot run at the same time**
(ports 80, 81 and 443). See
[Migrating](./nginx-proxy-manager/README.en.md).

## Documentation

- [Nginx Proxy Manager (Local CA)](./nginx-proxy-manager/README.en.md)
- [Nginx Proxy Manager (Local CA, beta)](./nginx-proxy-manager-beta/README.en.md)
- [Nginx Proxy Manager (Local CA, dev)](./nginx-proxy-manager-dev/README.en.md)
- [NPM Export Import](./npm-export-import/README.en.md)
- 📖 Manuals and help → [DOCS.en.md](DOCS.en.md)

## License

MIT — see [LICENSE](./LICENSE)

## Trademarks

The Let's Encrypt logo is a trademark of ISRG (Internet Security Research Group), used here only to indicate compatibility; this project is not affiliated with Let's Encrypt / ISRG.
