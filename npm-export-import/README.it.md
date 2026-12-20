# NPM Export Import

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · **🇮🇹 Italiano** · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

Esegui backup e ripristino della configurazione del tuo
[Nginx Proxy Manager](https://nginxproxymanager.com/) da un'interfaccia web integrata.
I file di esportazione sono salvati come JSON nella cartella condivisa di Home
Assistant `/share/npm-export-import/`.

## Cosa viene esportato / importato

| Entità | Esporta | Importa | Note |
| --- | --- | --- | --- |
| Host di proxy | Sì | Sì | Configurazione completa, incl. Nginx personalizzato |
| Host di reindirizzamento | Sì | Sì | |
| Stream TCP/UDP | Sì | Sì | |
| Liste di accesso | Sì | Sì | Auth base HTTP + regole IP |
| Certificati SSL (Let's Encrypt) | Sì | Sì | Ripristinati come certificati personalizzati — vedi nota |
| Certificati SSL (personalizzati/caricati) | No | No | Salvati fuori dal volume condiviso |
| Utenti | No | No | L'API di NPM non può creare utenti con password nota |

## Configurazione

Le connessioni ai server NPM si gestiscono nella scheda **Configuration**. Ogni
server richiede nome, URL, utente e password. Puoi aggiungerne vari e scegliere
l'istanza con cui lavorare dai menu **Source Server** e **Target Server** nella
scheda delle operazioni.

## Uso

Apri l'interfaccia dalla barra laterale di Home Assistant o dalla pagina dell'app.

### Esportare

Premi **Export Now**. L'app si autentica su NPM, scarica tutta la configurazione e
scrive un file JSON con marca temporale:

```text
/share/npm-export-import/npm-export-20260101T120000Z.json
```

### Importare

I file già esportati compaiono nella sezione **Import**. Premi **Import** accanto a
quello da ripristinare. L'import segue quest'ordine per preservare i riferimenti:

1. Certificati SSL (dai file esportati)
2. Liste di accesso
3. Host di proxy (con gli ID di lista e certificato rimappati)
4. Host di reindirizzamento
5. Stream

**Importante:** l'import crea nuove voci — non controlla i duplicati. Eseguilo su
un'istanza NPM nuova o già svuotata.

## Note sui certificati SSL

Questa app e l'app `nginx-proxy-manager` mappano il volume condiviso `/ssl/` di HA.
L'app NPM salva i file Let's Encrypt (chiavi private incluse) in
`/ssl/nginxproxymanager/live/npm-{id}/`, quindi questa app può farne il backup.

All'import, i certificati Let's Encrypt vengono ripristinati come **certificati
personalizzati (caricati)**. Questo significa:

- Il certificato e la chiave privata sono ripristinati e funzionano subito
- **Il rinnovo automatico via Let's Encrypt non funzionerà** per la voce ripristinata
- Dopo la migrazione, elimina la voce ripristinata e richiedi un nuovo certificato
  Let's Encrypt per ogni dominio dall'interfaccia NPM

I certificati personalizzati (caricati a mano in NPM) vivono nel volume dati privato
dell'app NPM, non accessibile ad altre app. Non possono essere esportati e vanno
ricaricati a mano dopo la migrazione.

## Backup della config dei server

NPM Export Import esporta e importa anche le tue connessioni server (URL, utenti,
password) per migrare o fare backup con facilità.

### Esportare la config dei server

1. Apri l'app e vai alla scheda **Configuration**
2. Scorri a **Server Config Backup → Export**
3. (Opzionale) Aggiungi un'etichetta (es. "casa", "prima-della-migrazione")
4. (Opzionale) Inserisci una password per cifrare l'export con AES-256-GCM
5. Premi **Export Server Config** — un JSON viene salvato in `/share/npm-export-import/`
6. Premi il link del nome per scaricarlo

**Nota di sicurezza:** esportare senza password include le credenziali in chiaro.
Usa la cifratura se il file sarà salvato o inviato su canali non affidabili.

### Importare la config dei server

1. Vai a **Configuration → Server Config Backup → Import**
2. Scegli un file esportato dal menu (o caricane uno — vedi sotto)
3. (Opzionale) Inserisci la password se il file è cifrato
4. Scegli la modalità di import:
   - **Merge** (predefinito) — aggiunge i nuovi server; salta quelli con nome già esistente
   - **Replace all** — elimina tutti i server attuali e importa la lista del file
5. Premi **Import Server Config**
6. Conferma il numero di server importati/saltati

### Caricare un file di config dei server

Se hai un file sul computer (es. da un export precedente):

1. Vai a **Configuration → Server Config Backup → Upload**
2. Premi **Choose File** e scegli un `.json`
3. Premi **Upload File**
4. Il file compare subito nel selettore di import

## Dove finiscono i file

Gli export finiscono in `/share/npm-export-import/` sull'host HA, accessibili via:

- **App Samba** — vai alla cartella `share`
- **App SSH** — `/share/npm-export-import/`
