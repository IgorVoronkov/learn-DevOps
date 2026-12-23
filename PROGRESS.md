# Learning Progress

Use the [roadmap checklist](ROADMAP.md#stage-checklist) to see which stages are complete. Update this file before handing the work to a new session.

## Current checkpoint

- **Stage** — [S03 Public HTTPS entry point](ROADMAP.md#s03-public-https-entry-point).
- **Status** — In progress.
- **Environment** — Mac terminal, Yandex Cloud console, Beget account, and the VPS over SSH (`devops@84.201.145.46`; static public IPv4). Work is on branch `s03-public-https-entry-point` (local, not pushed yet).
- **Last verified step** — S02 is complete: Docker Engine 29.10.2 and Compose v5.8.1 are installed on the VPS; `devops` is in the `docker` group and can run containers; the Docker service is active and enabled at boot. For S03, steps 1 and 2 are complete: inbound TCP 80 and 443 are open in the `learn-devops` security group; NGINX 1.24.0 is installed, active, and enabled at boot; the `ivops.ru` site serves the temporary marker from `/var/www/ivops.ru/index.html`. From the Mac, `http://ivops.ru` returns `HTTP/1.1 200 OK` with the marker. HTTPS and the certificate are not configured yet.
- **Next action** — On the VPS over SSH, install `certbot` and `python3-certbot-nginx`, obtain a Let's Encrypt certificate for `ivops.ru` with `sudo certbot --nginx -d ivops.ru`, choose the HTTP-to-HTTPS redirect, then verify HTTPS, the certificate, and automatic renewal.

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

- **Result** — In progress. The static public IPv4 `84.201.145.46` is attached to `learn-devops`, and the project domain `ivops.ru` is registered at Beget with free Beget DNS hosting. Both `ivops.ru` and `www.ivops.ru` resolve to `84.201.145.46` through public resolver `1.1.1.1`. Inbound TCP 80 and 443 are open in the `learn-devops` security group. NGINX 1.24.0 is installed, active, and enabled at boot; `http://ivops.ru` serves the temporary S03 marker. The certificate and HTTPS are not configured yet.
- **Evidence** — WHOIS shows `ivops.ru` with registrar `BEGET-RU`, Beget nameservers, and `paid-till: 2027-12-22`; the state is `REGISTERED, DELEGATED, UNVERIFIED`. `dig @1.1.1.1 +short A ivops.ru` and `www.ivops.ru` return `84.201.145.46`. Earlier, `nc` returned `Connection refused` on ports 80 and 443 before any listener existed. `systemctl is-active nginx` and `is-enabled nginx` return `active` and `enabled`; `sudo nginx -t` succeeds; `sudo ss -lntp` shows NGINX listening on port 80. `curl -sS -H 'Host: ivops.ru' http://127.0.0.1/` on the VPS and `curl -sS http://ivops.ru` from the Mac both return the marker `ivops.ru S03 temporary response`; the Mac response is `HTTP/1.1 200 OK` with `Server: nginx/1.24.0 (Ubuntu)`.
- **Learned** — A domain registrar sells the name, while DNS hosting stores records; they can be different providers. `.ru` was chosen as the cheapest option, but renewal prices matter more than first-year promotions. Since 1 September 2026, `.ru`, `.рф`, and `.su` domains require administrator identity verification through Gosuslugi (ESIA); without it DNS and the site work, but renewal, transfer, and admin changes are blocked. `autoconfig` and `autodiscover` are Beget defaults for email clients and do not affect the website. NGINX selects a `server` block using the listening port and the HTTP `Host` header; `nginx -t` validates the configuration before a graceful `reload`.
- **Practice** — The learner compared registrars and TLDs, registered `ivops.ru` at Beget, chose Beget nameservers, and configured the root `A` record.
- **Review later** — DNS delegation propagation, difference between registrar and DNS hosting, and `.ru` ESIA verification.

## Repository setup

Created the private [IgorVoronkov/learn-DevOps](https://github.com/IgorVoronkov/learn-DevOps) repository and configured it as `origin`. Verified that `main` and `s00-hosting-selection` were pushed and that `main` is the default branch.

## Open questions and blockers

- Gosuslugi identity verification for `ivops.ru` is postponed by the learner. The domain works without it, but registration operations (including renewal) are blocked until verification; the domain is paid through 2027-12-22.
- `www.ivops.ru` resolves to `84.201.145.46` but is not served yet; optionally add it to the NGINX site and certificate later and redirect `www` to the root domain.
