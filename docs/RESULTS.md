# Completed Course Work

[Remaining stages](ROADMAP.md) · [Current checkpoint](PROGRESS.md)

These are previously verified outcomes, not a fresh audit of the VPS or GitHub settings. Detailed session logs and retired plans remain in Git history before the documentation revision (commit `aae8767`).

## Operational context

- **Repository:** [IgorVoronkov/learn-DevOps](https://github.com/IgorVoronkov/learn-DevOps), with `front/`, `back/`, root Compose and GitHub Actions. Local hooks use `.githooks`; changes reach `main` through PRs.
- **VPS:** Yandex Cloud VM `learn-devops`, Ubuntu 24.04, 2 vCPUs at 50% baseline, 4 GB RAM, 30 GB HDD; original estimate approximately RUB 2,300/month.
- **Access:** `devops@84.201.145.46` (static IPv4), key `~/.ssh/id_ed25519_learn_devops`. Deployment directory `/opt/ivops`; private `.env` mode `600`. No secret values belong in this documentation.
- **Public entry:** `ivops.ru`, Beget DNS, host NGINX and Certbot. HTTPS was verified with a temporary page; the application has not yet been deployed publicly.
- **Topology:** PostgreSQL 16 with `pgdata`; backend `127.0.0.1:8090` to container port `3001`; frontend `127.0.0.1:8080` to port `80`. Server image references are placeholders. Revalidate and sync the versioned Compose file during D04.

## S00 — Hosting selection

- **Result** — Selected the VPS configuration above for the application, database and monitoring.
- **Evidence** — The learner confirmed billing and the console estimate.
- **Learned** — CPU baseline is guaranteed CPU time; stopped VMs still incur disk and reserved IP charges.

## S01 — Server access

- **Result** — Key-based SSH works as `devops` on Ubuntu 24.04; the host key was checked against serial-console output.
- **Evidence** — SSH login, `whoami`, OS and listening-service checks passed. Earlier dynamic IPs were replaced by the static address above.
- **Learned** — Private-key passphrases protect the local key; cloud-init metadata changes do not necessarily reconfigure an existing user.

## S02 — Docker on the server

- **Result** — Docker and Compose are installed; `devops` can run containers and Docker starts at boot.
- **Evidence** — `docker version`, `docker compose version`, `docker run --rm hello-world` and service active/enabled checks passed.
- **Learned** — The CLI talks to the daemon through its socket. Docker group membership applies after reconnecting and grants root-equivalent access.

## S03 — Public HTTPS entry point

- **Result** — Static IP, DNS, NGINX, HTTP-to-HTTPS redirection and a Let's Encrypt certificate work for `ivops.ru`; automatic renewal is enabled.
- **Evidence** — `nginx -t`, public HTTPS and direct-origin checks returned the temporary marker; `certbot renew --dry-run` passed.
- **Learned** — DNS hosting differs from registration. Certbot automates domain validation and renewal; `curl --resolve` checks the origin while preserving hostname validation.

## S04 — Server Compose configuration

- **Result** — The VPS has a validated Compose file and private environment file; this stage did not start containers. Repository `.env.example` documents the variables.
- **Evidence** — Local and server copies matched at verification; `docker compose config --quiet` passed with placeholder images.
- **Learned** — Shell variables override env-file interpolation; container variables require explicit configuration. Containers reach PostgreSQL as `db`, not `localhost`.

## D01 — Local application stack

- **Result** — Both images build; React, the Node.js API and PostgreSQL work together locally. The stack was stopped with its database volume retained.
- **Evidence** — [PR #5](https://github.com/IgorVoronkov/learn-DevOps/pull/5); healthy API, database-backed product requests and 12 rendered product cards. A deliberately broken healthcheck was diagnosed and restored.
- **Learned** — Vite embeds `VITE_BACKEND_URL` at build time. Running and healthy differ; `depends_on` gates startup, and unhealthy status alone does not restart a container. `docker compose down` preserves named volumes.

## D02 — Change-aware CI checks

- **Result** — PRs into `main`, including drafts, check affected applications through a reusable workflow. `CI result` is the sole required check; branch protection requires PRs with no bypass.
- **Evidence** — [PR #7](https://github.com/IgorVoronkov/learn-DevOps/pull/7); frontend-only, backend-only, both-app and docs-only scenarios passed. A deliberate test failure blocked the check and passed after restoration.
- **Learned** — Detection covers the full PR diff. The final job evaluates failures and skips; only unaffected jobs may skip.

## D02.8 — CI hardening

- **Result** — Completed on `4c1ffb1`: per-PR cancellation, explicit timeouts, read-only permissions, checkout without persisted credentials, npm caching, Compose validation and actionlint. Workflow edits run all four checks; Compose-only edits skip application checks.
- **Evidence** — Six regression scenarios passed: [frontend](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52650604834), [backend](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52650366152), [both](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52650626923), [docs](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52650416840), [Compose](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52650610705), [workflows and cache restoration](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52649199268). [Broken test](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52650290627) and [invalid Compose](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52650324714) blocked merging; 528 local final-check cases matched expectations.
- **Learned** — Concurrency isolates PRs; npm caching still requires `npm ci`; valid YAML can contain invalid workflow references. Required checks must reject failed detection, invalid flags, cancellation and unexpected skips.

## D03 — Image publishing

- **Result** — PRs build affected images without publishing. Pushes to `main` rerun applicable checks and require a successful `CI result` before publishing full SHA tags through the main-only `docker-publish` environment. The backend runs as `node` without development dependencies or `config.env`. The VPS was unchanged.
- **Evidence** — [PR #27 checks](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52873638828) skipped publication. The [initial main run](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52873900502) published both images. Anonymous pulls matched both digests. The [frontend-only run](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52875996183) reused the Docker dependency layer and published only the frontend. The backend digest stayed unchanged. Local simulations covered failed checks.
- **Deployment inputs** — Verified linux/amd64 images after PR #28 are `ivoronko/ivops-frontend:5772b5b60c0fa71635abfe9ad6da7d319fa595a6` and `ivoronko/ivops-backend:6bae53ca43f9d86c5a1010b5a2826f1ce688e573`. Vite embedded `/api`. Host NGINX must forward `/api/` requests to the backend.
- **Learned** — Track each service's image tag independently. Source-only changes can reuse the Docker layer for `npm ci` while rebuilding the bundle.
- **Scope** — By agreement, skipped D03.2 and separate live publication tests for backend-only, both-application and documentation-only changes. The initial workflow change triggered both builds.

## Local development notes

CI and both Dockerfiles use Node.js 22. In the learner's shell, Homebrew previously took precedence over nvm; `nvm use 22` followed by `export PATH="$NVM_BIN:$PATH"` selected the intended version. Last recorded tests: 2 frontend (Vitest), 23 backend (Jest), with 9 existing backend lint warnings.
