# Nginx Proxy Manager com CA local

<p align="center"><img src="logo.png" alt="Nginx Proxy Manager Local CA" width="640"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · **🇵🇹 Português**

[![Adicionar repositório ao Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FDIAZGZA%2FHa-Nginx-Proxy-Manager-Local-CA)

App **Nginx Proxy Manager** para Home Assistant com uma **Autoridade de
Certificação (CA) local** opcional, para que os serviços que só existem na tua
rede (`ha.casa.lan`, `192.168.1.10`…) usem HTTPS **sem avisos do navegador**.
O Let's Encrypt continua a funcionar normalmente para os domínios públicos.

Mantido por [DIAZGZA](https://github.com/DIAZGZA). Baseado em
[SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager).

## Adicionar este repositório ao Home Assistant

Carrega no botão acima, ou à mão:

1. Vai a **Definições → Loja de suplementos**.
2. Carrega no menu (⋮) no canto superior direito e escolhe **Repositórios**.
3. Adiciona este URL:

   ```text
   https://github.com/DIAZGZA/Ha-Nginx-Proxy-Manager-Local-CA
   ```

4. A app aparecerá na loja como **Nginx Proxy Manager (Local CA)**.

## Para que serve a CA local?

Muitos serviços e dispositivos só existem dentro da tua rede (IPs `192.168.x.x`,
nomes `.lan`) e não podem obter um certificado Let's Encrypt. Ao ativar a **CA
local**, o suplemento cria a tua própria Autoridade de Certificação e emite
certificados para esses nomes/IP, para os abrires em **HTTPS sem o aviso de «não
seguro»** — depois de instalares o **certificado raiz** da tua CA nos teus
equipamentos (PC, telemóvel). Para domínios públicos, o Let's Encrypt funciona
como antes.

> Nota: os dispositivos que **não** permitem instalar uma CA própria (p. ex.
> muitas Smart TV) continuarão a mostrar aviso; para esses, usa um domínio
> público com Let's Encrypt.

## A vir da app original

É uma app **independente** no Home Assistant: não substitui nem atualiza uma
instalação existente do Nginx Proxy Manager, e **as duas não podem correr ao
mesmo tempo** (portas 80, 81 e 443). Vê
[Migração](./nginx-proxy-manager/README.pt.md).

## Documentação

- [Nginx Proxy Manager (Local CA)](./nginx-proxy-manager/README.pt.md)
- [Nginx Proxy Manager (Local CA, beta)](./nginx-proxy-manager-beta/README.pt.md)
- [Nginx Proxy Manager (Local CA, dev)](./nginx-proxy-manager-dev/README.pt.md)
- [NPM Export Import](./npm-export-import/README.pt.md)
- 📖 Manuais e ajuda → [DOCS.pt.md](DOCS.pt.md)

## Licença

MIT — ver [LICENSE](./LICENSE)

## Marcas

O logo Let's Encrypt é uma marca da ISRG (Internet Security Research Group), usado aqui apenas para indicar compatibilidade; este projeto não é afiliado ao Let's Encrypt / ISRG.
