# Nginx Proxy Manager con CA locale

<p align="center"><img src="logo.png" alt="Nginx Proxy Manager Local CA" width="640"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · **🇮🇹 Italiano** · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

[![Aggiungi il repository a Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FDIAZGZA%2FHa-Nginx-Proxy-Manager-Local-CA)

App **Nginx Proxy Manager** per Home Assistant con un'**Autorità di
Certificazione (CA) locale** opzionale, così che i servizi presenti solo nella
tua rete (`ha.casa.lan`, `192.168.1.10`…) usino HTTPS **senza avvisi del
browser**. Let's Encrypt continua a funzionare come sempre per i domini pubblici.

Mantenuto da [DIAZGZA](https://github.com/DIAZGZA). Basato su
[SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager).

## Aggiungere questo repository a Home Assistant

Premi il pulsante qui sopra, oppure a mano:

1. Vai su **Impostazioni → Store dei componenti aggiuntivi**.
2. Premi il menu (⋮) in alto a destra e scegli **Repository**.
3. Aggiungi questo URL:

   ```text
   https://github.com/DIAZGZA/Ha-Nginx-Proxy-Manager-Local-CA
   ```

4. L'app apparirà nello store come **Nginx Proxy Manager (Local CA)**.

## A cosa serve la CA locale?

Molti servizi e dispositivi esistono solo dentro la tua rete (IP `192.168.x.x`,
nomi `.lan`) e non possono ottenere un certificato Let's Encrypt. Attivando la
**CA locale**, il componente crea una tua Autorità di Certificazione ed emette
certificati per quei nomi/IP, così li apri in **HTTPS senza l'avviso «non
sicuro»** — una volta installato il **certificato radice** della tua CA sui tuoi
dispositivi (PC, telefono). Per i domini pubblici, Let's Encrypt funziona come
prima.

> Nota: i dispositivi che **non** permettono di installare una CA personalizzata
> (es. molte Smart TV) mostreranno ancora l'avviso; per quelli, usa un dominio
> pubblico con Let's Encrypt.

## Venendo dall'app originale

È un'app **separata** in Home Assistant: non sostituisce né aggiorna
un'installazione esistente di Nginx Proxy Manager, e **le due non possono girare
contemporaneamente** (porte 80, 81 e 443). Vedi
[Migrazione](./nginx-proxy-manager/README.it.md).

## Documentazione

- [Nginx Proxy Manager (Local CA)](./nginx-proxy-manager/README.it.md)
- [Nginx Proxy Manager (Local CA, beta)](./nginx-proxy-manager-beta/README.it.md)
- [Nginx Proxy Manager (Local CA, dev)](./nginx-proxy-manager-dev/README.it.md)
- [NPM Export Import](./npm-export-import/README.it.md)
- 📖 Manuali e aiuto → [DOCS.it.md](DOCS.it.md)

## Licenza

MIT — vedi [LICENSE](./LICENSE)

## Marchi

Il logo Let's Encrypt è un marchio di ISRG (Internet Security Research Group), usato qui solo per indicare la compatibilità; questo progetto non è affiliato a Let's Encrypt / ISRG.
