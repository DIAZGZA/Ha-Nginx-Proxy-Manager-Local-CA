# Aiuto / FAQ

[🇪🇸 Español](faq.md) · [🇬🇧 English](faq.en.md) · [🇫🇷 Français](faq.fr.md) · **🇮🇹 Italiano** · [🇩🇪 Deutsch](faq.de.md) · [🇵🇹 Português](faq.pt.md)


### Non riesco ad aprire l'interfaccia sulla porta 81
Verifica che l'app sia avviata e che le porte 80, 81 e 443 siano libere sull'host. Se
il nginx integrato di HA le occupa, disattivalo.

### Continua a comparire l'avviso «non sicuro» con la CA locale
Manca installare e **fidarsi** del certificato radice `ca.crt` su quel dispositivo,
oppure il nome che digiti non corrisponde a `local_ca_domains`/`local_ca_ips`, oppure
il tuo DNS non risolve quel nome verso NPM. Vedi il [manuale della CA locale](ca-local.it.md).

### La Smart TV mostra ancora l'avviso
Molte Smart TV **non** permettono di installare una CA personalizzata. Per la TV usa
un dominio pubblico con Let's Encrypt.

### Android non si fida del certificato
Da Android 7 solo le app che lo consentono (Chrome, l'app Home Assistant…) si fidano
delle CA utente; altre app possono rifiutarlo.

### Posso usare questa app e l'originale insieme?
No: entrambe usano le porte 80/81/443 e condividono `/ssl/nginxproxymanager`. Vedi la
sezione migrazione nel README dell'app stabile.

### Il rinnovo automatico di Let's Encrypt non funziona dopo l'import
Importando con **NPM Export Import**, i certificati Let's Encrypt vengono ripristinati
come certificati personalizzati. Elimina la voce ripristinata e richiedi il
certificato in NPM per riavere il rinnovo automatico.

### Dove sono i backup di NPM Export Import?
In `/share/npm-export-import/`, raggiungibili dalle app Samba o SSH.

### La `ca.key` è inclusa nei backup?
Sì. Proteggili: chi ha quella chiave può impersonare siti per i tuoi dispositivi.
