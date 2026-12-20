# Nginx Proxy Manager with Local CA

Nginx Proxy Manager app for Home Assistant with an optional **local Certificate
Authority**, so services that only live on your LAN (`ha.casa.lan`, `192.168.1.10`…)
can use HTTPS without browser warnings. Let's Encrypt keeps working as usual for
public domains.

Maintained by [DIAZGZA](https://github.com/DIAZGZA). Based on
[SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager).

## Adding This Repository to Home Assistant

1. Navigate to **Settings → App Store**
2. Click the menu (⋮) in the top-right and select **Repositories**
3. Add the following URL:

   ```text
   https://github.com/DIAZGZA/Ha-Nginx-Proxy-Manager-Local-CA
   ```

4. The app will appear in your store as **Nginx Proxy Manager (Local CA)**

## Coming From the Original App

This is a separate app in Home Assistant: it does not replace or update
an existing Nginx Proxy Manager app, and both cannot run at the same time
(ports 80, 81 and 443). See [Migrating](./nginx-proxy-manager/README.md#migrating-from-the-original-app).

## Documentation

- [Nginx Proxy Manager (Local CA)](./nginx-proxy-manager/README.md)
- [Nginx Proxy Manager (Local CA, beta)](./nginx-proxy-manager-beta/README.md)
- [Nginx Proxy Manager (Local CA, dev)](./nginx-proxy-manager-dev/README.md)
- [NPM Export Import](./npm-export-import/README.md) (maintained in [its own repo](https://github.com/DIAZGZA/ha-app-npm-export-import))

## License

MIT — see [LICENSE](./LICENSE)
