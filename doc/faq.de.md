# Hilfe / FAQ

[🇪🇸 Español](faq.md) · [🇬🇧 English](faq.en.md) · [🇫🇷 Français](faq.fr.md) · [🇮🇹 Italiano](faq.it.md) · **🇩🇪 Deutsch** · [🇵🇹 Português](faq.pt.md)


### Ich kann die Oberfläche auf Port 81 nicht öffnen
Prüfe, ob die App gestartet ist und die Ports 80, 81 und 443 auf dem Host frei sind.
Falls HAs eingebautes nginx sie belegt, deaktiviere es.

### Die „nicht sicher"-Warnung erscheint weiter mit der lokalen CA
Das Stammzertifikat `ca.crt` muss auf dem Gerät noch installiert und **als
vertrauenswürdig** markiert werden, oder der eingegebene Name passt nicht zu
`local_ca_domains`/`local_ca_ips`, oder dein DNS löst den Namen nicht auf NPM auf.
Siehe das [Handbuch der lokalen CA](ca-local.de.md).

### Mein Smart-TV zeigt die Warnung weiter
Viele Smart-TVs **können keine** eigene CA installieren. Nutze für den TV eine
öffentliche Domain mit Let's Encrypt.

### Android vertraut dem Zertifikat nicht
Seit Android 7 vertrauen nur Apps, die es zulassen (Chrome, die Home-Assistant-App…),
Benutzer-CAs; andere Apps können es weiterhin ablehnen.

### Kann ich diese App und die Original-App gleichzeitig betreiben?
Nein: beide nutzen die Ports 80/81/443 und teilen `/ssl/nginxproxymanager`. Siehe den
Migrationsabschnitt im README der stabilen App.

### Die Let's-Encrypt-Auto-Erneuerung geht nach dem Import nicht
Beim Import mit **NPM Export Import** werden Let's-Encrypt-Zertifikate als eigene
Zertifikate wiederhergestellt. Lösche den wiederhergestellten Eintrag und fordere das
Zertifikat in NPM neu an, um die Auto-Erneuerung zurückzubekommen.

### Wo liegen die NPM-Export-Import-Backups?
In `/share/npm-export-import/`, erreichbar über die Samba- oder SSH-App.

### Ist `ca.key` in den Backups enthalten?
Ja. Schütze sie: wer diesen Schlüssel hat, kann Websites für deine Geräte vortäuschen.
