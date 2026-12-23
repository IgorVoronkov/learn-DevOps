# D01 — Local application stack plan

Parent stage: [ROADMAP.md](../ROADMAP.md#d01-local-application-stack)

This plan splits D01 into sessions. Work happens on the `d01-local-application-stack`
branch. Start each step in a new session on that branch, read
[ROADMAP.md](../ROADMAP.md) and [PROGRESS.md](../PROGRESS.md), then follow the first step
whose status is not `Completed`.

Each step ends with its own commit on `d01-local-application-stack` that includes the step's
files plus its updates to this plan and `PROGRESS.md`. Prepare the diff first and commit only
after explicit approval for that exact git action; push or merge only with separate approval.

## Goal and boundaries

D01 brings the course starter applications into the monorepo, reviews their Dockerfiles,
builds both images locally, and verifies the frontend, API, and PostgreSQL together through
the existing root `docker-compose.yml`.

Out of scope for D01:

- GitHub Actions, lint/test automation, and change detection — D02. Inspect npm scripts only.
- Publishing images to Docker Hub or using commit-SHA tags — D03. Local tags are used here.
- VPS changes, server `.env`/Compose updates, NGINX wiring, and deployment — D04. Do not
  connect to or change the VPS in D01; host NGINX keeps serving the S03 static response.
- Monitoring, logs, Grafana, and Portainer — M01–M03 and A01.

The root `docker-compose.yml` stays the source of truth. Do not copy the starter's
`docker-compose.yaml`: it uses `build:` contexts, fixed image names, and a separate `db-init`
service instead of the S04 image-variable contract. Use it only as reference for build-time
arguments and healthcheck behavior.

## Agreed contract

- **Starter source:** `https://github.com/it-incubator/final-project` pinned at commit
  `5b6d95f4907c152237e2963e43fc79c5abf07133`. Copy `backend/` into `back/` and `frontend/`
  into `front/`. Exclude the generated `backend/coverage/` directory, `node_modules`, build
  output, and starter root files (`docker-compose.yaml`, root `.gitignore`). Keep per-app
  `.dockerignore` and `front/.gitignore`.
- **Backend runtime:** Node.js 22 Alpine image; listens on port `3001`. `server.js` serves
  `/api/health`, `/api/products` (paginated PostgreSQL query), and `/api/metrics` (already
  present for a later stage). It reads `./config.env` via dotenv, but dotenv does not
  override variables already set in the environment, so Compose values
  (`DB_HOST=db`, `DB_PORT=5432`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`) take precedence.
  Container command runs `node scripts/setup-database.js && npm start`; the setup script
  creates the `products` table and seeds 12 products only when the table is empty, and its
  catch block logs errors without failing the command — watch for this during diagnosis.
- **Frontend runtime:** Vite 7 and React 19; multi-stage build produces static files served
  by `nginx:alpine` on port `80`. `VITE_BACKEND_URL` is a build-time argument baked into the
  browser bundle (`${import.meta.env.VITE_BACKEND_URL}/products`). For the local stack its
  value must be `http://127.0.0.1:8090/api`, because the browser calls the loopback-published
  backend port, not the Compose service name.
- **Local endpoints:** frontend `http://127.0.0.1:8080`, backend
  `http://127.0.0.1:8090`, database reachable only inside the Compose network through `db`.
- **Local images:** tags match the local root `.env`:
  - `BACKEND_IMAGE=ivops-backend:local`
  - `FRONTEND_IMAGE=ivops-frontend:local`
- **Local `.env`:** root `.env` (already gitignored) with `DB_USER=ivops_app`, `DB_NAME=ivops`,
  a locally generated `DB_PASSWORD`, and the two local image tags above. Keep the password out
  of Git, chat, logs, and `PROGRESS.md`; never run bare `docker compose config` because it
  prints resolved secrets. Use `docker compose config --quiet` or `config --images`.
  `.env.example` stays placeholder-only.
- **Build commands for repeatability:**
  - `docker build -t ivops-backend:local ./back`
  - `docker build --build-arg VITE_BACKEND_URL=http://127.0.0.1:8090/api -t ivops-frontend:local ./front`
- **Environment:** local macOS terminal in the repository. If Docker or Compose is
  unavailable locally, record a blocker instead of skipping verification.

## Progress checklist

- [x] D01.1 — Import starter applications into `front/` and `back/`
- [x] D01.2 — Review Dockerfiles and prepare private local `.env`
- [x] D01.3 — Build backend and frontend images locally
- [x] D01.4 — Run full local stack and verify frontend, health, and PostgreSQL-backed API
- [ ] D01.5 — Practice check, close D01, hand off to D02

Update this checklist and `PROGRESS.md` at the end of every session. While unfinished steps
remain, keep the checkpoint on D01 with status `In progress` and set the next action to the
next step ID and title.

## D01.1 — Import starter applications into `front/` and `back/`

**Status:** Completed

**Goal:** Add the course starter applications to the monorepo layout and record their npm
scripts and runtime requirements before changing images or starting containers.

**Where:** Local terminal in the repository on `d01-local-application-stack`.

- [x] Confirm the branch and clean working tree (`git status`), and that `front/` and `back/`
      do not exist yet.
- [x] Fetch the starter repository at commit `5b6d95f4907c152237e2963e43fc79c5abf07133`
      (for example a shallow clone in a temporary directory outside the repository). Copy
      `backend/` to `back/` and `frontend/` to `front/`, excluding `backend/coverage/`,
      `node_modules`, build output, and starter root files.
- [x] Review `back/.dockerignore`, `front/.dockerignore`, `front/.gitignore`, and root
      `.gitignore`: ensure Git ignores `node_modules/`, `dist/`, coverage output, and local
      `.env`; keep starter `back/config.env` only as documented local defaults (no real
      secrets) and confirm it is overridden by Compose environment variables.
- [x] Inspect and record the runtime contract: `back/package.json` scripts (`start`, `lint`,
      `test`, `setup:db`), `back/server.js` port and routes, `back/scripts/setup-database.js`
      seeding and error behavior, `front/package.json` scripts (`dev`, `build`, `lint`,
      `test`), `VITE_BACKEND_URL` usage in frontend pages, and nginx static serving.
- [x] Do not edit Dockerfiles (D01.2), build images (D01.3), start containers (D01.4), or
      touch the VPS/NGINX.
- [x] Update this plan, `PROGRESS.md`, show the diff, and commit after approval (suggested
      message: `Add D01 starter applications`).

**Done when:** `front/` and `back/` contain the starter sources without generated artifacts,
the npm scripts and runtime contract are recorded, and the step is committed.

**Recorded runtime contract (D01.1):**

- **Source import:** Starter commit `5b6d95f4907c152237e2963e43fc79c5abf07133` copied from
  `backend/` to `back/` and from `frontend/` to `front/`. `backend/coverage/`,
  `node_modules`, build output, and starter root files were not imported; both per-app
  `.dockerignore` files and `front/.gitignore` were kept.
- **Backend scripts (`back/package.json`):** `start` runs `node server.js`; `dev` runs
  `nodemon server.js`; `setup:db` runs `node scripts/setup-database.js`; `lint` runs
  `eslint .`; `test` runs `jest`; `test:coverage` runs `jest --coverage`.
- **Backend runtime (`back/server.js`, `back/routes/products.js`, `back/config.js`):**
  Express listens on `process.env.PORT || 3001`. `GET /api/health` returns
  `{ "status": "OK", "message": "Сервер работает!" }`. `GET /api/products` returns a
  `products` array and `pagination` (`currentPage`, `totalPages`, `totalCount`, `hasNext`,
  `hasPrev`) using `page=1`, `limit=12`, and optional `search`; `GET /api/products/:id`
  returns one product or `404`; `GET /api/products/search/:query` searches by name and
  description; `GET /api/metrics` exposes Prometheus metrics for later monitoring work.
  The app also uses `cors`, `helmet`, `morgan`, and JSON/urlencoded body parsing.
- **Backend configuration and database setup:** `server.js` and
  `scripts/setup-database.js` call `dotenv.config({ path: './config.env' })`.
  `back/config.env` contains local defaults only (`localhost`, port `5433`, database
  `ecommerce_demo`, user and password `postgres`, app port `3001`). dotenv does not
  override variables already present in the environment, so the S04 Compose values
  (`DB_HOST=db`, `DB_PORT=5432`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`) take precedence in
  containers. `GET /api/products` and `scripts/setup-database.js` use the `DB_*` variables
  to query PostgreSQL.
- **Database seeding behavior:** `scripts/setup-database.js` creates the `products` table
  with `CREATE TABLE IF NOT EXISTS`, skips seeding when rows already exist, and otherwise
  inserts 12 products. Its `catch` block logs the error without rethrowing or setting a
  non-zero exit code, and `finally` closes the pool. The backend image command is
  `node scripts/setup-database.js && npm start`, so a setup failure currently does not
  stop `npm start`; this must be considered during D01.4 diagnosis.
- **Frontend scripts (`front/package.json`):** `dev` runs `vite`; `build` runs
  `vite build`; `preview` runs `vite preview`; `lint` runs `eslint .`; `test` runs
  `vitest run`; `test:ui` runs `vitest`.
- **Frontend runtime (`front/src/pages`, `front/vite.config.js`):** React 19, Vite 7,
  React Router 7, axios, and lucide-react. `HomePage.jsx` requests
  `${import.meta.env.VITE_BACKEND_URL}/products`; `ProductPage.jsx` requests
  `${import.meta.env.VITE_BACKEND_URL}/products/${id}`. Vite replaces
  `VITE_BACKEND_URL` at build time, so the browser bundle must be built with
  `http://127.0.0.1:8090/api` for the local stack. `front/Dockerfile` accepts it as build
  argument `VITE_BACKEND_URL`; its production stage copies `/app/dist` into
  `nginx:alpine` at `/usr/share/nginx/html` and exposes port `80` with a static nginx
  server (no API proxy).
- **Backend image (observed, unchanged in D01.1):** `back/Dockerfile` uses
  `node:22-alpine` for build and production, installs `curl` for the healthcheck, exposes
  port `3001`, and runs `node scripts/setup-database.js && npm start`.
- **Ignore rules:** Root `.gitignore` now ignores `.env` plus generated `node_modules/`,
  `dist/`, and `coverage/` directories at any depth. `front/.gitignore` also covers
  `node_modules`, `dist`, and local env files, and both `.dockerignore` files remain from
  the starter. No generated artifacts or real secrets were imported.

## D01.2 — Review Dockerfiles and prepare private local `.env`

**Status:** Completed

**Goal:** Confirm both Dockerfiles match the S04 Compose contract and prepare the private
local environment with local image tags.

**Where:** Local terminal in the repository on `d01-local-application-stack`.

- [x] Check local Docker and Compose: `docker version` and `docker compose version`.
- [x] Review `back/Dockerfile` and `front/Dockerfile` against the contract: backend Node 22
      Alpine, `curl` installed for the healthcheck, port `3001`, command runs
      `setup-database.js && npm start`; frontend multi-stage build with
      `ARG VITE_BACKEND_URL` and `nginx:alpine` on port `80`. Assess deterministic installs
      (`npm install` versus `npm ci`) and make only justified minimal changes. Keep root
      `docker-compose.yml` using `image:` variables without adding `build:` sections.
- [x] Create root `.env` from `.env.example` with `DB_USER=ivops_app`, `DB_NAME=ivops`,
      a locally generated `DB_PASSWORD` (never printed or committed), and local tags
      `BACKEND_IMAGE=ivops-backend:local`, `FRONTEND_IMAGE=ivops-frontend:local`. Verify
      `git check-ignore -v .env` confirms it is ignored.
- [x] Validate with `docker compose config --quiet` and `docker compose config --images`;
      confirm services `db`, `backend`, `frontend` and images `postgres:16`,
      `ivops-backend:local`, `ivops-frontend:local`. Do not run bare `config`.
- [x] Update this plan, `PROGRESS.md`, show the diff, and commit after approval (include any
      Dockerfile fix plus tracking updates; suggested message: `Review D01 Dockerfiles and
      local environment`).

**Done when:** Dockerfiles are reviewed and match the contract, the private local `.env`
exists with local tags, `docker compose config --quiet` succeeds, and the step is committed.

**Recorded checks (D01.2):**

- **Local Docker:** Docker Desktop 4.99.0 was started from `/Applications/Docker.app`;
  `docker version` shows Client and Server (Engine) `29.9.3` (`linux/arm64`), and
  `docker compose version` returns `v5.7.0`.
- **Dockerfile review:** `back/Dockerfile` matches the S04 contract (`node:22-alpine`,
  `curl` installed, `EXPOSE 3001`, command `node scripts/setup-database.js && npm start`).
  Its only change is `npm install` → `npm ci`, justified by the committed
  `back/package-lock.json` (lockfileVersion 3) and matching `front/Dockerfile`;
  `front/Dockerfile` already matches the contract (multi-stage build, `ARG VITE_BACKEND_URL`,
  `nginx:alpine`, port `80`, `npm ci`) and was left unchanged. Root `docker-compose.yml`
  still uses `image:` variables with no `build:` sections.
- **Local `.env`:** root `.env` is mode `600`, contains the five agreed keys, and is ignored
  via `.gitignore:1:.env`. The generated `DB_PASSWORD` was not printed or stored elsewhere.
- **Compose validation:** `docker compose config --quiet` succeeded; `config --services`
  returned `db`, `backend`, `frontend`; `config --images` returned `postgres:16`,
  `ivops-backend:local`, `ivops-frontend:local`.

## D01.3 — Build backend and frontend images locally

**Status:** Completed

**Goal:** Build both local images under the tags referenced by the root `.env`.

**Where:** Local terminal in the repository on `d01-local-application-stack`.

- [x] Build the backend: `docker build -t ivops-backend:local ./back`. Check the build log
      and verify Node 22 and `curl` inside the image (for example
      `docker run --rm --entrypoint sh ivops-backend:local -c 'node --version && curl --version'`).
- [x] Build the frontend:
      `docker build --build-arg VITE_BACKEND_URL=http://127.0.0.1:8090/api -t ivops-frontend:local ./front`.
      Verify the image and that the static bundle embeds the loopback API URL rather than a
      Compose service name or `localhost:3001`.
- [x] Confirm `docker image ls` shows both tags, and record image IDs, sizes, and the exact
      build commands in `PROGRESS.md`.
- [x] Do not start the stack yet (D01.4) and do not touch the VPS/NGINX.
- [x] Update this plan, `PROGRESS.md`, show the diff, and commit after approval (suggested
      message: `Build D01 application images locally`).

**Done when:** `ivops-backend:local` and `ivops-frontend:local` exist with the expected
runtime contents, the frontend was built with the local API URL, and the step is committed.

**Recorded checks (D01.3):**

- **Build commands:** `docker build -t ivops-backend:local ./back` and
  `docker build --build-arg VITE_BACKEND_URL=http://127.0.0.1:8090/api -t ivops-frontend:local ./front`
  both completed successfully.
- **Backend image:** `ivops-backend:local`, ID
  `sha256:3b6d5462dd84cb7d2cf85d46e877f64d74bcc071b4929da23051692751684a8c`, size `220MB`.
  Inside the image: Node `v22.24.0`, npm `10.9.9`, curl `8.24.0`, working directory `/app`
  with the application source and `node_modules`; image config has `CMD ["sh","-c","node scripts/setup-database.js && npm start"]`
  and `EXPOSE 3001`.
- **Frontend image:** `ivops-frontend:local`, ID
  `sha256:9e98b037ea100df4fb786d0e9d233cb89526a3e11a38b626abad768d99d939bf`, size `68.7MB`.
  Inside the image: nginx `1.31.11`, `/usr/share/nginx/html` contains `index.html`,
  `assets/`, `50x.html`, and `vite.svg`; the built JS bundle contains
  `http://127.0.0.1:8090/api` and no `localhost:3001` or `http://backend` occurrences. Image
  config has `CMD ["nginx","-g","daemon off;"]` and `EXPOSE 80`.
- **Runtime state:** the full stack was not started; VPS and NGINX were not touched.

## D01.4 — Run full local stack and verify frontend, health, and database-backed API

**Status:** Completed

**Goal:** Start the full stack with the root Compose file and pass the technical D01 exit
check.

**Where:** Local terminal and browser on `d01-local-application-stack`.

- [x] From the repository root run `docker compose up -d`, then check `docker compose ps`
      that `db` and `backend` are healthy and `frontend` is running. Read
      `docker compose logs db backend frontend` for startup order, table creation/seeding
      (12 products), and the backend listening on port `3001`.
- [x] Verify the health check: `curl -sS http://127.0.0.1:8090/api/health` returns
      `{"status":"OK",...}`.
- [x] Verify the database-backed API:
      `curl -sS 'http://127.0.0.1:8090/api/products?page=1&limit=12'` returns the seeded
      products and pagination with `totalCount: 12`; optionally request one product by ID.
- [x] Verify the frontend in a real browser with the chrome-devtools MCP tools at
      `http://127.0.0.1:8080`: the product grid loads data from the API, and there are no
      console errors or failed network requests. Also confirm `curl -sSI http://127.0.0.1:8080`
      returns `200`.
- [x] Record the local stack state left for D01.5 (running or stopped) and do not touch the
      VPS/NGINX. Update this plan, `PROGRESS.md`, show the diff, and commit after approval
      (suggested message: `Verify D01 local application stack`).

**Done when:** the frontend loads locally with database-backed products, `/api/health`
succeeds, `/api/products` returns PostgreSQL rows, evidence is recorded, and the step is
committed.

**Recorded checks (D01.4):**

- **Stack:** From the repository root, `docker compose up -d` pulled `postgres:16`, created
  volume `learn-devops_pgdata` and network `learn-devops_default`, and started `db`,
  `backend`, and `frontend`. `docker compose ps` shows `learn-devops-db-1` (`postgres:16`,
  healthy), `learn-devops-backend-1` (`ivops-backend:local`, healthy,
  `127.0.0.1:8090->3001/tcp`), and `learn-devops-frontend-1` (`ivops-frontend:local`,
  running, `127.0.0.1:8080->80/tcp`).
- **Startup logs:** `docker compose logs db backend frontend` shows PostgreSQL initialized
  and ready, the backend created the `products` table, seeded 12 products, and started
  `node server.js` on port 3001, and the frontend nginx started after the backend became
  healthy. Backend `/api/health` probes from the healthcheck return `200` every 10 seconds.
- **API checks:** `curl -sS http://127.0.0.1:8090/api/health` returned HTTP `200` with
  `{"status":"OK","message":"Сервер работает!"}`.
  `curl -sS 'http://127.0.0.1:8090/api/products?page=1&limit=12'` returned 12 products with
  `pagination: {currentPage: 1, totalPages: 1, totalCount: 12, hasNext: false,
  hasPrev: false}`; `GET /api/products/1` returned `200`; `SELECT count(*) FROM products`
  inside `db` returned `12`.
- **Frontend:** `curl -sSI http://127.0.0.1:8080` returned `200 OK` from `nginx/1.31.11`.
  In the Chrome attached to the chrome-devtools MCP server, `http://127.0.0.1:8080`
  rendered the storefront title `DevOps IT-INCUBATOR v3` and a grid of 12 product cards
  (DJI Mini 3 Pro, Canon EOS R6, Nintendo Switch OLED, and the other seeded products).
  Backend access logs show the browser request
  `GET /api/products?page=1&limit=12&search= HTTP/1.1` returning `200` with
  `Referer: http://127.0.0.1:8080/` and a Chrome user agent, and `304` after a reload.
- **Browser console limitation:** No frontend JavaScript errors or local request failures
  occurred. The attached Chrome could not reach external image hosts
  (`images.unsplash.com`, `via.placeholder.com`) and reported
  `net::ERR_INTERNET_DISCONNECTED` for them, so product images showed empty placeholders.
  Because `front/src/components/ProductCard.jsx` assigns the fallback placeholder inside
  `onError` without clearing the handler, each failed fallback re-triggered `onError` and
  flooded failed placeholder requests while the tab stayed open; closing the tab stopped it.
  The same pattern exists in `front/src/pages/ProductPage.jsx`. The console also reports one
  non-blocking accessibility issue: the search input has no `id` or `name`. These are
  starter-application behaviors under blocked external network, not a local stack or API
  failure; the seed data stores external image URLs.
- **Left for D01.5:** the local stack is left running (`learn-devops-db-1`,
  `learn-devops-backend-1`, `learn-devops-frontend-1`) with volume `learn-devops_pgdata`.
  The VPS and host NGINX were not touched.

## D01.5 — Practice check, close D01, hand off to D02

**Status:** Pending

**Goal:** Practice startup/healthcheck diagnosis, record D01 results, update the roadmap and
checkpoint, and close the stage.

**Where:** Local terminal, browser as needed, and conversation. No VPS changes.

- [ ] Practice — startup inspection: rebuild or start one service (for example
      `docker compose up -d backend`), then use `docker compose logs` and `docker compose ps`
      to confirm process startup and health status. Explain the difference between a running
      container and a healthy one.
- [ ] Practice — broken healthcheck: ask the learner to predict the effect, then introduce a
      deliberately incorrect API healthcheck locally (for example a temporary Compose
      override or a temporary edit of the healthcheck URL in `docker-compose.yml` to a
      wrong path). Recreate the backend and diagnose using `docker compose ps` (`unhealthy`),
      `docker inspect <backend-container> --format '{{json .State.Health}}'` (failing curl
      probe output), `docker compose logs backend` (server itself is fine), and the
      `frontend` dependency on healthy `backend`. Restore the correct healthcheck exactly,
      recreate the backend, and confirm `healthy` plus a successful `/api/health`. Confirm
      `git diff` on `docker-compose.yml` is clean; never commit the broken state.
- [ ] Stop and clean the local stack as agreed with the learner (`docker compose down`;
      decide whether to remove the local `pgdata` volume with `-v` and record the choice).
      Do not touch the VPS or NGINX.
- [ ] Record D01 in `PROGRESS.md` under `### D01 — Local application stack` with `Result`,
      `Evidence` (no secrets), `Learned`, `Practice`, and `Review later`. Tick D01 in
      `ROADMAP.md`, delete this plan file as in S04, and set the checkpoint to D02 with status
      `Pending`, environment for a new session from the latest `main`, and next action to
      start D02 from `ROADMAP.md`.
- [ ] Show the diff, commit after approval (suggested message: `Complete D01 local application
      stack`), and then merge `d01-local-application-stack` into `main` only with separate
      approval.

**Done when:** the learner diagnosed and restored the broken healthcheck, D01 notes are
recorded without secrets, `ROADMAP.md` has D01 checked, the checkpoint points to D02, and
the closure is committed and ready to merge with explicit approval.
