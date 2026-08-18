#!/usr/bin/env bash
# Twenty CRM: workspace creation + API token + initial fields.
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; NC=$'\033[0m'
log()  { echo "${BLUE}[twenty]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }

# Wait for twenty to be ready
log "Waiting for Twenty to become healthy..."
for i in {1..30}; do
  if curl -sSf http://localhost:3000 >/dev/null 2>&1; then
    ok "Twenty is up"
    break
  fi
  sleep 3
done

log "Opening Twenty in your browser..."
open "http://localhost:3000" || true

cat <<EOF

${GREEN}=== Twenty CRM Setup ===${NC}

1. Create your workspace at http://localhost:3000
2. Go to Settings → Developers → API & Webhooks
3. Create a Personal Access Token
4. Paste it into .env:
   TWENTY_API_TOKEN=paste_here

Hermes will use this token to:
  - Read/write Contacts (people)
  - Read/write Companies
  - Read/write Opportunities (deals)
  - Create Activities from social posts, emails, replies

EOF

# Append to .env
if ! grep -q "^TWENTY_API_TOKEN=" .env; then
  echo "TWENTY_API_TOKEN=" >> .env
fi

ok "Twenty ready. After pasting the API token, continue to 60-n8n.sh."
