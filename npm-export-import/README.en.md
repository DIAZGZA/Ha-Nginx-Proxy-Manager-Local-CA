# NPM Export Import

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

[🇪🇸 Español](README.md) · **🇬🇧 English** · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

Back up and restore your [Nginx Proxy Manager](https://nginxproxymanager.com/)
configuration via a built-in web UI. Export files are stored as JSON in Home
Assistant's shared `/share/npm-export-import/` folder.

## What gets exported / imported

| Entity | Exported | Imported | Notes |
| --- | --- | --- | --- |
| Proxy Hosts | Yes | Yes | Full config including custom Nginx |
| Redirection Hosts | Yes | Yes | |
| TCP/UDP Streams | Yes | Yes | |
| Access Lists | Yes | Yes | HTTP Basic Auth + IP rules |
| SSL Certificates (Let's Encrypt) | Yes | Yes | Restored as custom certs — see note |
| SSL Certificates (custom/uploaded) | No | No | Stored outside the shared volume |
| Users | No | No | NPM API cannot create users with known passwords |

## Configuration

NPM server connections are managed in the UI's **Configuration** tab. Each server
needs a name, URL, username, and password. You can add several and pick which
instance to work with via the **Source Server** and **Target Server** dropdowns on
the Operations tab.

## Usage

Open the UI from the Home Assistant sidebar or the add-on page.

### Export

Click **Export Now**. The app authenticates to NPM, fetches all configuration, and
writes a timestamped JSON file:

```text
/share/npm-export-import/npm-export-20260101T120000Z.json
```

### Import

Previously exported files appear in the **Import** section. Click **Import** next to
the one you want to restore. Import runs in this order to preserve references:

1. SSL certificates (from exported cert files)
2. Access lists
3. Proxy hosts (with remapped access list and certificate IDs)
4. Redirection hosts
5. Streams

**Important:** import creates new entries — it does not check for duplicates. Run it
against a fresh or already-cleared NPM instance.

## SSL certificate notes

This add-on and the `nginx-proxy-manager` add-on both map HA's shared `/ssl/` volume.
The NPM add-on stores Let's Encrypt files (including private keys) at
`/ssl/nginxproxymanager/live/npm-{id}/`, so this add-on can back them up.

On import, Let's Encrypt certificates are restored as **custom (uploaded)
certificates**. This means:

- The cert and private key are fully restored and work immediately
- **Auto-renewal via Let's Encrypt will not work** for the restored entry
- After migration, delete the restored entry and re-request a fresh Let's Encrypt
  certificate for each domain in the NPM UI

Custom certificates (manually uploaded to NPM) live in the NPM add-on's private data
volume, not accessible to other add-ons. These cannot be exported and must be
re-uploaded manually after migration.

## Server config backup

NPM Export Import also exports and imports your server connections (URLs, usernames,
passwords) for easy migration or backup.

### Export server config

1. Open the app and go to the **Configuration** tab
2. Scroll to **Server Config Backup → Export**
3. (Optional) Add a label to identify the backup (e.g. "home-lab", "before-migration")
4. (Optional) Enter a password to encrypt the export with AES-256-GCM
5. Click **Export Server Config** — a JSON file is saved to `/share/npm-export-import/`
6. Click the filename link to download it

**Security note:** exporting without a password includes credentials in plaintext JSON.
Use encryption if the file will be stored or sent over untrusted channels.

### Import server config

1. Go to **Configuration → Server Config Backup → Import**
2. Select a previously exported file from the dropdown (or upload one — see below)
3. (Optional) Enter the password if the file is encrypted
4. Choose the import mode:
   - **Merge** (default) — adds new servers; skips any whose name already exists
   - **Replace all** — deletes all current servers and imports the file's list
5. Click **Import Server Config**
6. Confirm the count of imported/skipped servers

### Upload a server config file

If you have a file on your computer (e.g. from a previous export):

1. Go to **Configuration → Server Config Backup → Upload**
2. Click **Choose File** and select a `.json`
3. Click **Upload File**
4. The file appears immediately in the import selector

## Where the files land

Exports land in `/share/npm-export-import/` on the HA host, reachable via:

- **Samba add-on** — browse to the `share` folder
- **SSH add-on** — `/share/npm-export-import/`
