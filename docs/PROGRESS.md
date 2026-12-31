# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D03 — Image publishing](stages/D03.md). Plan approved.
- **Status** — In progress.
- **Environment** — Local Docker Desktop, branch `d03-backend-image-experiment` from `543f24c` ([PR #26](https://github.com/IgorVoronkov/learn-DevOps/pull/26) merged).
- **Last verified step** — D03.4 local private-file review. Inspected both build contexts, configs and all 21 layers of linux/amd64 images `1d428fc3c010` and `7d70b0f7da7f`. No project credentials or private files detected. The publishing workflow has passed local simulations only.
- **Scope** — D03.2 skipped by agreement. Existing action tags remain in use. The learner agreed to exclude `back/config.env` from the backend image.
- **Next action** — On GitHub Actions, verify that both PR builds pass, both publishing jobs skip and `CI result` succeeds before merging.
- **Blockers** — None. Docker Hub write access remains untested.

## Open questions

- The optimized backend build reported 6 npm audit findings (2 moderate, 3 high, 1 critical). Assess impact separately before public deployment.
- The frontend build reported 29 npm audit findings, including 5 critical. Assess dependency impact separately.
- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit running versus healthy containers, Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
