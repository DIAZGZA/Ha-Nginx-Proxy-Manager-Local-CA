# NPM Export Import

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

**🇪🇸 Español** · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

Haz copia de seguridad y restaura la configuración de tu
[Nginx Proxy Manager](https://nginxproxymanager.com/) desde una interfaz web. Los
archivos de exportación se guardan como JSON en la carpeta compartida de Home
Assistant `/share/npm-export-import/`.

## Qué se exporta / importa

| Entidad | Exporta | Importa | Notas |
| --- | --- | --- | --- |
| Hosts de proxy | Sí | Sí | Configuración completa, incl. Nginx personalizado |
| Hosts de redirección | Sí | Sí | |
| Streams TCP/UDP | Sí | Sí | |
| Listas de acceso | Sí | Sí | Auth básica HTTP + reglas de IP |
| Certificados SSL (Let's Encrypt) | Sí | Sí | Se restauran como certificados personalizados — ver nota |
| Certificados SSL (personalizados/subidos) | No | No | Se guardan fuera del volumen compartido |
| Usuarios | No | No | La API de NPM no permite crear usuarios con contraseña conocida |

## Configuración

Las conexiones a servidores NPM se gestionan en la pestaña **Configuration** de la
interfaz. Cada servidor necesita nombre, URL, usuario y contraseña. Puedes añadir
varios y elegir con qué instancia trabajar en los desplegables **Source Server** y
**Target Server** de la pestaña de operaciones.

## Uso

Abre la interfaz desde la barra lateral de Home Assistant o desde la página de la app.

### Exportar

Pulsa **Export Now**. La app se autentica en NPM, descarga toda la configuración y
escribe un JSON con marca de tiempo:

```text
/share/npm-export-import/npm-export-20260101T120000Z.json
```

### Importar

Los archivos ya exportados aparecen en la sección **Import**. Pulsa **Import** junto al
que quieras restaurar. La importación respeta este orden para mantener las referencias:

1. Certificados SSL (de los archivos exportados)
2. Listas de acceso
3. Hosts de proxy (con los IDs de lista y certificado remapeados)
4. Hosts de redirección
5. Streams

**Importante:** la importación crea entradas nuevas, no comprueba duplicados.
Úsala contra una instancia de NPM nueva o ya vaciada.

## Notas sobre certificados SSL

Esta app y la app `nginx-proxy-manager` mapean el volumen compartido `/ssl/` de HA. La
app de NPM guarda los archivos de Let's Encrypt (incluidas las claves privadas) en
`/ssl/nginxproxymanager/live/npm-{id}/`, por lo que esta app puede copiarlos.

Al importar, los certificados de Let's Encrypt se restauran como **certificados
personalizados (subidos)**. Esto significa:

- El certificado y la clave se restauran completos y funcionan de inmediato
- **La renovación automática por Let's Encrypt no funcionará** para esa entrada
- Tras migrar, conviene borrar la entrada restaurada y volver a pedir un certificado
  de Let's Encrypt nuevo para cada dominio desde la interfaz de NPM

Los certificados personalizados (subidos a mano a NPM) se guardan en el volumen de
datos privado de la app de NPM, que no es accesible para otras apps. No se pueden
exportar y hay que volver a subirlos a mano tras la migración.

## Copia de la configuración de servidores

NPM Export Import también permite exportar e importar tus conexiones de servidor (URL,
usuarios, contraseñas) para migrar o respaldar con facilidad.

### Exportar la configuración de servidores

1. Abre la app y ve a la pestaña **Configuration**
2. Baja a **Server Config Backup → Export**
3. (Opcional) Añade una etiqueta para identificar la copia (p. ej. "casa", "antes-de-migrar")
4. (Opcional) Pon una contraseña para cifrar la exportación con AES-256-GCM
5. Pulsa **Export Server Config** — se genera un JSON en `/share/npm-export-import/`
6. Pulsa el enlace del nombre para descargar el archivo

**Nota de seguridad:** exportar sin contraseña incluye las credenciales en texto plano.
Usa cifrado si el archivo se va a guardar o enviar por canales no fiables.

### Importar la configuración de servidores

1. Ve a **Configuration → Server Config Backup → Import**
2. Elige un archivo exportado del desplegable (o súbelo — ver abajo)
3. (Opcional) Pon la contraseña si el archivo está cifrado
4. Elige el modo de importación:
   - **Merge** (por defecto) — añade servidores nuevos; omite los que ya existan por nombre
   - **Replace all** — borra todos los servidores actuales e importa la lista del archivo
5. Pulsa **Import Server Config**
6. Confirma el número de servidores importados/omitidos

### Subir un archivo de configuración de servidores

Si tienes un archivo en tu ordenador (p. ej. de una exportación anterior):

1. Ve a **Configuration → Server Config Backup → Upload**
2. Pulsa **Choose File** y elige un `.json`
3. Pulsa **Upload File**
4. El archivo aparece al momento en el selector de importación

## Dónde quedan los archivos

Las exportaciones caen en `/share/npm-export-import/` del host de HA, accesible vía:

- **App de Samba** — navega a la carpeta `share`
- **App de SSH** — `/share/npm-export-import/`
