# Nginx Proxy Manager (lokale CA)

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · **🇩🇪 Deutsch** · [🇵🇹 Português](README.pt.md)

Stelle deine Dienste einfach und sicher mit der schönen Nginx-Weboberfläche bereit.
Diese App führt direkt das **offizielle** Image [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager) aus.

## Funktionen

- Kostenloses SSL über Let's Encrypt (HTTP-01- und DNS-01-Challenges)
- Reverse-Proxy mit eigenen Locations, Websocket-Support und Zugriffslisten
- Weiterleitungs- und 404-Hosts
- Weboberfläche auf Port 81
- **Optionale lokale CA**, um deinen LAN-Diensten HTTPS zu geben (siehe unten)

## Ports

| Port | Protokoll | Beschreibung           |
| ---- | --------- | ---------------------- |
| 80   | TCP       | HTTP-Proxy-Verkehr     |
| 81   | TCP       | Admin-Weboberfläche    |
| 443  | TCP       | HTTPS-Proxy-Verkehr    |

## Erster Zugriff

Nach dem Start öffne die Verwaltung unter `http://<deine-ha-ip>:81` und folge dem
Onboarding/Login des aktuellen Nginx Proxy Manager.

## Datenpersistenz

NPMs Datenbank und Konfiguration liegen in `/data` und bleiben über Neustarts und
Updates erhalten.

Let's-Encrypt-Zertifikate liegen in `/ssl/nginxproxymanager` (HAs gemeinsamem
SSL-Verzeichnis), erreichbar für andere Apps, die `ssl` mappen:

```text
/ssl/nginxproxymanager/live/npm-1/fullchain.pem
/ssl/nginxproxymanager/live/npm-1/privkey.pem
```

## Lokale Zertifizierungsstelle (optional)

Gibt **HTTPS ohne Browser-Warnungen** für Dienste, die nur im LAN leben
(`ha.casa.lan`, `192.168.1.10`…), wo Let's Encrypt nicht helfen kann.

| Option | Beschreibung |
| --- | --- |
| `local_ca` | Aktiviert die lokale CA (Standard `false`) |
| `local_ca_name` | Name auf dem Stammzertifikat |
| `local_ca_domains` | Namen für das Serverzertifikat, z. B. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | IP-Adressen für das Serverzertifikat |
| `local_ca_cert_days` | Gültigkeit des Serverzertifikats, max. 825 (Apple-Limit) |
| `local_ca_constraint_domain` | Optional, z. B. `casa.lan`: beschränkt die CA darauf und auf private IPv4 (bei Erstellung fixiert) |
| `local_ca_npm_cert_id` | Optional. ID eines eigenen NPM-Zertifikats, das aktuell gehalten wird |

Bei jedem Start erstellt die App die CA einmal und stellt das Serverzertifikat aus
oder erneuert es (wenn es fehlt, sich die Namen ändern oder es in unter 30 Tagen
abläuft). Dateien in `/ssl/local-ca` (erreichbar über die Samba- oder SSH-App):

- `ca.crt` / `ca.cer` — Stammzertifikat zum Installieren auf deinen Geräten (PEM / DER)
- `server.crt` / `server.key` — Zertifikat und Schlüssel für NPM
- `ca.key` — **privat halten**: wer ihn hat, kann jede Website für deine Geräte
  vortäuschen. Er ist in Home-Assistant-Backups enthalten

### In NPM verwenden

1. In NPM, **SSL Certificates → Add SSL Certificate → Custom**, lade `server.crt`
   als *Certificate* und `server.key` als *Certificate Key* hoch.
2. Notiere die Zertifikat-ID (in der URL oder der Liste) und trage sie in
   `local_ca_npm_cert_id` ein. Ab dann werden Erneuerungen beim Neustart kopiert.
3. Wähle dieses Zertifikat in deinen Proxy-Hosts.

### Der CA auf deinen Geräten vertrauen

- **iPhone / iPad**: öffne `ca.crt` (AirDrop, Dateien oder Safari), installiere das
  Profil in *Einstellungen → Profil geladen*, aktiviere es dann in
  *Einstellungen → Allgemein → Info → Vertrauenseinstellungen für Zertifikate*.
- **Android**: *Einstellungen → Sicherheit → Verschlüsselung & Anmeldedaten →
  Zertifikat installieren → CA-Zertifikat*. Seit Android 7 vertrauen nur Apps, die
  es zulassen (Chrome, die Home-Assistant-App…), Benutzer-CAs.
- **Windows**: Doppelklick auf `ca.cer` → *Zertifikat installieren* →
  *Vertrauenswürdige Stammzertifizierungsstellen*.
- **macOS**: füge `ca.crt` zum Schlüsselbund *System* hinzu und setze ihn auf *Immer vertrauen*.

Dein DNS (Router oder Home Assistant) muss diese Namen auf den NPM-Host auflösen.

> Die lokale CA **hilft nicht** bei Geräten, die keine eigene CA installieren können
> (z. B. viele Smart-TVs); nutze für diese eine öffentliche Domain mit Let's Encrypt.

## Von der Original-App migrieren

Home Assistant behandelt sie als andere App mit eigenen privaten Daten. Beide teilen
`/ssl/nginxproxymanager` für die Let's-Encrypt-Dateien, richte die neue also nicht
von Grund auf ein, solange die alten Zertifikate da sind. Am saubersten klonst du die
Daten der alten App:

1. Mache ein vollständiges Home-Assistant-Backup.
2. Füge dieses Repository hinzu und installiere die App, **ohne sie zu starten**.
3. Stoppe die alte App und schalte ihr *Beim Booten starten* aus.
4. Führe mit *Advanced SSH & Web Terminal* (Schutzmodus aus) aus und ersetze die
   Slugs durch die auf der Seite jeder App gezeigten:

```sh
   docker run --rm -v /mnt/data/supervisor/addons/data:/d alpine sh -c \
     'rm -rf /d/NEW_SLUG/* && cp -a /d/OLD_SLUG/. /d/NEW_SLUG/'
   ```

   Beispiel: `OLD_SLUG` = `8b619a59_nginx-proxy-manager` (Original-App).

5. Starte die neue App und prüfe Hosts und Zertifikate. Wenn alles läuft,
   deinstalliere die alte und schalte den Schutzmodus wieder ein.

## Aktualisieren

Aktualisiere die App über die Home-Assistant-Oberfläche, wenn eine neue Version
erscheint. Deine Daten, Konfiguration und Zertifikate liegen in `/data`, bleiben also
erhalten. Prüfe nach dem Update, dass: (1) die App startet, (2) die Verwaltung auf
Port 81 erreichbar ist, und (3) deine Hosts, Zertifikate und Einstellungen noch da sind.

## Hinweise

- Ports 80 und 443 müssen auf dem Host frei sein — deaktiviere HAs eingebautes nginx, falls es sie belegt.
- Diese App nutzt **kein** HA-Base-Image; sie verwendet direkt das offizielle NPM-Image.

## Danksagung

Basiert auf [SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager) (MIT-Lizenz) und
führt das offizielle Image [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager) aus. Icon und Logo in
diesem Repository sind eigene Werke von DIAZGZA. Das Let's-Encrypt-Logo ist eine Marke von ISRG (Internet Security Research Group), hier nur zur Angabe der Kompatibilität verwendet; dieses Projekt steht in keiner Verbindung zu Let's Encrypt / ISRG.
