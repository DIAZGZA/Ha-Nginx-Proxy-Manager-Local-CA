# Manuel de la CA locale

[🇪🇸 Español](ca-local.md) · [🇬🇧 English](ca-local.en.md) · **🇫🇷 Français** · [🇮🇹 Italiano](ca-local.it.md) · [🇩🇪 Deutsch](ca-local.de.md) · [🇵🇹 Português](ca-local.pt.md)


L'**autorité de certification (CA) locale** donne du **HTTPS sans avertissement du navigateur** aux services qui n'existent que sur ton réseau (`ha.casa.lan`, `192.168.1.10`…), là où Let's Encrypt ne peut pas émettre de certificats. Les domaines publics continuent d'utiliser Let's Encrypt normalement.

## Quand l'utiliser

- Tu as des services accessibles seulement par IP privée ou par noms `.lan` internes.
- Tu veux du HTTPS sur le réseau local sans cadenas cassé ni avertissement « non sécurisé ».
- Tu peux installer un certificat racine sur les appareils depuis lesquels tu te connectes.

## L'activer étape par étape

1. Dans l'app, ouvre **Configuration** et mets `local_ca: true`.
2. Renseigne `local_ca_name`, `local_ca_domains` et/ou `local_ca_ips`.
3. Enregistre et redémarre l'app. À chaque démarrage la CA est créée une fois et le certificat serveur est émis ou renouvelé (s'il manque, si ses noms changent, ou s'il expire sous 30 jours).

## Options

| Option | Description |
| --- | --- |
| `local_ca` | Active la CA locale (par défaut `false`) |
| `local_ca_name` | Nom affiché sur le certificat racine |
| `local_ca_domains` | Noms du certificat serveur, p. ex. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | Adresses IP du certificat serveur |
| `local_ca_cert_days` | Validité du certificat serveur, max. 825 (limite Apple) |
| `local_ca_constraint_domain` | Optionnel, p. ex. `casa.lan` : limite la CA à lui et aux IPv4 privées (fixé à la création) |
| `local_ca_npm_cert_id` | Optionnel. ID d'un certificat personnalisé NPM à tenir à jour |

## Fichiers générés

Dans `/ssl/local-ca` (accessibles depuis les apps Samba ou SSH) :

- `ca.crt` / `ca.cer` — certificat racine à installer sur tes appareils (PEM / DER)
- `server.crt` / `server.key` — certificat et clé pour NPM
- `ca.key` — **garde-la privée** : qui la possède peut usurper n'importe quel site pour tes appareils. Elle est incluse dans les sauvegardes de Home Assistant

## L'utiliser dans NPM

1. Dans NPM, **SSL Certificates → Add SSL Certificate → Custom**, téléverse `server.crt` comme *Certificate* et `server.key` comme *Certificate Key*.
2. Note l'ID du certificat (dans l'URL ou la liste) et mets-le dans `local_ca_npm_cert_id`. Ensuite, les renouvellements sont copiés au redémarrage.
3. Choisis ce certificat dans tes hôtes de proxy.

## Faire confiance à la CA sur tes appareils

- **iPhone / iPad**: ouvre `ca.crt`, installe le profil dans *Réglages → Profil téléchargé*, puis active-le dans *Réglages → Général → Informations → Réglages de confiance des certificats*.
- **Android**: *Paramètres → Sécurité → Chiffrement et identifiants → Installer un certificat → Certificat CA*. Depuis Android 7, seules les apps qui l'acceptent font confiance aux CA utilisateur.
- **Windows**: double-clic sur `ca.cer` → *Installer le certificat* → *Autorités de certification racines de confiance*.
- **macOS**: ajoute `ca.crt` au trousseau *Système* et mets-le sur *Toujours approuver*.

## DNS

Ton DNS (routeur ou Home Assistant) doit résoudre ces noms vers l'hôte NPM, pour que le certificat corresponde au nom que tu tapes dans le navigateur.

## Limites

La CA locale **n'aide pas** les appareils qui ne peuvent pas installer de CA personnalisée (p. ex. beaucoup de Smart TV) : l'avertissement y restera. Pour ceux-là, utilise un domaine public avec Let's Encrypt.
