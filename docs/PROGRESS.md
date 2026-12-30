# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D03 — Image publishing](stages/D03.md). Plan approved.
- **Status** — Pending.
- **Environment** — Local branch `d03-image-publishing`. The stage plan is approved and implementation has not started.
- **Last verified step** — D02.8.8 and its exit check passed on `4c1ffb1`; results merged in [PR #23](https://github.com/IgorVoronkov/learn-DevOps/pull/23).
- **Next action** — Start D03.1 locally by tracing the proposed build argument `VITE_BACKEND_URL=/api` through `front/Dockerfile` to the product request in `HomePage.jsx`.
- **Blockers** — None for D03.1. Docker Hub access remains unverified and is needed for D03.4.

## Open questions

- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit running versus healthy containers, Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
