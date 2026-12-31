# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D03 — Image publishing](stages/D03.md). Plan approved.
- **Status** — In progress.
- **Environment** — Local Docker Desktop, branch `d03-backend-image-experiment` from `543f24c` ([PR #26](https://github.com/IgorVoronkov/learn-DevOps/pull/26) merged).
- **Last verified step** — D03.4 publishing credentials. GitHub API confirmed the `DOCKERHUB_TOKEN` secret exists in `docker-publish` and `DOCKERHUB_USERNAME` matches `ivoronko`. Only branch `main` is allowed, with no tags or administrator bypass.
- **Scope** — D03.2 skipped by agreement. Existing action tags remain in use. The learner agreed to exclude `back/config.env` from the backend image.
- **Next action** — Locally, review change detection in `.github/workflows/ci.yml` and adapt it for pushes to `main` using the previous and new commit SHAs.
- **Blockers** — None. Docker Hub write access remains untested.

## Open questions

- The optimized backend build reported 6 npm audit findings (2 moderate, 3 high, 1 critical). Assess impact separately before public deployment.
- The frontend build reported 29 npm audit findings, including 5 critical. Assess dependency impact separately.
- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit running versus healthy containers, Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
