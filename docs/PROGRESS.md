# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — D03 — Image publishing.
- **Status** — Pending.
- **Environment** — Local branch `docs-simplify-course-context`, based on `main` at `aae8767`; documentation revision only.
- **Last verified step** — D02.8.8 and its exit check passed on `4c1ffb1`; results merged in [PR #23](https://github.com/IgorVoronkov/learn-DevOps/pull/23).
- **Next action** — In a new session with the latest course files, inspect both Dockerfiles and CI locally, then agree on `docs/stages/D03.md` before implementation.
- **Blockers** — None recorded for D03. Registry access will be checked during planning.

## Open questions

- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit running versus healthy containers, Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
