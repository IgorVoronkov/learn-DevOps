# Remaining Course Roadmap

Follow [Day 3](https://devops.it-incubator.io/chapter-3) in order. Completed work is in [RESULTS.md](RESULTS.md); the current checkpoint is in [PROGRESS.md](PROGRESS.md).

## Remaining stages

- [ ] **D03 — Image publishing.** Validate image builds in CI and publish affected applications to Docker Hub with commit SHA tags; verify both initial images can be pulled.
- [ ] **D04 — Automatic deployment to the VPS.** Deploy from GitHub Actions, verify the application over HTTPS, preserve data and unaffected service versions, and practice manual rollback.
- [ ] **M01 — Application metrics.** Collect backend metrics with Prometheus and display a verified application dashboard in Grafana.
- [ ] **M02 — Container logs.** Collect logs with Grafana Alloy and Loki; find and filter new application logs in Grafana.
- [ ] **M03 — Grafana over HTTPS.** Provide authenticated access through a dedicated hostname with a valid certificate and working metrics and logs.
- [ ] **A01 — Portainer.** Complete the final assignment: manage the project's containers through Portainer over HTTPS with persistent configuration.

## Planning

Before each stage, agree on a detailed plan in `docs/stages/<stage ID>.md` and link it from the stage above. Include implementation steps, practice and an exit check. No implementation plans are active yet.

Carry these existing decisions into the relevant plans:

- **D03:** PR builds cannot publish; trusted publishing follows successful checks on `main`. Review and pin external actions before adding credentials, configure Dependabot, and verify separate Docker build caches. Account for the frontend's build-time API URL and the difference between PR and push change detection.
- **D04:** Verify the SSH host key, scope deployment credentials, serialize shared environment updates and preserve all intended updates across rapid merges. Use bounded readiness and content checks, review restart policies, and verify rollback and database persistence.
- **Monitoring:** Keep Compose and monitoring configuration in Git; deliver them to the VPS without replacing application tags. Use Alloy for the new log collection setup.

Keep optional architecture and tooling improvements outside the course scope. After a stage passes its exit check, summarize it in RESULTS, remove its roadmap entry and detailed plan, and advance the checkpoint. Git retains prior plans and evidence.
