# Manuale della CA locale

[🇪🇸 Español](ca-local.md) · [🇬🇧 English](ca-local.en.md) · [🇫🇷 Français](ca-local.fr.md) · **🇮🇹 Italiano** · [🇩🇪 Deutsch](ca-local.de.md) · [🇵🇹 Português](ca-local.pt.md)


L'**Autorità di Certificazione (CA) locale** dà **HTTPS senza avvisi del browser** ai servizi che vivono solo nella tua rete (`ha.casa.lan`, `192.168.1.10`…), dove Let's Encrypt non può emettere certificati. I domini pubblici continuano a usare Let's Encrypt come sempre.

## Quando usarla

- Hai servizi raggiungibili solo tramite IP privato o nomi `.lan` interni.
- Vuoi HTTPS nella rete locale senza lucchetto rotto o avviso «non sicuro».
- Puoi installare un certificato radice sui dispositivi da cui ti connetti.

## Attivarla passo passo

1. Nell'app, apri **Configuration** e imposta `local_ca: true`.
2. Compila `local_ca_name`, `local_ca_domains` e/o `local_ca_ips`.
3. Salva e riavvia l'app. A ogni avvio la CA viene creata una volta e il certificato server viene emesso o rinnovato (se manca, se cambiano i suoi nomi, o se scade entro 30 giorni).

## Opzioni

| Opzione | Descrizione |
| --- | --- |
| `local_ca` | Attiva la CA locale (predefinito `false`) |
| `local_ca_name` | Nome mostrato sul certificato radice |
| `local_ca_domains` | Nomi del certificato server, es. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | Indirizzi IP del certificato server |
| `local_ca_cert_days` | Validità del certificato server, max. 825 (limite Apple) |
| `local_ca_constraint_domain` | Opzionale, es. `casa.lan`: limita la CA a esso e agli IPv4 privati (fissato alla creazione) |
| `local_ca_npm_cert_id` | Opzionale. ID di un certificato personalizzato NPM da tenere aggiornato |

## File generati

In `/ssl/local-ca` (raggiungibili dalle app Samba o SSH):

- `ca.crt` / `ca.cer` — certificato radice da installare sui tuoi dispositivi (PEM / DER)
- `server.crt` / `server.key` — certificato e chiave per NPM
- `ca.key` — **tienila privata**: chi la possiede può impersonare qualsiasi sito per i tuoi dispositivi. È inclusa nei backup di Home Assistant

## Usarlo in NPM

1. In NPM, **SSL Certificates → Add SSL Certificate → Custom**, carica `server.crt` come *Certificate* e `server.key` come *Certificate Key*.
2. Annota l'ID del certificato (nell'URL o nella lista) e mettilo in `local_ca_npm_cert_id`. Da quel momento, i rinnovi vengono copiati al riavvio.
3. Scegli quel certificato nei tuoi host di proxy.

## Fidarsi della CA sui tuoi dispositivi

- **iPhone / iPad**: apri `ca.crt`, installa il profilo in *Impostazioni → Profilo scaricato*, poi attivalo in *Impostazioni → Generali → Info → Impostazioni di fiducia dei certificati*.
- **Android**: *Impostazioni → Sicurezza → Crittografia e credenziali → Installa un certificato → Certificato CA*. Da Android 7 solo le app che lo consentono si fidano delle CA utente.
- **Windows**: doppio clic su `ca.cer` → *Installa certificato* → *Autorità di certificazione radice attendibili*.
- **macOS**: aggiungi `ca.crt` al portachiavi *Sistema* e impostalo su *Fidati sempre*.

## DNS

Il tuo DNS (router o Home Assistant) deve risolvere quei nomi verso l'host NPM, così il certificato corrisponde al nome che digiti nel browser.

## Limiti

La CA locale **non aiuta** i dispositivi che non permettono di installare una CA personalizzata (es. molte Smart TV): lì l'avviso resterà. Per quelli, usa un dominio pubblico con Let's Encrypt.
