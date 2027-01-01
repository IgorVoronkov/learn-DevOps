# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D04 — Automatic deployment to the VPS](stages/D04.md).
- **Status** — In progress.
- **Environment** — Local branch `d04-automatic-deployment` from main at `5772b5b`. The VPS is intentionally powered off to save costs.
- **Last verified step** — D04.3. Local selective and combined deployments passed with the D03 target tags. A missing image returned exit 1 without changing containers or version records. The disposable stack was removed. D04.2 volume `d042practice_pgdata` retains `persist-0101` (test user and database `d042`).
- **Next action** — D04.4 on the VPS. Power on the VM and verify SSH identity, Docker, Compose, curl, Python 3 and disk space before syncing /opt/ivops.
- **Blockers** — None identified. Keep metrics private before public rollout in D04.5.

## Deferred findings

D04.1 dependency findings, uncapped pagination and raw URL metric labels remain unresolved and outside the local CI/CD exercise.

## Open questions

- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
