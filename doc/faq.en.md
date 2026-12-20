# Help / FAQ

[🇪🇸 Español](faq.md) · **🇬🇧 English** · [🇫🇷 Français](faq.fr.md) · [🇮🇹 Italiano](faq.it.md) · [🇩🇪 Deutsch](faq.de.md) · [🇵🇹 Português](faq.pt.md)


### I can't open the UI on port 81
Check the app is started and that ports 80, 81 and 443 are free on the host. If HA's
built-in nginx occupies them, disable it.

### The "not secure" warning still shows with the local CA
You still need to install and **trust** the `ca.crt` root certificate on that device,
or the name you type doesn't match `local_ca_domains`/`local_ca_ips`, or your DNS
doesn't resolve that name to NPM. See the [local CA manual](ca-local.en.md).

### My Smart TV still shows the warning
Many Smart TVs **cannot** install a custom CA. For the TV, use a public domain with
Let's Encrypt.

### Android doesn't trust the certificate
Since Android 7 only apps that opt in (Chrome, the Home Assistant app…) trust user
CAs; other apps may still reject it.

### Can I run this app and the original at the same time?
No: both use ports 80/81/443 and share `/ssl/nginxproxymanager`. See the migration
section in the stable app's README.

### Let's Encrypt auto-renewal doesn't work after importing
When importing with **NPM Export Import**, Let's Encrypt certificates are restored as
custom certificates. Delete the restored entry and re-request the certificate in NPM
to get auto-renewal back.

### Where are the NPM Export Import backups?
In `/share/npm-export-import/`, reachable from the Samba or SSH apps.

### Is `ca.key` stored in backups?
Yes. Protect them: whoever has that key can impersonate sites for your devices.
