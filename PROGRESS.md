# Learning Progress

Use the [roadmap checklist](ROADMAP.md#stage-checklist) to see which stages are complete. Update this file before handing the work to a new session.

## Current checkpoint

- **Stage** — [S01 Server access](ROADMAP.md#s01-server-access).
- **Status** — Pending.
- **Environment** — Mac terminal.
- **Last verified step** — The learner confirmed the VM estimate of approximately RUB 2,300 per month for continuous operation.
- **Next action** — Copy the existing Ed25519 public key to the clipboard as described in the [S01 plan](S01-SERVER-ACCESS.md#1-prepare-the-ssh-public-key-on-the-mac).

## Verified results and learning notes

### S00 — Hosting selection

- **Result** — The learner chose Yandex Cloud Compute Cloud. The proposed VM in the Russia region, zone `ru-central1-d`, uses Ubuntu 24.04 LTS, Intel Ice Lake with 2 vCPUs at a 50% baseline, 4 GB RAM, a 30 GB network HDD, and a public IPv4 address. The HDD fits the expected light use of PostgreSQL and monitoring while reducing the monthly cost.
- **Evidence** — The learner confirmed active billing and a total console estimate of approximately RUB 2,300 per month with the HDD and public IPv4. The console showed approximate monthly disk costs of RUB 100 for HDD and RUB 400 for SSD. [Compute Cloud rates](https://yandex.cloud/ru/docs/compute/pricing) · [Public IP rates](https://yandex.cloud/ru/docs/vpc/pricing#prices-public-ip)
- **Learned** — The vCPU baseline is the guaranteed share of CPU time. Stopping the VM pauses vCPU and RAM billing. The disk and any reserved static public IPv4 remain billable. [vCPU performance levels](https://yandex.cloud/en/docs/compute/concepts/performance-levels) · [Compute Cloud rates](https://yandex.cloud/ru/docs/compute/pricing) · [Public IP rates](https://yandex.cloud/ru/docs/vpc/pricing#prices-public-ip)

## Repository setup

Created the private [IgorVoronkov/learn-DevOps](https://github.com/IgorVoronkov/learn-DevOps) repository and configured it as `origin`. Verified that `main` and `s00-hosting-selection` were pushed and that `main` is the default branch.

## Open questions and blockers

- None.
