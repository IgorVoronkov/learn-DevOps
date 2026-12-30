# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D03 — Image publishing](stages/D03.md). Plan approved.
- **Status** — In progress.
- **Environment** — D03.3 branch `d03-secure-workflow-dependencies`, [PR #26](https://github.com/IgorVoronkov/learn-DevOps/pull/26) into `main`.
- **Last verified step** — D03.3. All eight jobs passed in the [initial run](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52822853203/attempts/1) and [rerun](https://github.com/IgorVoronkov/learn-DevOps/actions/runs/52822853203/attempts/2). Both image builds reused `RUN npm ci` from separate GitHub Actions caches. The frontend also reused its Vite build.
- **Scope** — D03.2 skipped by agreement. Existing action tags remain in use. Keep the starter project's `back/config.env` handling unchanged for the course.
- **Next action** — After PR #26 merges, start D03.4 in a new session by verifying Docker Hub access and the proposed repository names.
- **Blockers** — None for D03.3. Docker Hub access remains unverified.

## Open questions

- The tracked `back/config.env` is copied into the backend image and can enter the build cache. Treat its contents as public. Verify that no live credentials are included before publishing in D03.4.
- The frontend build reported 29 npm audit findings, including 5 critical. Assess dependency impact separately.
- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit running versus healthy containers, Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
