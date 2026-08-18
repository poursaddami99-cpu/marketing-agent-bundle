#!/usr/bin/env bash
# n8n: setup, credentials, workflow imports
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; NC=$'\033[0m'
log()  { echo "${BLUE}[n8n]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }

log "Waiting for n8n..."
for i in {1..30}; do
  curl -sSf http://localhost:5678/healthz >/dev/null 2>&1 && { ok "n8n is up"; break; }
  sleep 3
done

N8N_API_KEY=$(openssl rand -hex 32)
if ! grep -q "^N8N_API_KEY=" .env; then
  echo "N8N_API_KEY=$N8N_API_KEY" >> .env
fi

log "Opening n8n..."
open "http://localhost:5678" || true

cat <<EOF

${GREEN}=== n8n Setup ===${NC}

1. Create your n8n owner account at http://localhost:5678 (first run)
2. Settings → Personal → API Keys → Create (or paste the auto-generated key from .env)
3. Settings → Credentials → New → add credentials for:
   • Postiz (HTTP Header Auth — Authorization: Bearer \$POSTIZ_API_KEY)
   • Ollama (HTTP, base URL http://ollama:11434) — for content generation
4. Import workflow stubs from: $KIT_ROOT/config/n8n-workflows/

Hermes will use these workflows to schedule content automatically.

EOF

ok "n8n ready."
