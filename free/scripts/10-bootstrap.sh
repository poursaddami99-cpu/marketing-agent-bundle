#!/usr/bin/env bash
# Hermes Marketing Agent (Free Tier) — Main Bootstrap
# 1. Generates secrets into .env
# 2. Creates data directories
# 3. Pulls docker images
# 4. Starts all services
# 5. Waits for health
# 6. Prints summary

set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

RED=$'\033[0;31m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; BLUE=$'\033[0;34m'; NC=$'\033[0m'
log()  { echo "${BLUE}[hermes]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }
warn() { echo "${YELLOW}[!]${NC} $*"; }

# 1. Generate secrets
log "Generating secure secrets..."
gen() { openssl rand -base64 48 | tr -d '=+/' | cut -c1-48; }

update_env() {
  local key="$1" value="$2"
  if grep -q "^${key}=" .env; then
    if [[ "$OSTYPE" == "darwin"* ]]; then
      sed -i '' "s|^${key}=.*|${key}=${value}|" .env
    else
      sed -i "s|^${key}=.*|${key}=${value}|" .env
    fi
  else
    echo "${key}=${value}" >> .env
  fi
}

while IFS= read -r line; do
  key="${line%%=*}"
  val="${line#*=}"
  if [[ "$val" == "__generate__" ]]; then
    update_env "$key" "$(gen)"
    ok "Generated $key"
  fi
done < .env

# 2. Data dirs
log "Creating data directories..."
mkdir -p data/{n8n,postiz,ollama,caddy} secrets/api-keys

# 2.5. Defensive: verify Docker is ready before trying to pull
if ! command -v docker >/dev/null 2>&1 || ! docker info >/dev/null 2>&1; then
  warn "Docker isn't responding. Running install-docker.sh…"
  bash "$KIT_ROOT/scripts/install-docker.sh"
fi

# 3. Pull images
log "Pulling docker images..."
docker compose pull

# 4. Start services
log "Starting services..."
docker compose up -d

# 5. Wait for health
log "Waiting for services to become healthy..."
declare -A HEALTH_URLS=(
  [postiz]="http://localhost:4200"
  [n8n]="http://localhost:5678/healthz"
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
    warn "$svc did not become healthy in 60s — check logs: docker logs free-$svc"
  fi
done

cat <<EOF

${GREEN}══════════════════════════════════════════════════════════════════════${NC}
${GREEN}  Hermes Marketing Agent (Free Tier) — bootstrap complete${NC}
${GREEN}══════════════════════════════════════════════════════════════════════${NC}

Your services are running. Local URLs:

  • Postiz (social scheduler):  http://localhost:4200
  • n8n (workflows):            http://localhost:5678
  • Ollama (AI):                http://localhost:11434
  • Caddy (router):             http://localhost

${YELLOW}Next steps:${NC}
  1. Run scripts/20-postiz.sh   → set up Postiz admin + connect OAuth channels
  2. Run scripts/60-n8n.sh      → set up n8n workflows
  3. Run scripts/80-ollama.sh    → pull embedding model (optional)
  4. Run scripts/99-healthcheck.sh → verify everything

EOF
ok "Bootstrap complete. Open http://localhost:4200 in your browser to start."
