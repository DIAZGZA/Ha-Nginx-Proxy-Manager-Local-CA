# Nginx Proxy Manager con CA local

<p align="center"><img src="logo.png" alt="Nginx Proxy Manager Local CA" width="640"></p>

**🇪🇸 Español** · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · [🇵🇹 Português](README.pt.md)

[![Añadir repositorio a Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FDIAZGZA%2FHa-Nginx-Proxy-Manager-Local-CA)

App de **Nginx Proxy Manager** para Home Assistant con una **Autoridad de
Certificación (CA) local** opcional, para que los servicios que solo viven en tu
red (`ha.casa.lan`, `192.168.1.10`…) usen HTTPS **sin avisos del navegador**.
Let's Encrypt sigue funcionando con normalidad para los dominios públicos.

Mantenido por [DIAZGZA](https://github.com/DIAZGZA). Basado en
[SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager).

## Añadir este repositorio a Home Assistant

Pulsa el botón de arriba, o a mano:

1. Ve a **Ajustes → Tienda de complementos**.
2. Pulsa el menú (⋮) arriba a la derecha y elige **Repositorios**.
3. Añade esta URL:

   ```text
   https://github.com/DIAZGZA/Ha-Nginx-Proxy-Manager-Local-CA
   ```

4. La app aparecerá en la tienda como **Nginx Proxy Manager (Local CA)**.

## ¿Para qué sirve la CA local?

Muchos servicios y cacharros solo existen dentro de tu red (IPs `192.168.x.x`,
nombres `.lan`) y no pueden obtener un certificado de Let's Encrypt. Al activar
la **CA local**, el complemento crea tu propia Autoridad de Certificación y emite
certificados para esos nombres/IP, de modo que los abres por **HTTPS sin el aviso
de «no seguro»** —una vez instalas el **certificado raíz** de tu CA en tus equipos
(PC, móvil). Para dominios públicos, Let's Encrypt sigue igual.

> Nota: los dispositivos que **no** permiten instalar una CA propia (p. ej. muchas
> Smart TV) seguirán mostrando aviso; para esos, usa un dominio público con
> Let's Encrypt.

## Viniendo de la app original

Es una app **independiente** en Home Assistant: no reemplaza ni actualiza una
instalación existente de Nginx Proxy Manager, y **ambas no pueden ejecutarse a la
vez** (puertos 80, 81 y 443). Consulta
[Migración](./nginx-proxy-manager/README.md).

## Documentación

- [Nginx Proxy Manager (Local CA)](./nginx-proxy-manager/README.md)
- [Nginx Proxy Manager (Local CA, beta)](./nginx-proxy-manager-beta/README.md)
- [Nginx Proxy Manager (Local CA, dev)](./nginx-proxy-manager-dev/README.md)
- [NPM Export Import](./npm-export-import/README.md)
- 📖 Manuales y ayuda → [DOCS.md](DOCS.md)

## Licencia

MIT — ver [LICENSE](./LICENSE)

## Marcas

El logo de Let's Encrypt es una marca de ISRG (Internet Security Research Group), usada aquí solo para indicar compatibilidad; este proyecto no está afiliado a Let's Encrypt / ISRG.
