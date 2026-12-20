# Nginx Proxy Manager (CA locale)

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · **🇫🇷 Français** · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

Expose tes services simplement et en sécurité avec la jolie interface web de Nginx.
Cette app exécute directement l'**image officielle** [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager).

## Fonctionnalités

- SSL gratuit via Let's Encrypt (défis HTTP-01 et DNS-01)
- Proxy inverse avec emplacements personnalisés, support websocket et listes d'accès
- Hôtes de redirection et d'erreur 404
- Interface web sur le port 81
- **CA locale optionnelle** pour donner du HTTPS aux services de ton réseau (voir plus bas)

## Ports

| Port | Protocole | Description              |
| ---- | --------- | ------------------------ |
| 80   | TCP       | Trafic HTTP du proxy     |
| 81   | TCP       | Interface d'administration |
| 443  | TCP       | Trafic HTTPS du proxy    |

## Premier accès

Au démarrage, ouvre l'administration sur `http://<ip-de-ton-ha>:81` et suis le
processus d'inscription/connexion du Nginx Proxy Manager actuel.

## Persistance des données

La base de données et la configuration de NPM sont stockées dans `/data` et
persistent entre les redémarrages et les mises à jour.

Les certificats Let's Encrypt sont stockés dans `/ssl/nginxproxymanager` (le
répertoire SSL partagé de HA), accessibles aux autres apps qui mappent `ssl` :

```text
/ssl/nginxproxymanager/live/npm-1/fullchain.pem
/ssl/nginxproxymanager/live/npm-1/privkey.pem
```

## Autorité de certification locale (optionnelle)

Donne du **HTTPS sans avertissement du navigateur** aux services qui n'existent que
sur ton réseau (`ha.casa.lan`, `192.168.1.10`…), là où Let's Encrypt ne peut rien.

| Option | Description |
| --- | --- |
| `local_ca` | Active la CA locale (par défaut `false`) |
| `local_ca_name` | Nom affiché sur le certificat racine |
| `local_ca_domains` | Noms du certificat serveur, p. ex. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | Adresses IP du certificat serveur |
| `local_ca_cert_days` | Validité du certificat serveur, max. 825 (limite Apple) |
| `local_ca_constraint_domain` | Optionnel, p. ex. `casa.lan` : limite la CA à lui et aux IPv4 privées (fixé à la création) |
| `local_ca_npm_cert_id` | Optionnel. ID d'un certificat personnalisé NPM à tenir à jour |

À chaque démarrage l'app crée la CA une fois et émet ou renouvelle le certificat
serveur (s'il manque, si ses noms changent, ou s'il expire sous 30 jours). Fichiers
dans `/ssl/local-ca` (accessibles depuis les apps Samba ou SSH) :

- `ca.crt` / `ca.cer` — certificat racine à installer sur tes appareils (PEM / DER)
- `server.crt` / `server.key` — certificat et clé pour NPM
- `ca.key` — **garde-la privée** : qui la possède peut usurper n'importe quel site
  pour tes appareils. Elle est incluse dans les sauvegardes de Home Assistant

### L'utiliser dans NPM

1. Dans NPM, **SSL Certificates → Add SSL Certificate → Custom**, téléverse
   `server.crt` comme *Certificate* et `server.key` comme *Certificate Key*.
2. Note l'ID du certificat (dans l'URL ou la liste) et mets-le dans
   `local_ca_npm_cert_id`. Ensuite, les renouvellements sont copiés au redémarrage.
3. Choisis ce certificat dans tes hôtes de proxy.

### Faire confiance à la CA sur tes appareils

- **iPhone / iPad** : ouvre `ca.crt` (AirDrop, Fichiers ou Safari), installe le profil
  dans *Réglages → Profil téléchargé*, puis active-le dans
  *Réglages → Général → Informations → Réglages de confiance des certificats*.
- **Android** : *Paramètres → Sécurité → Chiffrement et identifiants → Installer un
  certificat → Certificat CA*. Depuis Android 7, seules les apps qui l'acceptent
  (Chrome, l'app Home Assistant…) font confiance aux CA utilisateur.
- **Windows** : double-clic sur `ca.cer` → *Installer le certificat* →
  *Autorités de certification racines de confiance*.
- **macOS** : ajoute `ca.crt` au trousseau *Système* et mets-le sur *Toujours approuver*.

Ton DNS (routeur ou Home Assistant) doit résoudre ces noms vers l'hôte NPM.

> La CA locale **n'aide pas** les appareils qui ne peuvent pas installer de CA
> personnalisée (p. ex. beaucoup de Smart TV) ; pour ceux-là, utilise un domaine
> public avec Let's Encrypt.

## Migrer depuis l'app d'origine

Home Assistant la traite comme une app différente avec ses propres données privées.
Les deux partagent `/ssl/nginxproxymanager` pour les fichiers Let's Encrypt, donc ne
la configure pas de zéro tant que les anciens certificats sont là. Le plus propre est
de cloner les données de l'ancienne app :

1. Fais une sauvegarde complète de Home Assistant.
2. Ajoute ce dépôt et installe l'app, **sans la démarrer**.
3. Arrête l'ancienne app et désactive son *Démarrer au boot*.
4. Avec *Advanced SSH & Web Terminal* (mode protection désactivé), exécute, en
   remplaçant les slugs par ceux affichés sur la page de chaque app :

```sh
   docker run --rm -v /mnt/data/supervisor/addons/data:/d alpine sh -c \
     'rm -rf /d/NEW_SLUG/* && cp -a /d/OLD_SLUG/. /d/NEW_SLUG/'
   ```

   Exemple : `OLD_SLUG` = `8b619a59_nginx-proxy-manager` (app d'origine).

5. Démarre la nouvelle app et vérifie hôtes et certificats. Quand tout marche,
   désinstalle l'ancienne et réactive le mode protection.

## Mise à jour

Mets l'app à jour depuis l'interface de Home Assistant à chaque nouvelle version. Tes
données, configuration et certificats vivent dans `/data`, donc ils persistent. Après
la mise à jour, vérifie que : (1) l'app démarre, (2) l'administration répond sur le
port 81, et (3) tes hôtes, certificats et réglages sont toujours là.

## Notes

- Les ports 80 et 443 doivent être libres sur l'hôte — désactive le nginx intégré de HA s'il les occupe.
- Cette app **n'utilise pas** d'image de base HA ; elle utilise directement l'image officielle NPM.

## Crédits

Basé sur [SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager) (licence MIT) et
exécute l'image officielle [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager). L'icône et le logo de
ce dépôt sont des créations originales de DIAZGZA. Le logo Let's Encrypt est une marque d'ISRG (Internet Security Research Group), utilisée ici uniquement pour indiquer la compatibilité ; ce projet n'est pas affilié à Let's Encrypt / ISRG.
