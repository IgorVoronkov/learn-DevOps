# Current Checkpoint

[Remaining stages](ROADMAP.md) · [Completed work](RESULTS.md)

- **Stage** — [D04 — Automatic deployment to the VPS](stages/D04.md).
- **Status** — In progress.
- **Environment** — Local branch `d04-automatic-deployment` from main at `5772b5b`. The VPS is running. The attached `learn-devops-ssh` security group allows TCP port 22 from all IPv4 addresses.
- **Last verified step** — [D04.6, substep 6.5, local preparation](stages/D04.6-ssh.md#read-only-workflow). The manual SSH check passed Actionlint, Pyflakes and 15 local SSH scenarios using disposable keys. PR review and authenticated runner verification remain pending.
- **Next action** — After explicit approval for this push, publish the changes on `d04-automatic-deployment` and open a PR into `main` for 6.5 review. Each substep and each push require separate approval.
- **Blockers** — None identified.

## Deferred findings

D04.1 dependency findings, uncapped pagination and raw URL metric labels remain unresolved and outside the local CI/CD exercise.

## Open questions

- Domain administrator identity verification remains postponed. Earlier notes recorded restrictions on registration operations until verification and payment through 2027-12-22; check the registrar account before renewal.
- `www.ivops.ru` was configured in DNS but not in NGINX or the certificate. Supporting it is optional.
- The starter frontend's image fallback can loop when external image hosts are unreachable. Defer unless it affects the exercise.

Keep only the current checkpoint and unresolved items here. Store durable outcomes in RESULTS and execution checklists in the active stage plan.
