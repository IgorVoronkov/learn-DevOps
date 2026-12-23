# Learning Progress

Use the [roadmap checklist](ROADMAP.md#stage-checklist) to see which stages are complete. Update this file before handing the work to a new session.

## Current checkpoint

- **Stage** — [S04 Server Compose configuration](ROADMAP.md#s04-server-compose-configuration).
- **Status** — In progress.
- **Environment** — New session on the `s04-server-compose-configuration` branch; VPS over SSH (`devops@84.201.145.46`; static public IPv4) with Docker, Compose, NGINX, and HTTPS configured.
- **Last verified step** — S04.1 and S04.2 are complete. The root `docker-compose.yml` defines `db`, `backend`, and `frontend` with image variables, loopback port bindings, health checks, and a named `pgdata` volume, and root `.env` is ignored by Git. `.env.example` documents the five required keys with placeholder values and no secrets. Local `docker compose config --quiet` succeeds with dummy environment values. On the VPS, `/opt/ivops` exists as `devops:devops` with mode `750`, and `/opt/ivops/.env` is `devops:devops` with mode `600`, the five agreed keys, placeholder image references, and a 48-character hex database password generated on the server; the password was never displayed. `/var/www/ivops.ru` remains the NGINX webroot, and ports `8080` and `8090` are still free. S04.3–S04.4 remain pending in [plans/S04-server-compose-configuration.md](plans/S04-server-compose-configuration.md).
- **Next action** — Start a new session on the `s04-server-compose-configuration` branch and run S04.3 from [plans/S04-server-compose-configuration.md](plans/S04-server-compose-configuration.md): copy the root `docker-compose.yml` to `/opt/ivops/docker-compose.yml` on the VPS, compare checksums, and run `docker compose config --quiet` with the private `.env`, followed by safe inspection commands only.

## Verified results and learning notes

### S00 — Hosting selection

- **Result** — The learner chose Yandex Cloud Compute Cloud. The proposed VM in the Russia region, zone `ru-central1-d`, uses Ubuntu 24.04 LTS, Intel Ice Lake with 2 vCPUs at a 50% baseline, 4 GB RAM, a 30 GB network HDD, and a public IPv4 address. The HDD fits the expected light use of PostgreSQL and monitoring while reducing the monthly cost.
- **Evidence** — The learner confirmed active billing and a total console estimate of approximately RUB 2,300 per month with the HDD and public IPv4. The console showed approximate monthly disk costs of RUB 100 for HDD and RUB 400 for SSD. [Compute Cloud rates](https://yandex.cloud/ru/docs/compute/pricing) · [Public IP rates](https://yandex.cloud/ru/docs/vpc/pricing#prices-public-ip)
- **Learned** — The vCPU baseline is the guaranteed share of CPU time. Stopping the VM pauses vCPU and RAM billing. The disk and any reserved static public IPv4 remain billable. [vCPU performance levels](https://yandex.cloud/en/docs/compute/concepts/performance-levels) · [Compute Cloud rates](https://yandex.cloud/ru/docs/compute/pricing) · [Public IP rates](https://yandex.cloud/ru/docs/vpc/pricing#prices-public-ip)

### S01 — Server access

- **Result** — The VM `learn-devops` runs Ubuntu 24.04 LTS, and key-based SSH login works as the `devops` user. The public IPv4 is `153.51.174.25`. No project domain or subdomain exists yet.
- **Evidence** — `ssh -o IdentitiesOnly=yes -i ~/.ssh/id_ed25519_learn_devops devops@153.51.174.25` connected after verifying the host key fingerprint against the serial port output. On the server, `whoami` returned `devops`, `cat /etc/os-release` identified Ubuntu 24.04 LTS, and `sudo ss -lntp` completed with the expected listening services.
- **Learned** — A passphrase encrypts the private key file locally; the server never sees it, and it cannot be recovered if forgotten. The VM stores the authorized key in cloud-init `user-data`, and the `users` module runs once per instance, so changing that key on an existing VM cannot restore access; recreating the empty VM with a new Ed25519 key was the clean solution.
- **Practice** — The learner verified SSH access with the new key and ran the server inspection commands.
- **Review later** — SSH host key verification and cloud-init `user-data` versus `ssh-keys` metadata.

### S02 — Docker on the server

- **Result** — Docker Engine 29.10.2 and Docker Compose v5.8.1 are installed on the VPS; the `devops` deployment user can run containers without `sudo`, and the Docker service starts at boot.
- **Evidence** — `id` shows `devops` in the `docker` group (988); `docker version` shows both Client and Server 29.10.2; `docker compose version` returns v5.8.1; `docker run --rm hello-world` succeeds; `systemctl is-active docker` and `is-enabled docker` return `active` and `enabled`. The server is reachable at `devops@84.201.145.46` with the same verified host keys as before the dynamic IP change.
- **Learned** — The Docker CLI sends requests to the daemon through `/var/run/docker.sock`. Access was initially denied because `devops` was not in the `docker` group (socket `root:docker`, mode `660`); after `usermod -aG docker devops`, the change applied only to a new SSH session. Membership in `docker` effectively grants root-equivalent host access.
- **Practice** — The learner added `devops` to the `docker` group, reconnected over SSH, and container execution was verified.
- **Review later** — Reading the `Client` and `Server` sections of `docker version`, Docker socket permissions, and the security trade-off of the `docker` group.

### S03 — Public HTTPS entry point

- **Result** — The static public IPv4 `84.201.145.46` is attached to `learn-devops`, and the project domain `ivops.ru` is registered at Beget with free Beget DNS hosting. DNS delegation at Beget is complete; `ivops.ru` and `www.ivops.ru` both resolve to `84.201.145.46` through public resolver `1.1.1.1`. Inbound TCP 80 and 443 are open in the `learn-devops` security group. NGINX 1.24.0 is installed, active, and enabled at boot; the S03 temporary marker is served from `/var/www/ivops.ru/index.html`. Certbot 2.9.0 with `python3-certbot-nginx` obtained a Let's Encrypt certificate for `ivops.ru`, deployed it to NGINX, and configured HTTP-to-HTTPS redirection. `certbot.timer` is enabled, and a simulated renewal succeeds. The S03 exit check passed from both the VPS and the Mac, including a direct origin request and certificate check.
- **Evidence** — WHOIS shows `ivops.ru` with registrar `BEGET-RU`, Beget nameservers, `paid-till: 2027-12-22`, and state `REGISTERED, DELEGATED, UNVERIFIED`; DNS delegation is complete. `dig @1.1.1.1 +short A ivops.ru` returns `84.201.145.46`, and `www.ivops.ru` also resolves to that address. Earlier, `nc` returned `Connection refused` on ports 80 and 443 before any listener existed. Final checks: `sudo nginx -t` succeeds; NGINX is active; `sudo ss -lntp` shows listeners on both `0.0.0.0:80` and `0.0.0.0:443`; `systemctl is-enabled certbot.timer` returns `enabled`; `sudo certbot certificates` lists certificate `ivops.ru`, ECDSA key, domain `ivops.ru`, expiry `2027-03-23 01:46:52+00:00` (89 days valid); `sudo certbot renew --dry-run` reports all simulated renewals succeeded. From the Mac, `curl -sSI http://ivops.ru` returns `301 Moved Permanently` with `Location: https://ivops.ru/`; both `curl -sS https://ivops.ru` and `curl -sS --resolve ivops.ru:443:84.201.145.46 https://ivops.ru` return the marker `ivops.ru S03 temporary response`; `openssl s_client` against `84.201.145.46:443` with SNI `ivops.ru` shows subject `CN=ivops.ru`, issuer `Let's Encrypt`, validity `2026-12-23` to `2027-03-23`, and SAN `DNS:ivops.ru`. The ACME account was registered without a contact email.
- **Learned** — A domain registrar sells the name, while DNS hosting stores records; they can be different providers. `.ru` was chosen as the cheapest option, but renewal prices matter more than first-year promotions. Since 1 September 2026, `.ru`, `.рф`, and `.su` domains require administrator identity verification through Gosuslugi (ESIA); without it DNS and the site work, but renewal, transfer, and admin changes are blocked. `autoconfig` and `autodiscover` are Beget defaults for email clients and do not affect the website. NGINX selects a `server` block using the listening port and the HTTP `Host` header; `nginx -t` validates the configuration before a graceful `reload`. HTTPS is HTTP inside TLS; a certificate binds a domain name to a public key and is signed by a trusted CA. Let's Encrypt validates control of the domain through the ACME HTTP-01 challenge, while Certbot automates the request, deployment, and scheduled renewal without exposing the private key. A request using `--resolve` bypasses DNS but still verifies the hostname and certificate chain, so it confirms the origin itself serves the valid certificate without an intermediate proxy.
- **Practice** — The learner compared registrars and TLDs, registered `ivops.ru` at Beget, chose Beget nameservers, configured the root `A` record, and reviewed how HTTP, HTTPS/TLS, certificate validation, ACME HTTP-01, and Certbot work.
- **Review later** — DNS delegation propagation, difference between registrar and DNS hosting, `.ru` ESIA verification, the TLS certificate chain, ACME HTTP-01 validation, automatic renewal, and the difference between a normal HTTPS check and a direct origin check with `--resolve`.

## Repository setup

Created the private [IgorVoronkov/learn-DevOps](https://github.com/IgorVoronkov/learn-DevOps) repository and configured it as `origin`. Verified that `main` and `s00-hosting-selection` were pushed and that `main` is the default branch.

## Open questions and blockers

- Gosuslugi identity verification for `ivops.ru` is postponed by the learner. The domain works without it, but registration operations (including renewal) are blocked until verification; the domain is paid through 2027-12-22.
- `www.ivops.ru` resolves to `84.201.145.46` but is not served yet; optionally add it to the NGINX site and certificate later and redirect `www` to the root domain.
