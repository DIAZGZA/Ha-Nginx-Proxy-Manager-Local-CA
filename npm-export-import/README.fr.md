# NPM Export Import

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · **🇫🇷 Français** · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

Sauvegarde et restaure la configuration de ton
[Nginx Proxy Manager](https://nginxproxymanager.com/) via une interface web intégrée.
Les fichiers d'export sont stockés en JSON dans le dossier partagé de Home Assistant
`/share/npm-export-import/`.

## Ce qui est exporté / importé

| Entité | Export | Import | Notes |
| --- | --- | --- | --- |
| Hôtes de proxy | Oui | Oui | Config complète, y compris Nginx personnalisé |
| Hôtes de redirection | Oui | Oui | |
| Flux TCP/UDP | Oui | Oui | |
| Listes d'accès | Oui | Oui | Auth basique HTTP + règles IP |
| Certificats SSL (Let's Encrypt) | Oui | Oui | Restaurés comme certificats personnalisés — voir note |
| Certificats SSL (personnalisés/téléversés) | Non | Non | Stockés hors du volume partagé |
| Utilisateurs | Non | Non | L'API NPM ne peut pas créer d'utilisateurs avec mot de passe connu |

## Configuration

Les connexions aux serveurs NPM se gèrent dans l'onglet **Configuration**. Chaque
serveur a besoin d'un nom, d'une URL, d'un identifiant et d'un mot de passe. Tu peux
en ajouter plusieurs et choisir l'instance via les menus **Source Server** et
**Target Server** de l'onglet des opérations.

## Utilisation

Ouvre l'interface depuis la barre latérale de Home Assistant ou la page de l'app.

### Exporter

Clique sur **Export Now**. L'app s'authentifie sur NPM, récupère toute la
configuration et écrit un fichier JSON horodaté :

```text
/share/npm-export-import/npm-export-20260101T120000Z.json
```

### Importer

Les fichiers déjà exportés apparaissent dans la section **Import**. Clique sur
**Import** à côté de celui à restaurer. L'import suit cet ordre pour préserver les
références :

1. Certificats SSL (depuis les fichiers exportés)
2. Listes d'accès
3. Hôtes de proxy (avec les ID de liste et de certificat remappés)
4. Hôtes de redirection
5. Flux

**Important :** l'import crée de nouvelles entrées — il ne vérifie pas les doublons.
Lance-le sur une instance NPM neuve ou déjà vidée.

## Notes sur les certificats SSL

Cette app et l'app `nginx-proxy-manager` mappent le volume partagé `/ssl/` de HA.
L'app NPM stocke les fichiers Let's Encrypt (clés privées comprises) dans
`/ssl/nginxproxymanager/live/npm-{id}/`, donc cette app peut les sauvegarder.

À l'import, les certificats Let's Encrypt sont restaurés comme **certificats
personnalisés (téléversés)**. Cela signifie :

- Le certificat et la clé privée sont restaurés et fonctionnent aussitôt
- **Le renouvellement auto via Let's Encrypt ne marchera pas** pour l'entrée restaurée
- Après migration, supprime l'entrée restaurée et redemande un certificat Let's
  Encrypt neuf pour chaque domaine dans l'interface NPM

Les certificats personnalisés (téléversés à la main dans NPM) vivent dans le volume de
données privé de l'app NPM, inaccessible aux autres apps. Ils ne peuvent pas être
exportés et doivent être re-téléversés à la main après migration.

## Sauvegarde de la config des serveurs

NPM Export Import exporte et importe aussi tes connexions serveur (URL, identifiants,
mots de passe) pour migrer ou sauvegarder facilement.

### Exporter la config des serveurs

1. Ouvre l'app et va dans l'onglet **Configuration**
2. Descends à **Server Config Backup → Export**
3. (Optionnel) Ajoute une étiquette (p. ex. "maison", "avant-migration")
4. (Optionnel) Saisis un mot de passe pour chiffrer l'export en AES-256-GCM
5. Clique sur **Export Server Config** — un JSON est enregistré dans `/share/npm-export-import/`
6. Clique sur le lien du nom pour le télécharger

**Note de sécurité :** exporter sans mot de passe inclut les identifiants en clair.
Utilise le chiffrement si le fichier est stocké ou envoyé par des canaux non fiables.

### Importer la config des serveurs

1. Va dans **Configuration → Server Config Backup → Import**
2. Choisis un fichier exporté dans le menu (ou téléverse-le — voir plus bas)
3. (Optionnel) Saisis le mot de passe si le fichier est chiffré
4. Choisis le mode d'import :
   - **Merge** (défaut) — ajoute les nouveaux serveurs ; ignore ceux dont le nom existe déjà
   - **Replace all** — supprime tous les serveurs actuels et importe la liste du fichier
5. Clique sur **Import Server Config**
6. Confirme le nombre de serveurs importés/ignorés

### Téléverser un fichier de config des serveurs

Si tu as un fichier sur ton ordinateur (p. ex. d'un export précédent) :

1. Va dans **Configuration → Server Config Backup → Upload**
2. Clique sur **Choose File** et choisis un `.json`
3. Clique sur **Upload File**
4. Le fichier apparaît aussitôt dans le sélecteur d'import

## Où atterrissent les fichiers

Les exports atterrissent dans `/share/npm-export-import/` sur l'hôte HA, accessibles via :

- **App Samba** — va dans le dossier `share`
- **App SSH** — `/share/npm-export-import/`
