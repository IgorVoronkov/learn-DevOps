# Learning Progress

Use the [roadmap checklist](ROADMAP.md#stage-checklist) to see which stages are complete. Update this file before handing the work to a new session.

## Current checkpoint

- **Stage** — [S00 Hosting selection](ROADMAP.md#s00-hosting-selection).
- **Status** — In progress.
- **Environment** — Browser, in the Oracle Cloud sign-up form.
- **Last verified step** — Compared four VPS plans and selected Oracle Cloud Always Free as the primary option. Frankfurt is a candidate home region.
- **Next action** — In the next session, check sign-up eligibility and the available card verification method for the account country, then choose and record the home region before submitting registration. Close S00 once the region is confirmed. Provision the VPS and verify SSH in S01.

## Verified results and learning notes

### S00 — Hosting selection

- **Result** — Oracle Cloud Always Free, Ampere A1 Flex, is the primary choice. The target is one ARM64 instance with Ubuntu 24.04 LTS, 2 OCPUs, 12 GB RAM, and a public IPv4 address. The expected cost is USD 0 per month within the Always Free limits. The memory provides room for the application, PostgreSQL, and monitoring. [Always Free resources](https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier_topic-Always_Free_Resources.htm)
- **Evidence** — Oracle documents a free allowance of 2 OCPUs, 12 GB RAM, and 200 GB of block storage across eligible volumes. Account eligibility and instance capacity still need verification. [Free Tier FAQ](https://www.oracle.com/cloud/free/faq/)
- **Learned** — The home region is set at sign-up and determines where the free instance can be created. Oracle may reclaim idle instances. Application images must be built for `linux/arm64`, and all service images need ARM64 support. [Sign-up guide](https://docs.oracle.com/en-us/iaas/Content/GSG/Tasks/signingup_topic-Sign_Up_for_Free_Oracle_Cloud_Promotion.htm)
- **Fallbacks** — Contabo Cloud VPS 4 for more memory and disk among the paid options, OVHcloud VPS-1 for the lowest monthly euro price in the comparison, and FirstVDS Razgon SSD for payment through Russia's Faster Payments System (SBP).

## Repository setup

Created the private [IgorVoronkov/learn-DevOps](https://github.com/IgorVoronkov/learn-DevOps) repository and configured it as `origin`. Verified that `main` and `s00-hosting-selection` were pushed and that `main` is the default branch.

## Open questions and blockers

- Confirm whether Oracle accepts sign-up and card verification for the account country.
- Choose the home region before completing registration and check Always Free A1 capacity there when provisioning.
