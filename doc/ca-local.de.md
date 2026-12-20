# Handbuch der lokalen CA

[🇪🇸 Español](ca-local.md) · [🇬🇧 English](ca-local.en.md) · [🇫🇷 Français](ca-local.fr.md) · [🇮🇹 Italiano](ca-local.it.md) · **🇩🇪 Deutsch** · [🇵🇹 Português](ca-local.pt.md)


Die **lokale Zertifizierungsstelle (CA)** gibt **HTTPS ohne Browser-Warnungen** für Dienste, die nur im LAN leben (`ha.casa.lan`, `192.168.1.10`…), wo Let's Encrypt keine Zertifikate ausstellen kann. Öffentliche Domains nutzen weiterhin Let's Encrypt wie gewohnt.

## Wann sie sinnvoll ist

- Du hast Dienste, die nur über private IP oder interne `.lan`-Namen erreichbar sind.
- Du willst HTTPS im LAN ohne kaputtes Schloss oder „nicht sicher"-Warnung.
- Du kannst ein Stammzertifikat auf den Geräten installieren, von denen du zugreifst.

## Schritt für Schritt aktivieren

1. Öffne in der App **Configuration** und setze `local_ca: true`.
2. Fülle `local_ca_name`, `local_ca_domains` und/oder `local_ca_ips` aus.
3. Speichern und App neu starten. Bei jedem Start wird die CA einmal erstellt und das Serverzertifikat ausgestellt oder erneuert (wenn es fehlt, sich die Namen ändern oder es in unter 30 Tagen abläuft).

## Optionen

| Option | Beschreibung |
| --- | --- |
| `local_ca` | Aktiviert die lokale CA (Standard `false`) |
| `local_ca_name` | Name auf dem Stammzertifikat |
| `local_ca_domains` | Namen für das Serverzertifikat, z. B. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | IP-Adressen für das Serverzertifikat |
| `local_ca_cert_days` | Gültigkeit des Serverzertifikats, max. 825 (Apple-Limit) |
| `local_ca_constraint_domain` | Optional, z. B. `casa.lan`: beschränkt die CA darauf und auf private IPv4 (bei Erstellung fixiert) |
| `local_ca_npm_cert_id` | Optional. ID eines eigenen NPM-Zertifikats, das aktuell gehalten wird |

## Erzeugte Dateien

In `/ssl/local-ca` (über die Samba- oder SSH-App erreichbar):

- `ca.crt` / `ca.cer` — Stammzertifikat zum Installieren auf deinen Geräten (PEM / DER)
- `server.crt` / `server.key` — Zertifikat und Schlüssel für NPM
- `ca.key` — **privat halten**: wer ihn hat, kann jede Website für deine Geräte vortäuschen. Er ist in Home-Assistant-Backups enthalten

## In NPM verwenden

1. In NPM, **SSL Certificates → Add SSL Certificate → Custom**, lade `server.crt` als *Certificate* und `server.key` als *Certificate Key* hoch.
2. Notiere die Zertifikat-ID (in der URL oder der Liste) und trage sie in `local_ca_npm_cert_id` ein. Ab dann werden Erneuerungen beim Neustart kopiert.
3. Wähle dieses Zertifikat in deinen Proxy-Hosts.

## Der CA auf deinen Geräten vertrauen

- **iPhone / iPad**: öffne `ca.crt`, installiere das Profil in *Einstellungen → Profil geladen*, aktiviere es dann in *Einstellungen → Allgemein → Info → Vertrauenseinstellungen für Zertifikate*.
- **Android**: *Einstellungen → Sicherheit → Verschlüsselung & Anmeldedaten → Zertifikat installieren → CA-Zertifikat*. Seit Android 7 vertrauen nur Apps, die es zulassen, Benutzer-CAs.
- **Windows**: Doppelklick auf `ca.cer` → *Zertifikat installieren* → *Vertrauenswürdige Stammzertifizierungsstellen*.
- **macOS**: füge `ca.crt` zum Schlüsselbund *System* hinzu und setze ihn auf *Immer vertrauen*.

## DNS

Dein DNS (Router oder Home Assistant) muss diese Namen auf den NPM-Host auflösen, damit das Zertifikat zum Namen passt, den du im Browser eingibst.

## Grenzen

Die lokale CA **hilft nicht** bei Geräten, die keine eigene CA installieren können (z. B. viele Smart-TVs): die Warnung bleibt dort. Nutze für diese eine öffentliche Domain mit Let's Encrypt.
