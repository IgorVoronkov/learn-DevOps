# Learning Progress

Use the [roadmap checklist](ROADMAP.md#stage-checklist) to see which stages are complete. Update this file before handing the work to a new session.

## Current checkpoint

- **Stage** — [S00 Hosting selection](ROADMAP.md#s00-hosting-selection).
- **Status** — In progress.
- **Environment** — Browser, in the Yandex Cloud management console.
- **Last verified step** — The learner selected Yandex Cloud and confirmed that the billing account is linked and active.
- **Next action** — Enter the configuration from the [S01 plan](S01-SERVER-ACCESS.md#vm-configuration) in the Compute Cloud creation form and check the total estimated cost before creating any resources. Record the confirmed estimate, close S00, and set the checkpoint to S01 with status `Pending`.

## Verified results and learning notes

### S00 — Hosting selection

- **Result** — The learner chose Yandex Cloud Compute Cloud. The proposed VM in the Russia region, zone `ru-central1-d`, uses Ubuntu 24.04 LTS, Intel Ice Lake with 2 vCPUs at a 50% baseline, 4 GB RAM, a 30 GB network SSD, and a public IPv4 address. It provides an x86-64 starting point for the application, PostgreSQL, and monitoring.
- **Evidence** — The learner confirmed active billing. The published rates give an estimate of RUB 2,650 for 720 hours of continuous operation, including the disk and public IPv4, before grants and paid extras. The console estimate still needs confirmation. [Compute Cloud rates](https://github.com/yandex-cloud/docs/blob/master/md-docs/compute/pricing.md) · [Public IP rates](https://yandex.cloud/ru/docs/vpc/pricing#prices-public-ip)
- **Learned** — The vCPU baseline is the guaranteed share of CPU time. Compute, storage, and public IPv4 each contribute to the cost. [vCPU performance levels](https://yandex.cloud/en/docs/compute/concepts/performance-levels)

## Repository setup

Created the private [IgorVoronkov/learn-DevOps](https://github.com/IgorVoronkov/learn-DevOps) repository and configured it as `origin`. Verified that `main` and `s00-hosting-selection` were pushed and that `main` is the default branch.

## Open questions and blockers

- Confirm the total estimate in the Compute Cloud creation form for `ru-central1-d`.
