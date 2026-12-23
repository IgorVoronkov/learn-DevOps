# S04 — Server Compose configuration plan

Parent stage: [ROADMAP.md](../ROADMAP.md#s04-server-compose-configuration)

This plan splits S04 into sessions. Start each step in a new session on the
`s04-server-compose-configuration` branch, read [ROADMAP.md](../ROADMAP.md) and
[PROGRESS.md](../PROGRESS.md), then follow the first step whose status is not `Completed`.

## Goal and boundaries

S04 prepares the server-side Compose definition and the private runtime environment for the
project. The result is a versioned root `docker-compose.yml` and a validated copy on the
VPS with a private `.env`.

Out of scope for S04:

- Bringing the starter applications into the repository and building images — D01.
- Pulling images or publishing tags — D03.
- Starting the stack, changing the host NGINX site, and verifying HTTP or database access —
  D04.

The current NGINX site in `nginx/sites-available/ivops.ru.conf` still serves the S03 static
response from `/var/www/ivops.ru`. Do not place application files or `.env` in that webroot.

## Agreed contract

- **Application directory on the VPS:** `/opt/ivops`, owned by `devops:devops`, mode `750`.
- **Versioned Compose file:** root `docker-compose.yml` in the repository. The server copy is
  `/opt/ivops/docker-compose.yml`, copied from the repository.
- **Services:**
  - `db` — `postgres:16`, named volume `pgdata:/var/lib/postgresql/data`, healthcheck using
    `pg_isready`; no host port published.
  - `backend` — `image: ${BACKEND_IMAGE}`, environment `DB_HOST=db`, `DB_PORT=5432`,
    `DB_NAME=${DB_NAME}`, `DB_USER=${DB_USER}`, `DB_PASSWORD=${DB_PASSWORD}`;
    depends on healthy `db`; healthcheck against `http://localhost:3001/api/health`; host
    port bound to loopback: `127.0.0.1:8090:3001`.
  - `frontend` — `image: ${FRONTEND_IMAGE}`; depends on healthy `backend`; host port bound to
    loopback: `127.0.0.1:8080:80`.
- **Reserved NGINX upstreams for D04:** frontend `127.0.0.1:8080` and backend
  `127.0.0.1:8090`. Host NGINX is not changed in S04.
- **Private server `.env`** at `/opt/ivops/.env`, mode `600`:
  - `DB_USER=ivops_app`
  - `DB_NAME=ivops`
  - `DB_PASSWORD` — generated randomly with `openssl rand -hex 24`; never committed, printed,
    or recorded in `PROGRESS.md`.
  - `BACKEND_IMAGE=example/ivops-backend:placeholder`
  - `FRONTEND_IMAGE=example/ivops-frontend:placeholder`
- **Starter runtime contract:** backend listens on port `3001`, exposes `/api/health`, and its
  Dockerfile installs `curl` and runs `node scripts/setup-database.js` before `npm start`.
  Frontend is a static NGINX image listening on port `80`. Application image tags are
  replaced with real published tags in D03. Use no top-level `version` key.
- **Secrets safety:** `/opt/ivops/.env` must never be in Git. Do not run bare
  `docker compose config` in shared output because it expands and prints secrets; use
  `docker compose config --quiet`, `--services`, and `--images`, or filter JSON output.

## Step tracker

| Step | Title | Status | Main outcome |
| --- | --- | --- | --- |
| S04.1 | Define topology and create root `docker-compose.yml` | Completed | Versioned local Compose file |
| S04.2 | Prepare private VPS directory and `.env` | Completed | `/opt/ivops` and protected `.env` |
| S04.3 | Install Compose file on VPS and validate | Completed | `docker compose config --quiet` passes on VPS |
| S04.4 | Practice check, close S04, hand off to D01 | Pending | Learning notes and updated roadmap/checkpoint |

Update this table and `PROGRESS.md` at the end of every session. While unfinished steps
remain, keep the checkpoint on S04 with status `In progress` and set the next action to the
next step ID and title.

## S04.1 — Define topology and create root `docker-compose.yml`

**Status:** Completed

**Goal:** Create the versioned Compose definition in the repository without changing the VPS.

**Where:** Local terminal in the repository.

**Actions:**

1. Confirm the working tree state and that no root `docker-compose.yml` exists yet.
2. Review the starter runtime contract listed above against
   `it-incubator/final-project` (`backend/Dockerfile`, `backend/server.js`,
   `frontend/Dockerfile`, `docker-compose.yaml`).
3. Create root `docker-compose.yml` with `db`, `backend`, `frontend`, and the `pgdata` volume,
   following the agreed contract. Keep `image: ${BACKEND_IMAGE}` and
   `image: ${FRONTEND_IMAGE}` instead of build contexts. Use `127.0.0.1` host bindings.
4. Ensure root `.env` is ignored by Git (add `.env` to the root `.gitignore` if needed). Do
   not create a real `.env` in the repository.
5. Validate the YAML with Compose if it is available locally. Pass dummy values via the shell
   environment or a temporary file outside the repository, for example:
   `DB_USER=test DB_PASSWORD=test DB_NAME=test BACKEND_IMAGE=example/backend:test FRONTEND_IMAGE=example/frontend:test docker compose config --quiet`.
   Do not use real credentials.
6. Show the diff. Commit, push, or open a pull request only after explicit approval for each
   git action.

**Done when:** Root `docker-compose.yml` matches the contract, contains no real credentials,
local Compose validation succeeds when Compose is available, and the diff has been reviewed.

## S04.2 — Prepare private VPS directory and `.env`

**Status:** Completed

**Goal:** Create the application directory on the server and store the private environment
values there.

**Where:** VPS over SSH (`devops@84.201.145.46`), orchestrated from the local terminal.
Request approval before server changes.

**Actions:**

1. Verify `/opt/ivops` does not already contain conflicting files, `/var/www/ivops.ru` remains
   the NGINX webroot, and ports `8080` and `8090` are not in use:
   `sudo ss -lntp` (or `sudo ss -lnt '( sport = :8080 or sport = :8090 )'`).
2. Create the directory with the deployment user as owner:
   `sudo install -d -o devops -g devops -m 750 /opt/ivops`.
3. Generate the database password on the server without printing it, write `.env` with mode
   `600` and the five agreed keys, and substitute the generated password only inside that
   file. A safe pattern is `umask 077` followed by a heredoc that expands a shell variable
   holding `$(openssl rand -hex 24)`.
4. Verify metadata and keys without revealing the password:
   - `stat -c '%a %U:%G %n' /opt/ivops /opt/ivops/.env` — directory `750`, file `600`.
   - List only key names, for example `cut -d= -f1 /opt/ivops/.env`.
   - Confirm the placeholder image references are present and the file is outside
     `/var/www/ivops.ru`.
5. Do not change NGINX and do not copy `docker-compose.yml` yet.

**Done when:** `/opt/ivops` is owned by `devops`, `/opt/ivops/.env` is private (`600`), contains
the agreed keys and placeholder image references, and the password has not appeared in chat,
logs, or repository files.

## S04.3 — Install Compose file on VPS and validate

**Status:** Completed

**Goal:** Copy the versioned Compose file to the VPS and pass the S04 exit check.

**Where:** Local terminal plus VPS over SSH. Request approval before changing the server.

**Actions:**

1. Copy the repository's `docker-compose.yml` to `/opt/ivops/docker-compose.yml` using `scp`
   with the existing key. Keep file mode `644`.
2. Verify the local and server copies match by checksum (`shasum -a 256` locally,
   `sha256sum` on the VPS).
3. From `/opt/ivops` on the VPS, run `docker compose config --quiet` and confirm exit code
   `0` with no output. Compose reads `/opt/ivops/.env` because it is in the project directory.
4. Run only safe inspection commands:
   - `docker compose config --services` — exactly `db`, `backend`, and `frontend`.
   - `docker compose config --images` — placeholder backend and frontend images plus
     `postgres:16`.
   - Filtered/JSON inspection to confirm `127.0.0.1` host bindings for `8080` and `8090`, the
     `db` hostname in backend environment, and the named `pgdata` volume, without printing
     `DB_PASSWORD`.
   - Confirm `/opt/ivops/.env` is still mode `600`.
5. Do not run `docker compose up`, `docker compose pull`, or `docker compose build`. No
   containers or volumes should be created in S04.

**Done when:** `docker compose config --quiet` exits `0` on the VPS with the private
`/opt/ivops/.env`, the safe checks show the expected services, images, bindings, and volume,
and the server Compose file matches the repository version.

## S04.4 — Practice check, close S04, hand off to D01

**Status:** Pending

**Goal:** Verify understanding of Compose variable substitution and service-name networking,
record the stage result, and prepare the next checkpoint.

**Where:** Conversation, local repository, and read-only VPS checks as needed.

**Actions:**

1. Practice with the learner:
   - Trace how `${BACKEND_IMAGE}` and `${FRONTEND_IMAGE}` are read from
     `/opt/ivops/.env` into the resolved `image` fields. Demonstrate Compose's precedence by
     overriding `BACKEND_IMAGE` in the shell environment for a safe `config --images` command.
   - Explain how `DB_HOST=db` reaches PostgreSQL: Compose creates a project network, attaches
     all three services to it, and Docker's embedded DNS resolves the service name `db` from
     the backend container. Explain why `localhost` inside the backend container would not
     reach PostgreSQL.
   - Explain that `depends_on` with `condition: service_healthy` controls startup order, not
     ongoing runtime availability.
2. Ensure all S04 changes, including root `docker-compose.yml`, `.env.example`, and
   `.gitignore`, are committed in the S04 branch and merged or otherwise available on `main`
   through the normal approval flow. Confirm `.env` is not tracked or present in the
   repository.
3. Record S04 in `PROGRESS.md` under a new `### S04 — Server Compose configuration` heading
   with `Result`, `Evidence` (no secrets), `Learned`, `Practice`, and `Review later`. Tick S04
   in `ROADMAP.md`.
4. Set the checkpoint to D01 with status `Pending`, environment from the latest `main` after
   S04 is merged, and next action to start D01 in a new session.
5. Mark S04.4 and S04 as complete in the tracker.

**Done when:** The learner has explained both mechanisms, S04 notes are recorded without
secrets, `ROADMAP.md` has S04 checked, the checkpoint points to D01, and the Compose file is
available on `main`.
