# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D04 — Automatic deployment to the VPS](stages/D04.md).
- **Status** — Pending.
- **Environment** — Local branch `d04-automatic-deployment` from main at `5772b5b`. The VPS is intentionally powered off to save costs.
- **Last verified step** — D03.4 [PR #28](https://github.com/IgorVoronkov/learn-DevOps/pull/28) merged. [Main CI](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52875996183) reused the npm ci layer and published only the frontend. Docker Hub confirmed the new frontend digest and unchanged backend tag and digest.
- **Next action** — Start D04.1 locally by rechecking npm audit findings in `front/` and `back/` and identifying which dependencies reach production.
- **Blockers** — None.

## Open questions

- The optimized backend build reported 6 npm audit findings (2 moderate, 3 high, 1 critical). Assess impact separately before public deployment.
- The frontend build reported 29 npm audit findings, including 5 critical. Assess dependency impact separately.
- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit running versus healthy containers, Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
