# Manual de la CA local

**🇪🇸 Español** · [🇬🇧 English](ca-local.en.md) · [🇫🇷 Français](ca-local.fr.md) · [🇮🇹 Italiano](ca-local.it.md) · [🇩🇪 Deutsch](ca-local.de.md) · [🇵🇹 Português](ca-local.pt.md)


La **Autoridad de Certificación (CA) local** da **HTTPS sin avisos del navegador** a
los servicios que solo viven en tu red (`ha.casa.lan`, `192.168.1.10`…), donde Let's
Encrypt no puede emitir certificados. Para los dominios públicos sigue usándose Let's
Encrypt con normalidad.

## Cuándo usarla

- Tienes servicios accesibles solo por IP privada o por nombres `.lan` internos.
- Quieres HTTPS en la red local sin el candado roto ni el aviso de «no es seguro».
- Puedes instalar un certificado raíz en los dispositivos desde los que accedes.

## Activarla paso a paso

1. En la app, abre **Configuración** y pon `local_ca: true`.
2. Rellena `local_ca_name`, `local_ca_domains` y/o `local_ca_ips`.
3. Guarda y reinicia la app. En cada arranque se crea la CA una vez y se emite o
   renueva el certificado de servidor (si falta, cambian sus nombres o caduca en
   menos de 30 días).

## Opciones

| Opción | Descripción |
| --- | --- |
| `local_ca` | Activa la CA local (por defecto `false`) |
| `local_ca_name` | Nombre que aparece en el certificado raíz |
| `local_ca_domains` | Nombres del certificado de servidor, p. ej. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | Direcciones IP del certificado de servidor |
| `local_ca_cert_days` | Validez del certificado de servidor, máx. 825 (límite de Apple) |
| `local_ca_constraint_domain` | Opcional, p. ej. `casa.lan`: limita la CA a él y a IPv4 privadas (fijo al crearla) |
| `local_ca_npm_cert_id` | Opcional. ID de un certificado personalizado de NPM a mantener actualizado |

## Archivos generados

En `/ssl/local-ca` (accesibles desde las apps de Samba o SSH):

- `ca.crt` / `ca.cer` — certificado raíz para instalar en tus dispositivos (PEM / DER)
- `server.crt` / `server.key` — certificado y clave para NPM
- `ca.key` — **mantenla privada**: quien la tenga puede suplantar cualquier web ante
  tus dispositivos. Se incluye en las copias de seguridad de Home Assistant

## Usarla en NPM

1. En NPM, **SSL Certificates → Add SSL Certificate → Custom**, sube `server.crt`
   como *Certificate* y `server.key` como *Certificate Key*.
2. Apunta el ID del certificado (en la URL o en la lista) y ponlo en
   `local_ca_npm_cert_id`. Desde entonces, las renovaciones se copian solas al reiniciar.
3. Elige ese certificado en tus hosts de proxy.

## Confiar en la CA en tus dispositivos

- **iPhone / iPad**: abre `ca.crt`, instala el perfil en *Ajustes → Perfil descargado*
  y actívalo en *Ajustes → General → Información → Ajustes de confianza del certificado*.
- **Android**: *Ajustes → Seguridad → Cifrado y credenciales → Instalar un certificado
  → Certificado CA*. Desde Android 7, solo las apps que lo permiten confían en CA de usuario.
- **Windows**: doble clic en `ca.cer` → *Instalar certificado* → *Entidades de
  certificación raíz de confianza*.
- **macOS**: añade `ca.crt` al llavero *Sistema* y ponlo en *Confiar siempre*.

## DNS

Tu DNS (router o Home Assistant) debe resolver esos nombres hacia el host de NPM, para
que el certificado coincida con el nombre que escribes en el navegador.

## Límites

La CA local **no sirve** para dispositivos que no permiten instalar una CA propia
(p. ej. muchas Smart TV): ahí seguirá el aviso. Para esos casos, usa un dominio
público con Let's Encrypt.
