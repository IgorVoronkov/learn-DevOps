# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D04 — Automatic deployment to the VPS](stages/D04.md).
- **Status** — In progress.
- **Environment** — Local branch `d04-automatic-deployment` from main at `5772b5b`. The VPS is running. The attached `learn-devops-ssh` security group allows TCP port 22 from all IPv4 addresses.
- **Last verified step** — [D04.5](stages/D04.md#manual-deployment). HTTPS served the frontend and API while public metrics returned 404.
- **Current substep** — [D04.6, substep 6.1](stages/D04.6-ssh.md). Direct SSH from the Mac worked through `en0` and timed out over the VPN. The [diagnostic workflow](../.github/workflows/ssh-reachability.yml) passed actionlint 1.7.12 and five local tests. Runner connectivity remains unverified.
- **Next action** — After explicit push approval, publish the workflow on `d04-automatic-deployment` and verify the TCP connection and SSH greeting in the GitHub Actions run. Each substep and each push require separate approval.
- **Blockers** — The first runner test requires a push to the feature branch.

## Deferred findings

D04.1 dependency findings, uncapped pagination and raw URL metric labels remain unresolved and outside the local CI/CD exercise.

## Open questions

- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- Revisit Docker socket permissions and SSH host key verification during relevant practice. The starter frontend's image fallback can loop when external image hosts are unreachable; defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
