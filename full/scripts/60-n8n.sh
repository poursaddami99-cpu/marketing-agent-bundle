#!/usr/bin/env bash
# n8n: import workflow stubs, configure credentials, link to services.
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; NC=$'\033[0m'
log()  { echo "${BLUE}[n8n]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }

log "Waiting for n8n..."
for i in {1..30}; do
  if curl -sSf http://localhost:5678/healthz >/dev/null 2>&1; then
    ok "n8n is up"
    break
  fi
  sleep 3
done

# Create credentials directory in n8n
mkdir -p data/n8n/.n8n/credentials

# Generate API key for Hermes
N8N_API_KEY=$(openssl rand -hex 32)
if ! grep -q "^N8N_API_KEY=" .env; then
  echo "N8N_API_KEY=$N8N_API_KEY" >> .env
fi

log "Opening n8n in your browser..."
open "http://localhost:5678" || true

cat <<EOF

${GREEN}=== n8n Setup ===${NC}

1. Create your n8n owner account at http://localhost:5678 (first run)
2. Settings → Personal → API Keys → Create (use the key auto-generated into .env)
3. Settings → Credentials → New → add credentials for:
   • Postiz (HTTP Basic auth — user/pass from your Postiz admin)
   • Listmonk (HTTP Header Auth — X-Api-Key from listmonk admin)
   • Twenty (HTTP Header Auth — Authorization: Bearer <your TWENTY_API_TOKEN>)
   • Ollama (HTTP, base URL http://ollama:11434)

4. Import workflow stubs from: $KIT_ROOT/config/n8n-workflows/
   - marketing-content-pipeline.json
   - outreach-sequence.json
   - inbox-triage.json

Hermes will use the n8n-mcp node (or direct API calls) to trigger these workflows.

EOF

ok "n8n ready. Workflow stubs are at config/n8n-workflows/"
