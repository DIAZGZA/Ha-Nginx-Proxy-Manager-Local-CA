# Ayuda / Preguntas frecuentes

**🇪🇸 Español** · [🇬🇧 English](faq.en.md) · [🇫🇷 Français](faq.fr.md) · [🇮🇹 Italiano](faq.it.md) · [🇩🇪 Deutsch](faq.de.md) · [🇵🇹 Português](faq.pt.md)


### No puedo abrir la interfaz en el puerto 81
Comprueba que la app está iniciada y que los puertos 80, 81 y 443 están libres en el
host. Si el nginx integrado de Home Assistant los ocupa, desactívalo.

### Sigue saliendo el aviso de «no es seguro» con la CA local
Falta instalar y **confiar** el certificado raíz `ca.crt` en ese dispositivo, o el
nombre que escribes no coincide con `local_ca_domains`/`local_ca_ips`, o tu DNS no
resuelve ese nombre hacia NPM. Revisa el [manual de la CA local](ca-local.md).

### En la Smart TV sigue el aviso
Muchas Smart TV **no** permiten instalar una CA propia. Para la TV usa un dominio
público con Let's Encrypt.

### En Android no confía en el certificado
Desde Android 7 solo las apps que lo permiten (Chrome, la app de Home Assistant…)
confían en CA de usuario; otras apps pueden seguir rechazándolo.

### ¿Puedo tener esta app y la original a la vez?
No: ambas usan los puertos 80/81/443 y comparten `/ssl/nginxproxymanager`. Mira la
sección de migración en el README de la app estable.

### La renovación automática de Let's Encrypt no funciona tras importar
Al importar con **NPM Export Import**, los certificados de Let's Encrypt se restauran
como certificados personalizados. Borra la entrada restaurada y vuelve a pedir el
certificado desde NPM para recuperar la renovación automática.

### ¿Dónde están las copias de NPM Export Import?
En `/share/npm-export-import/`, accesible desde las apps de Samba o SSH.

### ¿Se guarda la `ca.key` en las copias de seguridad?
Sí. Protégelas: quien tenga esa clave puede suplantar sitios ante tus dispositivos.
