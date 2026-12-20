# Manual da CA local

[🇪🇸 Español](ca-local.md) · [🇬🇧 English](ca-local.en.md) · [🇫🇷 Français](ca-local.fr.md) · [🇮🇹 Italiano](ca-local.it.md) · [🇩🇪 Deutsch](ca-local.de.md) · **🇵🇹 Português**


A **Autoridade de Certificação (CA) local** dá **HTTPS sem avisos do navegador** aos serviços que só existem na tua rede (`ha.casa.lan`, `192.168.1.10`…), onde o Let's Encrypt não pode emitir certificados. Os domínios públicos continuam a usar o Let's Encrypt normalmente.

## Quando usá-la

- Tens serviços acessíveis só por IP privado ou por nomes `.lan` internos.
- Queres HTTPS na rede local sem o cadeado partido nem o aviso de «não seguro».
- Podes instalar um certificado raiz nos dispositivos a partir dos quais acedes.

## Ativá-la passo a passo

1. Na app, abre **Configuration** e põe `local_ca: true`.
2. Preenche `local_ca_name`, `local_ca_domains` e/ou `local_ca_ips`.
3. Grava e reinicia a app. Em cada arranque a CA é criada uma vez e o certificado de servidor é emitido ou renovado (se faltar, se mudarem os seus nomes, ou se expirar em menos de 30 dias).

## Opções

| Opção | Descrição |
| --- | --- |
| `local_ca` | Ativa a CA local (por omissão `false`) |
| `local_ca_name` | Nome que aparece no certificado raiz |
| `local_ca_domains` | Nomes do certificado de servidor, p. ex. `*.casa.lan`, `casa.lan` |
| `local_ca_ips` | Endereços IP do certificado de servidor |
| `local_ca_cert_days` | Validade do certificado de servidor, máx. 825 (limite da Apple) |
| `local_ca_constraint_domain` | Opcional, p. ex. `casa.lan`: limita a CA a ele e a IPv4 privados (fixo na criação) |
| `local_ca_npm_cert_id` | Opcional. ID de um certificado personalizado do NPM a manter atualizado |

## Ficheiros gerados

Em `/ssl/local-ca` (acessíveis a partir das apps Samba ou SSH):

- `ca.crt` / `ca.cer` — certificado raiz para instalar nos teus dispositivos (PEM / DER)
- `server.crt` / `server.key` — certificado e chave para o NPM
- `ca.key` — **mantém-na privada**: quem a tiver pode fazer-se passar por qualquer site perante os teus dispositivos. É incluída nas cópias de segurança do Home Assistant

## Usá-lo no NPM

1. No NPM, **SSL Certificates → Add SSL Certificate → Custom**, carrega `server.crt` como *Certificate* e `server.key` como *Certificate Key*.
2. Anota o ID do certificado (no URL ou na lista) e põe-no em `local_ca_npm_cert_id`. A partir daí, as renovações são copiadas ao reiniciar.
3. Escolhe esse certificado nos teus hosts de proxy.

## Confiar na CA nos teus dispositivos

- **iPhone / iPad**: abre `ca.crt`, instala o perfil em *Definições → Perfil transferido* e ativa-o em *Definições → Geral → Sobre → Definições de confiança do certificado*.
- **Android**: *Definições → Segurança → Encriptação e credenciais → Instalar um certificado → Certificado CA*. Desde o Android 7, só as apps que o permitem confiam em CA de utilizador.
- **Windows**: duplo clique em `ca.cer` → *Instalar certificado* → *Autoridades de certificação de raiz fidedignas*.
- **macOS**: adiciona `ca.crt` ao porta-chaves *Sistema* e põe-no em *Confiar sempre*.

## DNS

O teu DNS (router ou Home Assistant) deve resolver esses nomes para o host do NPM, para que o certificado corresponda ao nome que escreves no navegador.

## Limites

A CA local **não ajuda** dispositivos que não permitem instalar uma CA própria (p. ex. muitas Smart TV): aí o aviso vai permanecer. Para esses, usa um domínio público com Let's Encrypt.
