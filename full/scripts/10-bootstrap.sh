#!/usr/bin/env bash
# Hermes Marketing Agent — Main Bootstrap
# After preflight, this:
#   1. Generates strong random secrets into .env
#   2. Creates directory structure for data volumes
#   3. Pulls docker images
#   4. Starts core services (Postgres, Redis, Postiz, Listmonk, Twenty, n8n, Caddy, Ollama)
#   5. Waits for health
#   6. Prints next-step instructions
#
# Re-run safe.

set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

RED=$'\033[0;31m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; BLUE=$'\033[0;34m'; NC=$'\033[0m'
log()  { echo "${BLUE}[hermes]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }
warn() { echo "${YELLOW}[!]${NC} $*"; }
fail() { echo "${RED}[✗]${NC} $*"; exit 1; }

# 1. Generate secrets
log "Generating secure secrets..."
gen() {
  openssl rand -base64 48 | tr -d '=+/' | cut -c1-48
}

update_env() {
  local key="$1"
  local value="$2"
  if grep -q "^${key}=" .env; then
    # In-place replace on macOS needs -i ''
    if [[ "$OSTYPE" == "darwin"* ]]; then
      sed -i '' "s|^${key}=.*|${key}=${value}|" .env
    else
      sed -i "s|^${key}=.*|${key}=${value}|" .env
    fi
  else
    echo "${key}=${value}" >> .env
  fi
}

# Fill in __generate__ placeholders
while IFS= read -r line; do
  key="${line%%=*}"
  val="${line#*=}"
  if [[ "$val" == "__generate__" ]]; then
    update_env "$key" "$(gen)"
    ok "Generated $key"
  fi
done < .env

# 2. Directory structure
log "Creating data directories..."
mkdir -p data/{n8n,postiz,listmonk,twenty,mailcow,ollama,caddy} \
         secrets/{certs,api-keys} \
         stealth/{sessions,proxies,logs}

# 2.5. Defensive: verify Docker is ready before trying to pull
if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
  warn "Docker isn't responding. Running install-docker.sh…"
  bash "$KIT_ROOT/scripts/install-docker.sh"
fi

# 3. Pull images
log "Pulling docker images (this can take a few minutes)..."
docker compose pull

# 4. Start services
log "Starting services..."
docker compose up -d

# 5. Wait for health
log "Waiting for services to become healthy..."
declare -A HEALTH_URLS=(
  [postiz]="http://localhost:4200"
  [listmonk]="http://localhost:9000/api/health"
  [twenty]="http://localhost:3000"
  [n8n]="http://localhost:5678/healthz"
  [ollama]="http://localhost:11434"
)
for svc in "${!HEALTH_URLS[@]}"; do
  url="${HEALTH_URLS[$svc]}"
  ok_count=0
  for i in {1..30}; do
    if curl -sSf --max-time 3 "$url" >/dev/null 2>&1; then
      ok "$svc is up ($url)"
      ok_count=$((ok_count+1))
      break
    fi
    sleep 2
  done
  if [[ $ok_count -eq 0 ]]; then
    warn "$svc did not become healthy in 60s — check logs: docker logs marketing-$svc"
  fi
done

# 6. Print summary
cat <<EOF

${GREEN}══════════════════════════════════════════════════════════════════════${NC}
${GREEN}  Hermes Marketing Agent — bootstrap complete${NC}
${GREEN}══════════════════════════════════════════════════════════════════════${NC}

Your services are running. Local URLs:

  • Postiz (social scheduler):  http://localhost:4200
  • Listmonk (newsletters):     http://localhost:9000
  • Twenty (CRM):               http://localhost:3000
  • n8n (workflows):            http://localhost:5678
  • Ollama (AI):                http://localhost:11434
  • Caddy (router):             http://localhost

${YELLOW}Next steps:${NC}
  1. Run scripts/20-postiz.sh     → set up Postiz admin user, plug in social OAuth
  2. Run scripts/30-listmonk.sh   → initialize listmonk DB, create admin
  3. Run scripts/40-mailcow.sh    → deploy mailcow (separate docker-compose)
  4. Run scripts/50-twenty.sh     → initialize Twenty CRM
  5. Run scripts/60-n8n.sh        → import workflows, connect to services
  6. Run scripts/70-stealth.sh    → install browser-use + patchright
  7. Run scripts/80-ollama.sh     → pull embedding model
  8. Run scripts/99-healthcheck.sh → verify everything

EOF
ok "Bootstrap complete. Open http://localhost:4200 in your browser to start."
