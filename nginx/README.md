# NGINX configuration

Versioned host NGINX site configurations for the project VPS. The files mirror the corresponding files under `/etc/nginx/sites-available/` on the server.

## Sites

- `sites-available/ivops.ru.conf` — HTTPS site for `ivops.ru`. It serves the S03 temporary response from `/var/www/ivops.ru` over HTTPS and redirects HTTP to HTTPS. D04 will replace the static response with proxying to the application upstreams.

The TLS directives reference the Let's Encrypt certificate paths on the server. The certificate and private key are not stored in this repository.

## Install a site

From the repository root on the VPS:

```bash
sudo install -o root -g root -m 644 nginx/sites-available/ivops.ru.conf \
  /etc/nginx/sites-available/ivops.ru
sudo ln -sfn /etc/nginx/sites-available/ivops.ru /etc/nginx/sites-enabled/ivops.ru
sudo nginx -t
sudo systemctl reload nginx
```

`nginx -t` validates the full configuration before `systemctl reload nginx` applies it. If validation fails, fix the configuration instead of reloading.

## Certbot

Certbot in `--nginx` mode edits the site file and marks its additions with `# managed by Certbot`. If a later certificate operation changes `/etc/nginx/sites-available/ivops.ru` on the server, copy those changes back to this repository so both copies stay in sync.
