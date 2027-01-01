# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D04 — Automatic deployment to the VPS](stages/D04.md).
- **Status** — In progress.
- **Environment** — Local branch `d04-automatic-deployment` from main at `5772b5b`. The VPS is powered on; SSH port 22 is allowed from the learner's current public IP in the cloud security group.
- **Last verified step** — D04.5. Host NGINX now proxies `https://ivops.ru` to the application: `/` to 127.0.0.1:8080 and `/api/` to 127.0.0.1:8090 with the prefix intact, `/api/metrics` returns 404 publicly while loopback metrics still work. HTTP redirects 301 to HTTPS, `/api/products?limit=1` returns `totalCount: 12`, public 8080/8090 are unreachable. Prior site file is in `~/ivops-backup-20270101/ivops.ru.before-d045`.
- **Next action** — D04.6 locally and on the VPS. Create a dedicated deployment key, verify the SSH host key from a trusted source, and restrict deployment credentials to a GitHub Environment for `main`.
- **Blockers** — None identified.

## Deferred findings

D04.1 dependency findings, uncapped pagination and raw URL metric labels remain unresolved and outside the local CI/CD exercise.

## Open questions

- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
