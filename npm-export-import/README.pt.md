# NPM Export Import

<p align="center"><img src="logo.png" alt="logo" width="560"></p>

[🇪🇸 Español](README.md) · [🇬🇧 English](README.en.md) · [🇫🇷 Français](README.fr.md) · [🇮🇹 Italiano](README.it.md) · [🇩🇪 Deutsch](README.de.md) · **🇵🇹 Português**

Faz cópia de segurança e restauro da configuração do teu
[Nginx Proxy Manager](https://nginxproxymanager.com/) através de uma interface web
integrada. Os ficheiros de exportação ficam em JSON na pasta partilhada do Home
Assistant `/share/npm-export-import/`.

## O que é exportado / importado

| Entidade | Exporta | Importa | Notas |
| --- | --- | --- | --- |
| Hosts de proxy | Sim | Sim | Configuração completa, incl. Nginx personalizado |
| Hosts de redirecionamento | Sim | Sim | |
| Streams TCP/UDP | Sim | Sim | |
| Listas de acesso | Sim | Sim | Auth básica HTTP + regras de IP |
| Certificados SSL (Let's Encrypt) | Sim | Sim | Restaurados como certificados personalizados — ver nota |
| Certificados SSL (personalizados/carregados) | Não | Não | Guardados fora do volume partilhado |
| Utilizadores | Não | Não | A API do NPM não cria utilizadores com palavra-passe conhecida |

## Configuração

As ligações a servidores NPM gerem-se no separador **Configuration**. Cada servidor
precisa de nome, URL, utilizador e palavra-passe. Podes adicionar vários e escolher a
instância nos menus **Source Server** e **Target Server** do separador de operações.

## Utilização

Abre a interface pela barra lateral do Home Assistant ou pela página da app.

### Exportar

Carrega em **Export Now**. A app autentica-se no NPM, descarrega toda a configuração e
escreve um JSON com marca temporal:

```text
/share/npm-export-import/npm-export-20260101T120000Z.json
```

### Importar

Os ficheiros já exportados aparecem na secção **Import**. Carrega em **Import** ao
lado do que queres restaurar. A importação segue esta ordem para manter as referências:

1. Certificados SSL (dos ficheiros exportados)
2. Listas de acesso
3. Hosts de proxy (com os IDs de lista e certificado remapeados)
4. Hosts de redirecionamento
5. Streams

**Importante:** a importação cria entradas novas — não verifica duplicados. Usa-a
numa instância NPM nova ou já esvaziada.

## Notas sobre certificados SSL

Esta app e a app `nginx-proxy-manager` mapeiam o volume partilhado `/ssl/` do HA. A
app NPM guarda os ficheiros Let's Encrypt (incl. chaves privadas) em
`/ssl/nginxproxymanager/live/npm-{id}/`, por isso esta app pode copiá-los.

Ao importar, os certificados Let's Encrypt são restaurados como **certificados
personalizados (carregados)**. Isto significa:

- O certificado e a chave privada são restaurados e funcionam de imediato
- **A renovação automática por Let's Encrypt não funcionará** para essa entrada
- Após a migração, apaga a entrada restaurada e volta a pedir um certificado Let's
  Encrypt novo para cada domínio na interface do NPM

Os certificados personalizados (carregados à mão no NPM) vivem no volume de dados
privado da app NPM, inacessível a outras apps. Não podem ser exportados e têm de ser
recarregados à mão após a migração.

## Cópia da configuração de servidores

O NPM Export Import também exporta e importa as tuas ligações de servidor (URLs,
utilizadores, palavras-passe) para migrar ou salvaguardar com facilidade.

### Exportar a configuração de servidores

1. Abre a app e vai ao separador **Configuration**
2. Desce a **Server Config Backup → Export**
3. (Opcional) Adiciona uma etiqueta (p. ex. "casa", "antes-de-migrar")
4. (Opcional) Põe uma palavra-passe para cifrar a exportação com AES-256-GCM
5. Carrega em **Export Server Config** — um JSON é guardado em `/share/npm-export-import/`
6. Carrega no link do nome para o descarregar

**Nota de segurança:** exportar sem palavra-passe inclui as credenciais em texto simples.
Usa cifra se o ficheiro for guardado ou enviado por canais não fiáveis.

### Importar a configuração de servidores

1. Vai a **Configuration → Server Config Backup → Import**
2. Escolhe um ficheiro exportado no menu (ou carrega um — ver abaixo)
3. (Opcional) Põe a palavra-passe se o ficheiro estiver cifrado
4. Escolhe o modo de importação:
   - **Merge** (por omissão) — adiciona servidores novos; ignora os que já existam por nome
   - **Replace all** — apaga todos os servidores atuais e importa a lista do ficheiro
5. Carrega em **Import Server Config**
6. Confirma o número de servidores importados/ignorados

### Carregar um ficheiro de configuração de servidores

Se tens um ficheiro no computador (p. ex. de uma exportação anterior):

1. Vai a **Configuration → Server Config Backup → Upload**
2. Carrega em **Choose File** e escolhe um `.json`
3. Carrega em **Upload File**
4. O ficheiro aparece logo no seletor de importação

## Onde ficam os ficheiros

As exportações ficam em `/share/npm-export-import/` no host do HA, acessíveis via:

- **App Samba** — navega até à pasta `share`
- **App SSH** — `/share/npm-export-import/`
