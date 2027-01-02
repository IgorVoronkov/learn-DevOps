#!/usr/bin/env bash
# Run beside docker-compose.yml and .env. Pass one or both published commit SHAs.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
unset FRONTEND_IMAGE BACKEND_IMAGE DB_USER DB_NAME DB_PASSWORD

front=
back=
services=()
candidate=
history=
rollout_started=false

log() { printf '[INFO] %s\n' "$*"; }
fail() { printf 'Deployment failed: %s\n' "$*" >&2; exit 1; }

compose() {
  docker compose -f docker-compose.yml --env-file "$candidate" "$@"
}

cleanup() {
  local status=$?
  if (( status != 0 )) && [[ $rollout_started == true ]]; then
    echo "Containers may differ from .env. Check service state before manual recovery." >&2
    compose ps >&2 || true
  fi
  if [[ -n $candidate ]]; then rm -f "$candidate"; fi
  if [[ -n $history ]]; then rm -f "$history"; fi
}

parse_arguments() {
  while (( $# )); do
    [[ ${2:-} =~ ^[0-9a-f]{40}$ ]] || fail "Expected a full commit SHA after $1"
    case "$1" in
      --frontend)
        [[ -z $front ]] || fail "Duplicate --frontend"
        front="ivoronko/ivops-frontend:$2"
        services+=(frontend) ;;
      --backend)
        [[ -z $back ]] || fail "Duplicate --backend"
        back="ivoronko/ivops-backend:$2"
        services+=(backend) ;;
      *) fail "Usage: $0 [--frontend SHA] [--backend SHA]" ;;
    esac
    shift 2
  done
  (( ${#services[@]} )) || fail "Specify --frontend SHA or --backend SHA"
}

check_requirements() {
  local cmd
  for cmd in docker curl python3 awk sed grep cmp mktemp mv rm; do
    command -v "$cmd" >/dev/null || fail "Required command not found: $cmd"
  done
  docker compose version >/dev/null || fail "Docker Compose is unavailable"
}

acquire_lock() {
  # Bash keeps descriptor 9 open until exit. Never unlink the shared lock file.
  log "Waiting for the deployment lock"
  exec 9>>.deploy.lock
  python3 -c '
import fcntl, signal, sys
signal.signal(signal.SIGALRM, lambda *_: sys.exit("Deployment lock timed out after 300s"))
signal.alarm(300)
fcntl.flock(9, fcntl.LOCK_EX)
'
}

prepare_environment() {
  # Only replace simple image assignments from .env.example. Never source .env.
  candidate=$(mktemp .deploy.XXXXXX)
  awk -v front="$front" -v back="$back" '
    /^FRONTEND_IMAGE=/{ f++; if (front) $0="FRONTEND_IMAGE=" front }
    /^BACKEND_IMAGE=/{ b++; if (back) $0="BACKEND_IMAGE=" back }
    { print }
    END { if (f != 1 || b != 1) exit 1 }
  ' .env > "$candidate" || fail "Expected one assignment per image in .env"

  front=$(sed -n 's/^FRONTEND_IMAGE=//p' "$candidate")
  back=$(sed -n 's/^BACKEND_IMAGE=//p' "$candidate")
}

validate_configuration() {
  log "Validating deployment configuration"
  # Check resolved values without printing the configuration or its secrets.
  compose config --format json | python3 -c '
import json, sys
services = json.load(sys.stdin)["services"]
for key in ("DB_USER", "DB_NAME", "DB_PASSWORD"):
    if not services["backend"]["environment"].get(key):
        sys.exit(f"Missing or empty {key}")
for service, expected in zip(("frontend", "backend"), sys.argv[1:]):
    if not expected or expected.endswith(":placeholder"):
        sys.exit(f"Specify a published image for {service}")
    if services[service].get("image") != expected:
        sys.exit(f"Unexpected image assignment for {service} in .env")
' "$front" "$back" || fail "Invalid deployment configuration"
}

check_image() {
  local id
  id=$(compose ps -q "$1")
  [[ -n $id && $(docker inspect -f '{{.Config.Image}}' "$id") == "$2" ]] ||
    fail "Unexpected running image for $1"
  log "$1 running $2"
}

fetch() {
  curl -fsS --max-time 5 "http://127.0.0.1:$1"
}

verify_deployment() {
  check_image frontend "$front"
  check_image backend "$back"

  log "Checking frontend HTML"
  fetch 8080/ | grep -F 'id="root"' >/dev/null || fail "Missing frontend root"
  log "Checking API health"
  fetch 8090/api/health | python3 -c '
import json, sys
sys.exit(json.load(sys.stdin).get("status") != "OK")
' || fail "Unexpected API health response"
  log "Checking database-backed products"
  fetch '8090/api/products?limit=1' | python3 -c '
import json, sys
items = json.load(sys.stdin).get("products")
sys.exit(not (isinstance(items, list) and items and items[0].get("name")))
' || fail "Expected a product from the database"
}

save_release() {
  if cmp -s .env "$candidate"; then return; fi
  log "Saving verified release"
  if ! grep -Eq '^(FRONTEND|BACKEND)_IMAGE=.*:placeholder$' .env; then
    history=$(mktemp .deploy.XXXXXX)
    grep -E '^(FRONTEND|BACKEND)_IMAGE=' .env > "$history"
    mv "$history" .previous-images
  fi
  mv "$candidate" .env
}

main() {
  parse_arguments "$@"
  check_requirements
  acquire_lock
  trap cleanup EXIT
  prepare_environment
  validate_configuration

  log "Pulling images for ${services[*]}"
  # D03 publishes amd64 images only. Scope the platform to application pulls.
  DOCKER_DEFAULT_PLATFORM=linux/amd64 compose pull "${services[@]}"
  log "Starting services and waiting for readiness"
  rollout_started=true
  compose up -d --wait --wait-timeout 90
  verify_deployment
  save_release
  log "Deployment verified"
}

main "$@"
