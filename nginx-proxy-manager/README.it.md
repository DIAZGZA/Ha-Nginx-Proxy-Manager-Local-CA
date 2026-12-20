# Nginx Proxy Manager (CA locale)

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · **🇮🇹 Italiano** · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

Esponi i tuoi servizi in modo facile e sicuro con la bella interfaccia web di Nginx.
Questa app esegue direttamente l'**immagine ufficiale** [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager).

## Caratteristiche

- SSL gratuito con Let's Encrypt (sfide HTTP-01 e DNS-01)
- Reverse proxy con posizioni personalizzate, supporto websocket e liste di accesso
- Host di reindirizzamento e di errore 404
- Interfaccia web sulla porta 81
- **CA locale opzionale** per dare HTTPS ai servizi della tua rete (vedi sotto)

## Porte

| Porta | Protocollo | Descrizione             |
| ----- | ---------- | ----------------------- |
| 80    | TCP        | Traffico HTTP del proxy |
| 81    | TCP        | Interfaccia di amministrazione |
| 443   | TCP        | Traffico HTTPS del proxy |

## Primo accesso

All'avvio, apri l'amministrazione su `http://<ip-del-tuo-ha>:81` e segui la
procedura di registrazione/accesso dell'attuale Nginx Proxy Manager.

## Persistenza dei dati

Il database e la configurazione di NPM sono salvati in `/data` e persistono tra
riavvii e aggiornamenti.

I certificati Let's Encrypt sono salvati in `/ssl/nginxproxymanager` (la cartella
SSL condivisa di HA), raggiungibili dalle altre app che mappano `ssl`:

```text
/ssl/nginxproxymanager/live/npm-1/fullchain.pem
/ssl/nginxproxymanager/live/npm-1/privkey.pem
```

## Autorità di Certificazione locale (opzionale)

Dà **HTTPS senza avvisi del browser** ai servizi che vivono solo nella tua rete
(`ha.casa.lan`, `192.168.1.10`…), dove Let's Encrypt non arriva.

| Opzione | Descrizione |
| --- | --- |
| `local_ca` | Attiva la CA locale (predefinito `false`) |
| `local_ca_name` | Nome mostrato sul certificato radice |
| `local_ca_domains` | Nomi del certificato server, es. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | Indirizzi IP del certificato server |
| `local_ca_cert_days` | Validità del certificato server, max. 825 (limite Apple) |
| `local_ca_constraint_domain` | Opzionale, es. `casa.lan`: limita la CA a esso e agli IPv4 privati (fissato alla creazione) |
| `local_ca_npm_cert_id` | Opzionale. ID di un certificato personalizzato NPM da tenere aggiornato |

A ogni avvio l'app crea la CA una volta ed emette o rinnova il certificato server
(se manca, se cambiano i suoi nomi, o se scade entro 30 giorni). File in
`/ssl/local-ca` (raggiungibili dalle app Samba o SSH):

- `ca.crt` / `ca.cer` — certificato radice da installare sui tuoi dispositivi (PEM / DER)
- `server.crt` / `server.key` — certificato e chiave per NPM
- `ca.key` — **tienila privata**: chi la possiede può impersonare qualsiasi sito per
  i tuoi dispositivi. È inclusa nei backup di Home Assistant

### Usarlo in NPM

1. In NPM, **SSL Certificates → Add SSL Certificate → Custom**, carica `server.crt`
   come *Certificate* e `server.key` come *Certificate Key*.
2. Annota l'ID del certificato (nell'URL o nella lista) e mettilo in
   `local_ca_npm_cert_id`. Da quel momento, i rinnovi vengono copiati al riavvio.
3. Scegli quel certificato nei tuoi host di proxy.

### Fidarsi della CA sui tuoi dispositivi

- **iPhone / iPad**: apri `ca.crt` (AirDrop, File o Safari), installa il profilo in
  *Impostazioni → Profilo scaricato*, poi attivalo in
  *Impostazioni → Generali → Info → Impostazioni di fiducia dei certificati*.
- **Android**: *Impostazioni → Sicurezza → Crittografia e credenziali → Installa un
  certificato → Certificato CA*. Da Android 7 solo le app che lo consentono (Chrome,
  l'app Home Assistant…) si fidano delle CA utente.
- **Windows**: doppio clic su `ca.cer` → *Installa certificato* →
  *Autorità di certificazione radice attendibili*.
- **macOS**: aggiungi `ca.crt` al portachiavi *Sistema* e impostalo su *Fidati sempre*.

Il tuo DNS (router o Home Assistant) deve risolvere quei nomi verso l'host NPM.

> La CA locale **non aiuta** i dispositivi che non permettono di installare una CA
> personalizzata (es. molte Smart TV); per quelli, usa un dominio pubblico con
> Let's Encrypt.

## Migrare dall'app originale

Home Assistant la tratta come un'app diversa con i propri dati privati. Entrambe
condividono `/ssl/nginxproxymanager` per i file Let's Encrypt, quindi non
configurarla da zero mentre ci sono i vecchi certificati. Il modo più pulito è
clonare i dati della vecchia app:

1. Fai un backup completo di Home Assistant.
2. Aggiungi questo repository e installa l'app, **senza avviarla**.
3. Ferma la vecchia app e disattiva il suo *Avvio all'accensione*.
4. Con *Advanced SSH & Web Terminal* (modalità protezione disattivata), esegui,
   sostituendo gli slug con quelli mostrati nella pagina di ogni app:

```sh
   docker run --rm -v /mnt/data/supervisor/addons/data:/d alpine sh -c \
     'rm -rf /d/NEW_SLUG/* && cp -a /d/OLD_SLUG/. /d/NEW_SLUG/'
   ```

   Esempio: `OLD_SLUG` = `8b619a59_nginx-proxy-manager` (app originale).

5. Avvia la nuova app e controlla host e certificati. Quando tutto funziona,
   disinstalla la vecchia e riattiva la modalità protezione.

## Aggiornare

Aggiorna l'app dall'interfaccia di Home Assistant quando esce una nuova versione. I
tuoi dati, configurazione e certificati vivono in `/data`, quindi persistono. Dopo
l'aggiornamento, verifica che: (1) l'app si avvii, (2) l'amministrazione risponda
sulla porta 81, e (3) host, certificati e impostazioni ci siano ancora.

## Note

- Le porte 80 e 443 devono essere libere sull'host — disattiva il nginx integrato di HA se le occupa.
- Questa app **non** usa un'immagine base di HA; usa direttamente l'immagine ufficiale NPM.

## Crediti

Basato su [SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager) (licenza MIT) ed
esegue l'immagine ufficiale [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager). L'icona e il logo di
questo repository sono opera originale di DIAZGZA. Il logo Let's Encrypt è un marchio di ISRG (Internet Security Research Group), usato qui solo per indicare la compatibilità; questo progetto non è affiliato a Let's Encrypt / ISRG.
