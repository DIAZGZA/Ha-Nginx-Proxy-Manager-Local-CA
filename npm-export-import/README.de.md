# NPM Export Import

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · **🇩🇪 Deutsch** · [🇵🇹 Português](README.pt.md)

Sichere und stelle die Konfiguration deines
[Nginx Proxy Manager](https://nginxproxymanager.com/) über eine eingebaute
Weboberfläche wieder her. Export-Dateien liegen als JSON im gemeinsamen
Home-Assistant-Ordner `/share/npm-export-import/`.

## Was exportiert / importiert wird

| Objekt | Export | Import | Hinweise |
| --- | --- | --- | --- |
| Proxy-Hosts | Ja | Ja | Vollständige Konfiguration inkl. eigenem Nginx |
| Weiterleitungs-Hosts | Ja | Ja | |
| TCP/UDP-Streams | Ja | Ja | |
| Zugriffslisten | Ja | Ja | HTTP-Basic-Auth + IP-Regeln |
| SSL-Zertifikate (Let's Encrypt) | Ja | Ja | Als eigene Zertifikate wiederhergestellt — siehe Hinweis |
| SSL-Zertifikate (eigene/hochgeladen) | Nein | Nein | Außerhalb des gemeinsamen Volumes gespeichert |
| Benutzer | Nein | Nein | Die NPM-API kann keine Benutzer mit bekanntem Passwort anlegen |

## Konfiguration

NPM-Serververbindungen werden im Tab **Configuration** verwaltet. Jeder Server
braucht Name, URL, Benutzer und Passwort. Du kannst mehrere hinzufügen und über die
Dropdowns **Source Server** und **Target Server** im Operations-Tab wählen.

## Verwendung

Öffne die Oberfläche über die Home-Assistant-Seitenleiste oder die Add-on-Seite.

### Exportieren

Klicke **Export Now**. Die App meldet sich bei NPM an, holt die gesamte
Konfiguration und schreibt eine JSON-Datei mit Zeitstempel:

```text
/share/npm-export-import/npm-export-20260101T120000Z.json
```

### Importieren

Bereits exportierte Dateien erscheinen im Abschnitt **Import**. Klicke **Import**
neben der gewünschten. Der Import läuft in dieser Reihenfolge, um Verweise zu erhalten:

1. SSL-Zertifikate (aus den exportierten Dateien)
2. Zugriffslisten
3. Proxy-Hosts (mit neu zugeordneten Listen- und Zertifikat-IDs)
4. Weiterleitungs-Hosts
5. Streams

**Wichtig:** Import legt neue Einträge an — er prüft nicht auf Duplikate. Führe ihn
auf einer frischen oder bereits geleerten NPM-Instanz aus.

## Hinweise zu SSL-Zertifikaten

Diese App und die App `nginx-proxy-manager` mappen HAs gemeinsames `/ssl/`-Volume.
Die NPM-App speichert Let's-Encrypt-Dateien (inkl. privater Schlüssel) in
`/ssl/nginxproxymanager/live/npm-{id}/`, sodass diese App sie sichern kann.

Beim Import werden Let's-Encrypt-Zertifikate als **eigene (hochgeladene)
Zertifikate** wiederhergestellt. Das bedeutet:

- Zertifikat und privater Schlüssel sind vollständig wiederhergestellt und sofort nutzbar
- **Die automatische Erneuerung über Let's Encrypt funktioniert nicht** für den Eintrag
- Lösche nach der Migration den wiederhergestellten Eintrag und fordere in der
  NPM-Oberfläche je Domain ein frisches Let's-Encrypt-Zertifikat an

Eigene Zertifikate (manuell in NPM hochgeladen) liegen im privaten Daten-Volume der
NPM-App, für andere Apps nicht erreichbar. Sie lassen sich nicht exportieren und
müssen nach der Migration manuell neu hochgeladen werden.

## Backup der Server-Konfiguration

NPM Export Import exportiert und importiert auch deine Serververbindungen (URLs,
Benutzer, Passwörter) für einfache Migration oder Backup.

### Server-Konfiguration exportieren

1. Öffne die App und gehe zum Tab **Configuration**
2. Scrolle zu **Server Config Backup → Export**
3. (Optional) Füge ein Label hinzu (z. B. "home-lab", "vor-migration")
4. (Optional) Gib ein Passwort ein, um den Export mit AES-256-GCM zu verschlüsseln
5. Klicke **Export Server Config** — eine JSON-Datei wird in `/share/npm-export-import/` gespeichert
6. Klicke auf den Dateinamen-Link zum Herunterladen

**Sicherheitshinweis:** Ein Export ohne Passwort enthält die Zugangsdaten im Klartext.
Nutze Verschlüsselung, wenn die Datei gespeichert oder über unsichere Kanäle gesendet wird.

### Server-Konfiguration importieren

1. Gehe zu **Configuration → Server Config Backup → Import**
2. Wähle eine exportierte Datei aus dem Dropdown (oder lade eine hoch — siehe unten)
3. (Optional) Gib das Passwort ein, falls die Datei verschlüsselt ist
4. Wähle den Import-Modus:
   - **Merge** (Standard) — fügt neue Server hinzu; überspringt bereits vorhandene Namen
   - **Replace all** — löscht alle aktuellen Server und importiert die Liste der Datei
5. Klicke **Import Server Config**
6. Bestätige die Zahl der importierten/übersprungenen Server

### Server-Konfigurationsdatei hochladen

Wenn du eine Datei auf dem Rechner hast (z. B. aus einem früheren Export):

1. Gehe zu **Configuration → Server Config Backup → Upload**
2. Klicke **Choose File** und wähle eine `.json`
3. Klicke **Upload File**
4. Die Datei erscheint sofort im Import-Auswahlfeld

## Wo die Dateien landen

Exporte landen in `/share/npm-export-import/` auf dem HA-Host, erreichbar über:

- **Samba-Add-on** — zum Ordner `share` navigieren
- **SSH-Add-on** — `/share/npm-export-import/`
