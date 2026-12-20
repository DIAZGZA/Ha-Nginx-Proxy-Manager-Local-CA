# Nginx Proxy Manager (CA local)

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

**🇪🇸 Español** · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

Expón tus servicios de forma fácil y segura con la bonita interfaz web de Nginx.
Esta app ejecuta directamente la **imagen oficial** [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager).

## Características

- SSL gratis con Let's Encrypt (desafíos HTTP-01 y DNS-01)
- Proxy inverso con ubicaciones personalizadas, soporte websocket y listas de acceso
- Hosts de redirección y de error 404
- Interfaz web en el puerto 81
- **CA local opcional** para dar HTTPS a los servicios de tu red (ver abajo)

## Puertos

| Puerto | Protocolo | Descripción             |
| ------ | --------- | ----------------------- |
| 80     | TCP       | Tráfico HTTP del proxy  |
| 81     | TCP       | Interfaz de administración |
| 443    | TCP       | Tráfico HTTPS del proxy |

## Primer acceso

Cuando arranque, abre la administración en `http://<ip-de-tu-ha>:81` y sigue el
proceso de alta/inicio de sesión del Nginx Proxy Manager actual.

## Persistencia de datos

La base de datos y la configuración de NPM se guardan en `/data` y se mantienen
entre reinicios y actualizaciones.

Los certificados de Let's Encrypt se guardan en `/ssl/nginxproxymanager` (el
directorio SSL compartido de HA), accesibles para otras apps que mapeen `ssl`:

```text
/ssl/nginxproxymanager/live/npm-1/fullchain.pem
/ssl/nginxproxymanager/live/npm-1/privkey.pem
```

## Autoridad de Certificación local (opcional)

Da **HTTPS sin avisos del navegador** a los servicios que solo viven en tu red
(`ha.casa.lan`, `192.168.1.10`…), donde Let's Encrypt no llega.

| Opción | Descripción |
| --- | --- |
| `local_ca` | Activa la CA local (por defecto `false`) |
| `local_ca_name` | Nombre que aparece en el certificado raíz |
| `local_ca_domains` | Nombres del certificado de servidor, p. ej. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | Direcciones IP del certificado de servidor |
| `local_ca_cert_days` | Validez del certificado de servidor, máx. 825 (límite de Apple) |
| `local_ca_constraint_domain` | Opcional, p. ej. `casa.lan`: limita la CA a él y a IPv4 privadas (fijo al crearla) |
| `local_ca_npm_cert_id` | Opcional. ID de un certificado personalizado de NPM a mantener actualizado |

En cada arranque la app crea la CA una vez y emite o renueva el certificado de
servidor (si falta, cambian sus nombres o caduca en menos de 30 días). Archivos
en `/ssl/local-ca` (accesibles desde las apps de Samba o SSH):

- `ca.crt` / `ca.cer` — certificado raíz para instalar en tus dispositivos (PEM / DER)
- `server.crt` / `server.key` — certificado y clave para NPM
- `ca.key` — **mantenla privada**: quien la tenga puede suplantar cualquier web
  ante tus dispositivos. Se incluye en las copias de seguridad de Home Assistant

### Usarlo en NPM

1. En NPM, **SSL Certificates → Add SSL Certificate → Custom**, sube `server.crt`
   como *Certificate* y `server.key` como *Certificate Key*.
2. Apunta el ID del certificado (en la URL o en la lista) y ponlo en
   `local_ca_npm_cert_id`. Desde entonces, las renovaciones se copian solas al reiniciar.
3. Elige ese certificado en tus hosts de proxy.

### Confiar en la CA en tus dispositivos

- **iPhone / iPad**: abre `ca.crt` (AirDrop, Archivos o Safari), instala el perfil en
  *Ajustes → Perfil descargado* y actívalo en
  *Ajustes → General → Información → Ajustes de confianza del certificado*.
- **Android**: *Ajustes → Seguridad → Cifrado y credenciales → Instalar un certificado
  → Certificado CA*. Desde Android 7, solo las apps que lo permiten (Chrome, la app de
  Home Assistant…) confían en CA de usuario.
- **Windows**: doble clic en `ca.cer` → *Instalar certificado* →
  *Entidades de certificación raíz de confianza*.
- **macOS**: añade `ca.crt` al llavero *Sistema* y ponlo en *Confiar siempre*.

Tu DNS (router o Home Assistant) debe resolver esos nombres hacia el host de NPM.

> La CA local **no sirve** para dispositivos que no permiten instalar una CA propia
> (p. ej. muchas Smart TV); para esos, usa un dominio público con Let's Encrypt.

## Migrar desde la app original

Home Assistant la trata como una app distinta con sus propios datos privados. Ambas
comparten `/ssl/nginxproxymanager` para los archivos de Let's Encrypt, así que no la
configures de cero mientras estén los certificados antiguos. Lo más limpio es clonar
los datos de la app antigua:

1. Haz una copia de seguridad completa de Home Assistant.
2. Añade este repositorio e instala la app, **sin arrancarla**.
3. Detén la app antigua y quita su *Iniciar al arrancar*.
4. Con *Advanced SSH & Web Terminal* (modo protección desactivado), ejecuta,
   sustituyendo los slugs por los de la página de cada app:

```sh
   docker run --rm -v /mnt/data/supervisor/addons/data:/d alpine sh -c \
     'rm -rf /d/NEW_SLUG/* && cp -a /d/OLD_SLUG/. /d/NEW_SLUG/'
   ```

   Ejemplo: `OLD_SLUG` = `8b619a59_nginx-proxy-manager` (app original).

5. Arranca la nueva app y revisa hosts y certificados. Cuando todo funcione,
   desinstala la antigua y vuelve a activar el modo protección.

## Actualizar

Actualiza la app desde la interfaz de Home Assistant cuando se publique una versión
nueva. Tus datos, configuración y certificados viven en `/data`, así que se mantienen.
Tras actualizar, comprueba que: (1) la app arranca, (2) la administración responde en
el puerto 81, y (3) siguen tus hosts, certificados y ajustes.

## Notas

- Los puertos 80 y 443 deben estar libres en el host: desactiva el nginx integrado de HA si los ocupa.
- Esta app **no** usa una imagen base de HA; usa la imagen oficial de NPM directamente.

## Créditos

Basado en [SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager) (licencia MIT) y
ejecuta la imagen oficial [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager). El icono y el logo de
este repositorio son propios de DIAZGZA. El logo de Let's Encrypt es una marca de ISRG (Internet Security Research Group), usada aquí solo para indicar compatibilidad; este proyecto no está afiliado a Let's Encrypt / ISRG.
