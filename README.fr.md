# Nginx Proxy Manager avec CA locale

<p align="center"><img src="logo.png" alt="Nginx Proxy Manager Local CA" width="640"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · **🇫🇷 Français** · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

[![Ajouter le dépôt à Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FDIAZGZA%2FHa-Nginx-Proxy-Manager-Local-CA)

Application **Nginx Proxy Manager** pour Home Assistant avec une **autorité de
certification (CA) locale** optionnelle, pour que les services présents
uniquement sur ton réseau (`ha.casa.lan`, `192.168.1.10`…) utilisent HTTPS
**sans avertissement du navigateur**. Let's Encrypt continue de fonctionner
normalement pour les domaines publics.

Maintenu par [DIAZGZA](https://github.com/DIAZGZA). Basé sur
[SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager).

## Ajouter ce dépôt à Home Assistant

Clique sur le bouton ci-dessus, ou manuellement :

1. Va dans **Paramètres → Boutique de modules**.
2. Clique sur le menu (⋮) en haut à droite et choisis **Dépôts**.
3. Ajoute cette URL :

   ```text
   https://github.com/DIAZGZA/Ha-Nginx-Proxy-Manager-Local-CA
   ```

4. L'app apparaîtra dans la boutique sous **Nginx Proxy Manager (Local CA)**.

## À quoi sert la CA locale ?

Beaucoup de services et d'appareils n'existent qu'à l'intérieur de ton réseau
(IP `192.168.x.x`, noms `.lan`) et ne peuvent pas obtenir de certificat Let's
Encrypt. En activant la **CA locale**, le module crée ta propre autorité de
certification et émet des certificats pour ces noms/IP, afin de les ouvrir en
**HTTPS sans l'avertissement « non sécurisé »** — une fois que tu installes le
**certificat racine** de ta CA sur tes appareils (PC, mobile). Pour les domaines
publics, Let's Encrypt fonctionne comme avant.

> Remarque : les appareils qui **ne peuvent pas** installer une CA personnalisée
> (p. ex. beaucoup de Smart TV) afficheront encore un avertissement ; pour
> ceux-là, utilise un domaine public avec Let's Encrypt.

## Venant de l'app d'origine

C'est une app **distincte** dans Home Assistant : elle ne remplace ni ne met à
jour une installation existante de Nginx Proxy Manager, et **les deux ne peuvent
pas tourner en même temps** (ports 80, 81 et 443). Voir
[Migration](./nginx-proxy-manager/README.fr.md).

## Documentation

- [Nginx Proxy Manager (Local CA)](./nginx-proxy-manager/README.fr.md)
- [Nginx Proxy Manager (Local CA, beta)](./nginx-proxy-manager-beta/README.fr.md)
- [Nginx Proxy Manager (Local CA, dev)](./nginx-proxy-manager-dev/README.fr.md)
- [NPM Export Import](./npm-export-import/README.fr.md)
- 📖 Manuels et aide → [DOCS.fr.md](DOCS.fr.md)

## Licence

MIT — voir [LICENSE](./LICENSE)

## Marques

Le logo Let's Encrypt est une marque d'ISRG (Internet Security Research Group), utilisée ici uniquement pour indiquer la compatibilité ; ce projet n'est pas affilié à Let's Encrypt / ISRG.
