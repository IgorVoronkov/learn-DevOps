# S03 — Public HTTPS entry point

Publish `ivops.ru` over HTTPS before application containers exist. The stage opens HTTP/HTTPS on the VM, installs NGINX with a temporary response, then obtains a Let's Encrypt certificate with Certbot and verifies the origin. Work on one step per session, confirm the step's exit check, and update the step checklist and [PROGRESS.md](PROGRESS.md) before ending the session.

## Starting state

Verified before S03 continues:

- VM `learn-devops` runs Ubuntu 24.04 LTS with static public IPv4 `84.201.145.46`; key SSH works as `devops@84.201.145.46` with `~/.ssh/id_ed25519_learn_devops`.
- Docker Engine 29.10.2 and Compose v5.8.1 are installed from S02; this stage does not use them.
- Domain `ivops.ru` is registered at Beget and delegated to Beget nameservers. `A` records for `@` and `www` point to `84.201.145.46`; public resolvers `1.1.1.1`, `8.8.8.8`, and `77.88.8.8` return that address.
- No Cloudflare or other proxy sits in front of the origin. Let's Encrypt reaches the VPS directly.
- The VM's Yandex Cloud security group allows inbound TCP 22 from the Mac's public IPv4; TCP 80 and 443 time out from the internet. Ubuntu's `ufw` is inactive. NGINX is not installed.
- Branch: `s03-public-https-entry-point`. The VM may be stopped between sessions to pause vCPU/RAM billing: start it in the Yandex Cloud console before connecting. The reserved public IPv4 does not change.

Canonical hostname for this stage: `ivops.ru`. `www.ivops.ru` is not part of the S03 exit check.

## Step checklist

- [x] 1. Open ports 80 and 443 in the Yandex Cloud security group
- [x] 2. Install NGINX and serve a temporary HTTP response
- [ ] 3. Obtain a Let's Encrypt certificate and serve HTTPS
- [ ] 4. Verify the S03 exit check and record stage completion

## 1. Open ports 80 and 443 in the Yandex Cloud security group

**Why.** Browsers need TCP 443 for HTTPS, and Let's Encrypt validates ownership of `ivops.ru` by fetching a challenge over HTTP on TCP 80. The security group currently drops both, so neither can reach the server.

**Do (Yandex Cloud console).**

1. Open **Compute Cloud → Virtual machines → `learn-devops` → Network interfaces** and confirm which security group is attached (the one created in S01, `learn-devops-ssh`).
2. In that security group, add inbound rules:
   - TCP port `80`, source `0.0.0.0/0`
   - TCP port `443`, source `0.0.0.0/0`
3. Leave the existing inbound TCP 22 rule and outbound `0.0.0.0/0` rule unchanged.

**Check (run on the Mac).** Start the VM first if it was stopped.

```sh
for p in 80 443; do nc -vz -w 4 84.201.145.46 "$p"; done
ssh -o ConnectTimeout=8 -o IdentitiesOnly=yes -i ~/.ssh/id_ed25519_learn_devops devops@84.201.145.46 'uptime'
```

Expected: `nc` reports **`Connection refused`** quickly on both ports instead of timing out. The packets now reach Ubuntu, but no process listens on 80/443 yet. SSH still connects.

If the ports still time out, the VM is stopped or a rule's port, source, or attached security group is wrong. If SSH stops working, the Mac's public IPv4 may have changed; update only the TCP 22 rule.

**Done when.** Both 80 and 443 return `Connection refused` promptly from the Mac and SSH still works. Tick step 1 in the checklist and record the next action in `PROGRESS.md`.

## 2. Install NGINX and serve a temporary HTTP response

**Why.** NGINX is the public web server that will terminate TLS and later proxy requests to the application containers. A temporary static page gives a known response to verify before TLS and before any application exists. [Course server lesson](https://devops.it-incubator.io/chapter-3/1-server)

**Do (on the VPS over SSH).**

Install NGINX and enable it at boot:

```sh
sudo apt update
sudo apt install -y nginx
sudo systemctl enable --now nginx
systemctl is-active nginx
```

Create the temporary page. The exact text is the marker used again over HTTPS in step 3:

```sh
sudo mkdir -p /var/www/ivops.ru
sudo chown -R devops:devops /var/www/ivops.ru
nano /var/www/ivops.ru/index.html
```

```html
<!doctype html>
<meta charset="utf-8">
<title>ivops.ru</title>
<p>ivops.ru S03 temporary response</p>
```

Create the site configuration:

```sh
sudo nano /etc/nginx/sites-available/ivops.ru
```

```nginx
server {
    listen 80;
    server_name ivops.ru;

    root /var/www/ivops.ru;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

Enable the site, remove the Ubuntu default site, validate, and reload:

```sh
sudo ln -sf /etc/nginx/sites-available/ivops.ru /etc/nginx/sites-enabled/ivops.ru
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl reload nginx
```

`nginx -t` tests the configuration before reload; if it fails, fix the file and do not reload.

**Check (on the VPS over SSH).**

```sh
curl -sS -H 'Host: ivops.ru' http://127.0.0.1/
sudo ss -lntp | grep ':80 '
```

Expected: the marker text and NGINX listening on port 80.

**Check (on the Mac).**

```sh
curl -sSI http://ivops.ru
curl -sS http://ivops.ru
```

Expected: `HTTP/1.1 200 OK`, an NGINX `Server` header, and the marker text. `https://ivops.ru` still fails because nothing listens on 443 and no certificate exists yet.

**Done when.** `nginx -t` succeeds, NGINX is active and enabled, and `http://ivops.ru` returns the expected marker from the Mac. Tick step 2 and update `PROGRESS.md`.

## 3. Obtain a Let's Encrypt certificate and serve HTTPS

**Why.** HTTPS encrypts traffic and proves control of `ivops.ru`. Certbot's NGINX plugin obtains a domain-validated certificate through the ACME HTTP-01 challenge on port 80, writes the certificate paths into the NGINX site, and configures a 90-day automatic renewal. [Certbot instructions](https://certbot.eff.org/) · [Let's Encrypt challenge types](https://letsencrypt.org/docs/challenge-types/#http-01-challenge)

**Do (on the VPS over SSH).** Prerequisite: step 2 passes from the Mac.

```sh
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d ivops.ru
```

At the prompts, provide an email address for expiry notices (or decline email if preferred), agree to the Let's Encrypt Subscriber Agreement, and choose **`2: Redirect`** so HTTP requests redirect to HTTPS. Certbot edits `/etc/nginx/sites-available/ivops.ru` and reloads NGINX. The private key stays on the server under `/etc/letsencrypt/live/ivops.ru/`; never copy or paste it.

If validation fails, read the log before retrying:

```sh
sudo tail -n 50 /var/log/letsencrypt/letsencrypt.log
```

Check `dig +short A ivops.ru` returns `84.201.145.46`, `curl http://ivops.ru` works from the Mac, and the NGINX `server_name` is `ivops.ru`. Let's Encrypt limits failed validations to five per hostname per hour, so fix the cause instead of repeating the command blindly.

**Check (on the VPS over SSH).**

```sh
sudo nginx -t
systemctl is-active nginx
sudo certbot certificates
systemctl is-enabled certbot.timer
sudo certbot renew --dry-run
```

Expected: `nginx -t` succeeds; `certbot certificates` lists certificate name `ivops.ru`, domain `ivops.ru`, and an expiry about 90 days ahead; the renewal timer is enabled; the dry run reports that all simulated renewals succeeded. The dry run uses the staging service and does not replace the issued certificate.

**Check (on the Mac).**

```sh
curl -sSI http://ivops.ru
curl -sS https://ivops.ru
openssl s_client -connect ivops.ru:443 -servername ivops.ru </dev/null 2>/dev/null | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

Expected:

- HTTP returns `301 Moved Permanently` with `Location: https://ivops.ru/`.
- HTTPS returns the step 2 marker. `curl` without `-k` succeeds only if the certificate chain and hostname verify against the local trust store.
- The certificate has subject `CN = ivops.ru`, issuer Let's Encrypt, current validity dates, and `X509v3 Subject Alternative Name: DNS:ivops.ru`.

**Done when.** `https://ivops.ru` returns the marker over a valid Let's Encrypt certificate for `ivops.ru`, HTTP redirects to HTTPS, and automatic renewal is configured and passes a dry run. Tick step 3 and update `PROGRESS.md`.

## 4. Verify the S03 exit check and record stage completion

**Why.** Confirm the stage exit criteria from a clean session, then record evidence and hand off to S04.

**Do.**

1. Start the VM if it was stopped, then verify on the VPS over SSH:

```sh
sudo nginx -t
systemctl is-active nginx
sudo ss -lntp | grep -E ':(80|443)\b'
sudo certbot certificates
systemctl is-active certbot.timer
```

2. Verify from the Mac, including a direct check of the origin certificate:

```sh
dig @1.1.1.1 +short A ivops.ru
curl -sSI http://ivops.ru
curl -sS https://ivops.ru
curl -sS --resolve ivops.ru:443:84.201.145.46 https://ivops.ru
openssl s_client -connect 84.201.145.46:443 -servername ivops.ru </dev/null 2>/dev/null | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

Expected: DNS returns `84.201.145.46`; HTTP redirects to HTTPS; both HTTPS requests return the marker; the direct origin connection validates the certificate for `ivops.ru` and prints its Let's Encrypt details.

3. Update the tracking files:
   - `PROGRESS.md`: change the current checkpoint to `S04 — Server Compose configuration`, status `Pending`, and record the next action. Add S03 `Result`, `Evidence`, `Learned`, `Practice`, and `Review later` entries. Note that DNS delegation completed and `www.ivops.ru` now also resolves to `84.201.145.46`.
   - `ROADMAP.md`: tick S03 in the stage checklist.
   - Delete this `S03-PUBLIC-HTTPS.md` plan file after recording its result, following the S01 convention.
4. With the learner's explicit approval: commit, push branch `s03-public-https-entry-point`, open a pull request, and merge it into `main`. Start S04 in a new session from the latest `main`.

**Done when.** The S03 exit criteria pass from the Mac — `nginx -t` succeeds on the server, the public hostname returns the expected response over HTTPS, and the origin presents a valid certificate for `ivops.ru` — and the updated tracking files are merged.

## Optional follow-ups (not part of S03)

- `www.ivops.ru` also resolves to `84.201.145.46`. To serve it, add a server block and include it in the certificate (`certbot --nginx -d ivops.ru -d www.ivops.ru --redirect`), then redirect `www` to the apex domain.
- Later stages add monitoring and Portainer hostnames and their own DNS records and certificates.
- `.ru` administrator identity verification through Gosuslugi remains pending per [PROGRESS.md](PROGRESS.md); DNS and the site work without it, but registration operations such as renewal stay blocked until it is completed.
