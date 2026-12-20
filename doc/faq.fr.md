# Aide / FAQ

[🇪🇸 Español](faq.md) · [🇬🇧 English](faq.en.md) · **🇫🇷 Français** · [🇮🇹 Italiano](faq.it.md) · [🇩🇪 Deutsch](faq.de.md) · [🇵🇹 Português](faq.pt.md)


### Je ne peux pas ouvrir l'interface sur le port 81
Vérifie que l'app est démarrée et que les ports 80, 81 et 443 sont libres sur l'hôte.
Si le nginx intégré de HA les occupe, désactive-le.

### L'avertissement « non sécurisé » persiste avec la CA locale
Il reste à installer et **faire confiance** au certificat racine `ca.crt` sur cet
appareil, ou le nom que tu tapes ne correspond pas à `local_ca_domains`/`local_ca_ips`,
ou ton DNS ne résout pas ce nom vers NPM. Voir le [manuel de la CA locale](ca-local.fr.md).

### Ma Smart TV affiche encore l'avertissement
Beaucoup de Smart TV **ne peuvent pas** installer de CA personnalisée. Pour la TV,
utilise un domaine public avec Let's Encrypt.

### Android ne fait pas confiance au certificat
Depuis Android 7, seules les apps qui l'acceptent (Chrome, l'app Home Assistant…)
font confiance aux CA utilisateur ; d'autres apps peuvent le refuser.

### Puis-je lancer cette app et l'originale en même temps ?
Non : les deux utilisent les ports 80/81/443 et partagent `/ssl/nginxproxymanager`.
Voir la section migration dans le README de l'app stable.

### Le renouvellement auto Let's Encrypt ne marche pas après un import
À l'import avec **NPM Export Import**, les certificats Let's Encrypt sont restaurés
comme certificats personnalisés. Supprime l'entrée restaurée et redemande le
certificat dans NPM pour récupérer le renouvellement auto.

### Où sont les sauvegardes de NPM Export Import ?
Dans `/share/npm-export-import/`, accessible depuis les apps Samba ou SSH.

### La `ca.key` est-elle incluse dans les sauvegardes ?
Oui. Protège-les : qui a cette clé peut usurper des sites pour tes appareils.
