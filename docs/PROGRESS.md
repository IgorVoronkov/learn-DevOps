# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D04 — Automatic deployment to the VPS](stages/D04.md).
- **Status** — In progress.
- **Environment** — Local branch `d04-automatic-deployment` from main at `5772b5b`. The VPS is intentionally powered off to save costs.
- **Last verified step** — D04.1. Local Node 22 audits flagged 6 backend and 5 frontend packages with `--omit=dev`. Vite included Axios and React Router but excluded form-data and follow-redirects. Product routes are read-only. Dependency findings, uncapped pagination and raw URL metric labels remain unresolved and are outside the local CI/CD exercise.
- **Next action** — Start D04.2 locally by reviewing ports, health checks and restart policies in `docker-compose.yml`.
- **Blockers** — None for local preparation. Verify metrics are private before public rollout in D04.5.

## Open questions

- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit running versus healthy containers, Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
