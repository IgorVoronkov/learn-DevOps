# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D03 — Image publishing](stages/D03.md). Plan approved.
- **Status** — In progress.
- **Environment** — D03.1 branch `d03-image-publishing`, [PR #25](https://github.com/IgorVoronkov/learn-DevOps/pull/25) into `main`.
- **Last verified step** — D03.1. [All eight CI jobs passed in the initial run](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52799946307), including both image builds and `CI result`. Failed builds were simulated locally. The deliberate failure in the PR was skipped by agreement.
- **Next action** — In the next session, create a D03.2 branch from the latest `main` and review external actions in `.github/workflows/` and their upstream releases.
- **Blockers** — None for D03.2. Docker Hub access remains unverified and is needed for D03.4.

## Open questions

- Before publishing in D03.4, review tracked `back/config.env`. The local backend image contains `/app/config.env`. Its database settings include a password field. The frontend build also reported 29 npm audit findings, including 5 critical. Assess dependency impact separately.
- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit running versus healthy containers, Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
