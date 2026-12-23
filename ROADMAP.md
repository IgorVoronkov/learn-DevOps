# DevOps Course Roadmap

Work through the four parts of [Day 3](https://devops.it-incubator.io/chapter-3) in order. The goal is a React and Node.js monorepo deployed over HTTPS from GitHub Actions, with metrics, logs, and the Portainer assignment complete. Review material from Days 1 and 2 when a stage calls for it.

Start each stage in a new session. Begin with the recorded checkpoint and next action in [PROGRESS.md](PROGRESS.md). Each stage has an independent practice step and an exit check.

## Stage checklist

Check off a stage once its exit check passes.

- [x] [S00 Hosting selection](#s00-hosting-selection)
- [x] [S01 Server access](#s01-server-access)
- [x] [S02 Docker on the server](#s02-docker-on-the-server)
- [x] [S03 Public HTTPS entry point](#s03-public-https-entry-point)
- [x] [S04 Server Compose configuration](#s04-server-compose-configuration)
- [ ] [D01 Local application stack](#d01-local-application-stack)
- [ ] [D02 Change-aware CI checks](#d02-change-aware-ci-checks)
- [ ] [D03 Image publishing](#d03-image-publishing)
- [ ] [D04 Automatic deployment to the VPS](#d04-automatic-deployment-to-the-vps)
- [ ] [M01 Application metrics](#m01-application-metrics)
- [ ] [M02 Container logs](#m02-container-logs)
- [ ] [M03 Grafana over HTTPS](#m03-grafana-over-https)
- [ ] [A01 Portainer](#a01-portainer)

## Server preparation

[Course lesson](https://devops.it-incubator.io/chapter-3/1-server)

### S00 Hosting selection

- **Start with** the Day 3 server requirements and the learner's budget, acceptable regions, and available payment methods.
- **Steps** — Compare two or three VPS plans for Ubuntu 22.04 or 24.04, a public IP, and resources for the application, PostgreSQL, and monitoring. Check region, payment options, and total monthly cost, including any required extras. If no plan fits, record the blocker and keep the checkpoint on S00.
- **Practice** — Review one provider's plan details and explain which requirements it meets and how its monthly cost is calculated.
- **Done when** — `PROGRESS.md` records the chosen provider, plan, region, total monthly cost, and reason for the choice.

### S01 Server access

- **Start with** the VPS plan selected in S00 and an SSH public key.
- **Steps** — Provision the VPS if needed. Identify the host and login user, connect from the local terminal, and check the Ubuntu release and existing services. Identify the public IP and the domain or subdomain intended for the project.
- **Practice** — Connect over SSH and use the remote shell to identify the user and OS.
- **Done when** — Key-based SSH works as the intended user on Ubuntu 22.04 or 24.04, and the public IP and domain status are known.

### S02 Docker on the server

- **Start with** verified SSH access and the server inventory from S01.
- **Steps** — Check the current Docker installation, install or complete Docker Engine and the Compose v2 plugin as needed, and confirm how the deployment user will run Compose.
- **Practice** — Inspect `docker version` and explain which part of the output comes from the daemon.
- **Done when** — The intended deployment user can run a test container and `docker compose version` succeeds on the server.

### S03 Public HTTPS entry point

- **Start with** the server's public IP and control of the project domain or subdomain.
- **Steps** — Verify that the VPS has a static public IPv4 address before pointing DNS at it. Set up the NGINX site, point DNS to the server, and issue a Let's Encrypt certificate with Certbot. Use a temporary response to verify HTTPS before application containers exist. If using Cloudflare, check the configured record and verify the origin separately when proxying is enabled.
- **Practice** — Set or inspect the DNS record, validate the NGINX configuration, and request the site from the local terminal. Use a sample `502 Bad Gateway` response and NGINX error log to identify which connection failed.
- **Done when** — `nginx -t` passes on the server, the public hostname returns the expected response over HTTPS, and the origin presents a valid certificate for that hostname.

### S04 Server Compose configuration

- **Start with** Docker, the NGINX site, and the course's application topology.
- **Steps** — Prepare the application directory and a private server `.env`. Define frontend, backend, and PostgreSQL services in the root `docker-compose.yml`. Use image variables for the applications, a persistent database volume, and consistent upstream ports for NGINX and Compose. Keep the versioned Compose file as the source for the server copy.
- **Practice** — Trace how Compose reads an image variable and how the backend reaches the database by service name.
- **Done when** — `docker compose config --quiet` succeeds on the VPS with private environment values and syntactically valid placeholder image references. D03 verifies published image availability and D04 verifies server startup.

## Deployment automation

[Course lesson and starter project link](https://devops.it-incubator.io/chapter-3/2-deploy)

### D01 Local application stack

- **Start with** the Compose service layout from S04 and the course starter application.
- **Steps** — Bring the React and Node.js applications into `front/` and `back/` and inspect their npm scripts and runtime requirements. Review or add each Dockerfile, build both images locally, and verify the frontend, API, and database together with the root Compose file.
- **Practice** — Build one image and use container logs and health status to verify startup. In the local stack, use the same checks to diagnose a deliberately incorrect API health check and restore it.
- **Done when** — The frontend loads locally, the API health check succeeds, and an API request that uses PostgreSQL succeeds.

### D02 Change-aware CI checks

- **Start with** a working local stack and permission to push the project to GitHub.
- **Steps** — Verify lint and test commands for both applications locally. Create or connect the GitHub repository if needed, verify `origin`, push `main`, and confirm GitHub Actions is enabled. Add a reusable workflow for lint and tests. On pushes to `main`, detect changes in the actual `front/` and `back/` paths and run checks for each affected service. Represent the two services independently so a single push can affect both.
- **Practice** — Predict which jobs run for a frontend-only change, a two-service change, and a Markdown-only change. Compare the predictions with Actions results. Diagnose a deliberately failing test locally using the same command as CI, then find the equivalent failure in a sample Actions log.
- **Done when** — A frontend-only push checks only `front/`, a backend-only push checks only `back/`, a push touching both checks both, and a documentation-only push skips application checks.

### D03 Image publishing

- **Start with** change-aware CI, working Dockerfiles, and access to Docker Hub.
- **Steps** — Configure registry credentials in GitHub Actions and build and push one image per changed service after its checks pass. Tag the images with the commit SHA. Publish initial images for both services so the first server deployment can start the full stack.
- **Practice** — Match an Actions run and commit SHA to the resulting image tag in the registry.
- **Done when** — Both initial images can be pulled by tag, and a successful single-service change publishes only that service's image.

### D04 Automatic deployment to the VPS

- **Start with** both application images in the registry, the server Compose configuration, and deployment credentials in GitHub Actions.
- **Steps** — Install the versioned Compose file on the server, initialize both image references, and run the first deployment. Add the SSH deployment job, serialize updates to the shared `.env`, and update only the affected application image tags. Wire NGINX to the loopback upstreams and verify how to redeploy the preceding working tags if needed.
- **Practice** — Follow a commit from the Actions run through its image tag to the running container and confirm which other service stayed on its previous tag. On the training stack, redeploy the preceding working tag, verify it, and restore the current tag.
- **Done when** — The frontend loads and a database-backed API request succeeds over public HTTPS. A push changing one service deploys its new tag while preserving the other, and a push changing both deploys both tags. A test record remains readable through the API after an application redeployment.

## Monitoring

[Course lesson](https://devops.it-incubator.io/chapter-3/3-monitoring)

### M01 Application metrics

- **Start with** the deployed API and a reachable metrics endpoint on the Compose network. Add metrics instrumentation if the starter needs it.
- **Steps** — Add Prometheus and Grafana to Compose, configure Prometheus to scrape the backend, connect it as a Grafana data source, and load the backend dashboard from the lesson. Keep the Compose and monitoring files in the repository. Manually copy the updated Compose file and its referenced configuration files to the VPS, validate with the existing server `.env`, and apply the changes while preserving the deployed application tags.
- **Practice** — Send an API request and find its effect in a metric or dashboard panel. Use a sample scrape error to explain why a Prometheus target is `DOWN` and which check could confirm the cause.
- **Done when** — The backend scrape target is up and a backend metric sampled after the test request is visible in Grafana.

### M02 Container logs

- **Start with** the running Compose project and a working Grafana instance.
- **Steps** — Add Loki and a log collector, connect Loki to Grafana, and load the logs dashboard. Deliver the updated Compose and monitoring files to the VPS using the process from M01. Use Grafana Alloy for the collector on a new installation. The course uses Promtail, which [reached end of life in March 2026](https://grafana.com/docs/loki/latest/send-data/promtail/).
- **Practice** — Generate an application log entry and find it in Grafana by container label. Filter to the API service and find the entry for a specific harmless error, such as a request to an unknown route if the API logs it.
- **Done when** — A newly generated container log is visible in Grafana through Loki and can be filtered to the correct service.

### M03 Grafana over HTTPS

- **Start with** working metrics and log dashboards and control of a Grafana subdomain.
- **Steps** — Set up DNS, add the Grafana NGINX site, issue a certificate, and verify authenticated access over HTTPS. Keep the data sources and collector on the internal network.
- **Practice** — Trace a browser request from the hostname through NGINX to Grafana.
- **Done when** — Grafana loads at its HTTPS hostname, requires a login, and shows both dashboards after login.

## Final assignment

[Course assignment and acceptance criteria](https://devops.it-incubator.io/chapter-3/4-dz)

### A01 Portainer

- **Start with** the working Compose project and control of a Portainer subdomain.
- **Steps** — Add Portainer Community Edition and a persistent volume, configure the subdomain and NGINX with HTTPS, create the admin account, and connect Portainer to the local Docker environment. Keep the Portainer upstream bound to loopback for NGINX.
- **Practice** — Reuse the Grafana deployment pattern to propose the Compose service and NGINX site before comparing them with the course example.
- **Done when** — Portainer is accessible over HTTPS, lists the running project containers after login, and retains its data after the container is recreated with the same volume.
