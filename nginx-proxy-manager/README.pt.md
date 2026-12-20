# Nginx Proxy Manager (CA local)

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · **🇵🇹 Português**

Expõe os teus serviços de forma fácil e segura com a bonita interface web do Nginx.
Esta app executa diretamente a **imagem oficial** [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager).

## Funcionalidades

- SSL grátis via Let's Encrypt (desafios HTTP-01 e DNS-01)
- Proxy inverso com localizações personalizadas, suporte websocket e listas de acesso
- Hosts de redirecionamento e de erro 404
- Interface web na porta 81
- **CA local opcional** para dar HTTPS aos serviços da tua rede (ver abaixo)

## Portas

| Porta | Protocolo | Descrição                |
| ----- | --------- | ------------------------ |
| 80    | TCP       | Tráfego HTTP do proxy    |
| 81    | TCP       | Interface de administração |
| 443   | TCP       | Tráfego HTTPS do proxy   |

## Primeiro acesso

Ao arrancar, abre a administração em `http://<ip-do-teu-ha>:81` e segue o processo
de registo/início de sessão do Nginx Proxy Manager atual.

## Persistência de dados

A base de dados e a configuração do NPM ficam em `/data` e persistem entre
reinícios e atualizações.

Os certificados Let's Encrypt ficam em `/ssl/nginxproxymanager` (a pasta SSL
partilhada do HA), acessíveis a outras apps que mapeiem `ssl`:

```text
/ssl/nginxproxymanager/live/npm-1/fullchain.pem
/ssl/nginxproxymanager/live/npm-1/privkey.pem
```

## Autoridade de Certificação local (opcional)

Dá **HTTPS sem avisos do navegador** aos serviços que só existem na tua rede
(`ha.casa.lan`, `192.168.1.10`…), onde o Let's Encrypt não chega.

| Opção | Descrição |
| --- | --- |
| `local_ca` | Ativa a CA local (por omissão `false`) |
| `local_ca_name` | Nome que aparece no certificado raiz |
| `local_ca_domains` | Nomes do certificado de servidor, p. ex. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | Endereços IP do certificado de servidor |
| `local_ca_cert_days` | Validade do certificado de servidor, máx. 825 (limite da Apple) |
| `local_ca_constraint_domain` | Opcional, p. ex. `casa.lan`: limita a CA a ele e a IPv4 privados (fixo na criação) |
| `local_ca_npm_cert_id` | Opcional. ID de um certificado personalizado do NPM a manter atualizado |

Em cada arranque a app cria a CA uma vez e emite ou renova o certificado de servidor
(se faltar, se mudarem os seus nomes, ou se expirar em menos de 30 dias). Ficheiros
em `/ssl/local-ca` (acessíveis a partir das apps Samba ou SSH):

- `ca.crt` / `ca.cer` — certificado raiz para instalar nos teus dispositivos (PEM / DER)
- `server.crt` / `server.key` — certificado e chave para o NPM
- `ca.key` — **mantém-na privada**: quem a tiver pode fazer-se passar por qualquer
  site perante os teus dispositivos. É incluída nas cópias de segurança do Home Assistant

### Usá-lo no NPM

1. No NPM, **SSL Certificates → Add SSL Certificate → Custom**, carrega `server.crt`
   como *Certificate* e `server.key` como *Certificate Key*.
2. Anota o ID do certificado (no URL ou na lista) e põe-no em
   `local_ca_npm_cert_id`. A partir daí, as renovações são copiadas ao reiniciar.
3. Escolhe esse certificado nos teus hosts de proxy.

### Confiar na CA nos teus dispositivos

- **iPhone / iPad**: abre `ca.crt` (AirDrop, Ficheiros ou Safari), instala o perfil em
  *Definições → Perfil transferido* e ativa-o em
  *Definições → Geral → Sobre → Definições de confiança do certificado*.
- **Android**: *Definições → Segurança → Encriptação e credenciais → Instalar um
  certificado → Certificado CA*. Desde o Android 7, só as apps que o permitem (Chrome,
  a app Home Assistant…) confiam em CA de utilizador.
- **Windows**: duplo clique em `ca.cer` → *Instalar certificado* →
  *Autoridades de certificação de raiz fidedignas*.
- **macOS**: adiciona `ca.crt` ao porta-chaves *Sistema* e põe-no em *Confiar sempre*.

O teu DNS (router ou Home Assistant) deve resolver esses nomes para o host do NPM.

> A CA local **não ajuda** dispositivos que não permitem instalar uma CA própria
> (p. ex. muitas Smart TV); para esses, usa um domínio público com Let's Encrypt.

## Migrar da app original

O Home Assistant trata-a como uma app diferente com os seus próprios dados privados.
Ambas partilham `/ssl/nginxproxymanager` para os ficheiros Let's Encrypt, por isso não
a configures de raiz enquanto os certificados antigos lá estiverem. O mais limpo é
clonar os dados da app antiga:

1. Faz uma cópia de segurança completa do Home Assistant.
2. Adiciona este repositório e instala a app, **sem a arrancar**.
3. Para a app antiga e desliga o seu *Iniciar no arranque*.
4. Com *Advanced SSH & Web Terminal* (modo proteção desativado), executa,
   substituindo os slugs pelos mostrados na página de cada app:

```sh
   docker run --rm -v /mnt/data/supervisor/addons/data:/d alpine sh -c \
     'rm -rf /d/NEW_SLUG/* && cp -a /d/OLD_SLUG/. /d/NEW_SLUG/'
   ```

   Exemplo: `OLD_SLUG` = `8b619a59_nginx-proxy-manager` (app original).

5. Arranca a nova app e verifica hosts e certificados. Quando tudo funcionar,
   desinstala a antiga e volta a ativar o modo proteção.

## Atualizar

Atualiza a app pela interface do Home Assistant quando sair uma versão nova. Os teus
dados, configuração e certificados vivem em `/data`, por isso mantêm-se. Depois de
atualizar, confirma que: (1) a app arranca, (2) a administração responde na porta 81,
e (3) os teus hosts, certificados e definições continuam presentes.

## Notas

- As portas 80 e 443 têm de estar livres no host — desativa o nginx integrado do HA se as ocupar.
- Esta app **não** usa uma imagem base do HA; usa diretamente a imagem oficial do NPM.

## Créditos

Baseado em [SlopSync-Labs/ha-app-nginx-proxy-manager](https://github.com/SlopSync-Labs/ha-app-nginx-proxy-manager) (licença MIT) e
executa a imagem oficial [jc21/nginx-proxy-manager](https://github.com/NginxProxyManager/nginx-proxy-manager). O ícone e o logo deste
repositório são trabalho original de DIAZGZA. O logo Let's Encrypt é uma marca da ISRG (Internet Security Research Group), usado aqui apenas para indicar compatibilidade; este projeto não é afiliado ao Let's Encrypt / ISRG.
