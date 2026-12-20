# Ajuda / FAQ

[🇪🇸 Español](faq.md) · [🇬🇧 English](faq.en.md) · [🇫🇷 Français](faq.fr.md) · [🇮🇹 Italiano](faq.it.md) · [🇩🇪 Deutsch](faq.de.md) · **🇵🇹 Português**


### Não consigo abrir a interface na porta 81
Confirma que a app está iniciada e que as portas 80, 81 e 443 estão livres no host. Se
o nginx integrado do HA as ocupar, desativa-o.

### Continua a aparecer o aviso de «não seguro» com a CA local
Falta instalar e **confiar** no certificado raiz `ca.crt` nesse dispositivo, ou o nome
que escreves não corresponde a `local_ca_domains`/`local_ca_ips`, ou o teu DNS não
resolve esse nome para o NPM. Vê o [manual da CA local](ca-local.pt.md).

### A Smart TV continua com o aviso
Muitas Smart TV **não** permitem instalar uma CA própria. Para a TV usa um domínio
público com Let's Encrypt.

### O Android não confia no certificado
Desde o Android 7 só as apps que o permitem (Chrome, a app Home Assistant…) confiam em
CA de utilizador; outras apps podem continuar a rejeitá-lo.

### Posso ter esta app e a original ao mesmo tempo?
Não: ambas usam as portas 80/81/443 e partilham `/ssl/nginxproxymanager`. Vê a secção
de migração no README da app estável.

### A renovação automática do Let's Encrypt não funciona após importar
Ao importar com **NPM Export Import**, os certificados Let's Encrypt são restaurados
como certificados personalizados. Apaga a entrada restaurada e volta a pedir o
certificado no NPM para recuperar a renovação automática.

### Onde estão as cópias do NPM Export Import?
Em `/share/npm-export-import/`, acessíveis a partir das apps Samba ou SSH.

### A `ca.key` é guardada nas cópias de segurança?
Sim. Protege-as: quem tiver essa chave pode fazer-se passar por sites perante os teus dispositivos.
