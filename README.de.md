# Nginx Proxy Manager mit lokaler CA

<p align="center"><img src="logo.png" alt="Nginx Proxy Manager Local CA" width="640"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · **🇩🇪 Deutsch** · [🇵🇹 Português](README.pt.md)

[![Repository zu Home Assistant hinzufügen](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FDIAZGZA%2FHa-Nginx-Proxy-Manager-Local-CA)

**Nginx Proxy Manager**-App für Home Assistant mit einer optionalen **lokalen
Zertifizierungsstelle (CA)**, damit Dienste, die nur im lokalen Netz leben
(`ha.casa.lan`, `192.168.1.10`…), HTTPS **ohne Browser-Warnungen** nutzen
können. Let's Encrypt funktioniert für öffentliche Domains wie gewohnt weiter.

Betreut von [DIAZGZA](https://github.com/DIAZGZA). Basierend auf
[SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager).

## Dieses Repository zu Home Assistant hinzufügen

Klicke auf die Schaltfläche oben, oder von Hand:

1. Gehe zu **Einstellungen → Add-on-Store**.
2. Klicke oben rechts auf das Menü (⋮) und wähle **Repositorys**.
3. Füge diese URL hinzu:

   ```text
   https://github.com/DIAZGZA/Ha-Nginx-Proxy-Manager-Local-CA
   ```

4. Die App erscheint im Store als **Nginx Proxy Manager (Local CA)**.

## Wofür ist die lokale CA?

Viele Dienste und Geräte existieren nur im lokalen Netz (`192.168.x.x`-IPs,
`.lan`-Namen) und können kein Let's-Encrypt-Zertifikat bekommen. Aktivierst du
die **lokale CA**, erstellt das Add-on deine eigene Zertifizierungsstelle und
stellt Zertifikate für diese Namen/IPs aus, sodass du sie per **HTTPS ohne die
Warnung „nicht sicher"** öffnest — sobald du das **Stammzertifikat** deiner CA
auf deinen Geräten (PC, Handy) installiert hast. Für öffentliche Domains läuft
Let's Encrypt wie bisher.

> Hinweis: Geräte, die **keine** eigene CA installieren können (z. B. viele Smart
> TVs), zeigen weiterhin eine Warnung; nutze dafür eine öffentliche Domain mit
> Let's Encrypt.

## Von der Original-App kommend

Dies ist eine **eigenständige** App in Home Assistant: sie ersetzt oder
aktualisiert keine bestehende Nginx-Proxy-Manager-Installation, und **beide
können nicht gleichzeitig laufen** (Ports 80, 81 und 443). Siehe
[Migration](./nginx-proxy-manager/README.de.md).

## Dokumentation

- [Nginx Proxy Manager (Local CA)](./nginx-proxy-manager/README.de.md)
- [Nginx Proxy Manager (Local CA, beta)](./nginx-proxy-manager-beta/README.de.md)
- [Nginx Proxy Manager (Local CA, dev)](./nginx-proxy-manager-dev/README.de.md)
- [NPM Export Import](./npm-export-import/README.de.md)
- 📖 Handbücher und Hilfe → [DOCS.de.md](DOCS.de.md)

## Lizenz

MIT — siehe [LICENSE](./LICENSE)

## Marken

Das Let's-Encrypt-Logo ist eine Marke von ISRG (Internet Security Research Group), hier nur zur Angabe der Kompatibilität verwendet; dieses Projekt steht in keiner Verbindung zu Let's Encrypt / ISRG.
