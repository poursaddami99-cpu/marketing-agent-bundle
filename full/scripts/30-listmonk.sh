#!/usr/bin/env bash
# listmonk: install DB schema, create admin user, configure SMTP relay.
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; NC=$'\033[0m'
log()  { echo "${BLUE}[listmonk]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }
warn() { echo "${YELLOW}[!]${NC} $*"; }

log "Installing listmonk schema..."
docker exec -i marketing-listmonk-pg psql -U listmonk -d listmonk < <(docker exec -i marketing-listmonk /bin/listmonk --install --config /etc/listmonk/config.toml 2>&1 | grep -v "^\[" | grep -v "^$" | tail -n +2) || true

# Alternative: use the official install command
docker exec -i marketing-listmonk /bin/listmonk --install --config /etc/listmonk/config.toml

ok "listmonk DB ready"
log "Opening admin UI..."
open "http://localhost:9000" || true

cat <<EOF

${GREEN}=== listmonk Setup ===${NC}

1. Login at http://localhost:9000 with user 'marketing' / password from .env LISTMONK_DB_PASSWORD (or the admin_password in config/listmonk.toml).
2. Go to Settings → SMTP and configure:
   - Host:     mailcow-mailcow-1
   - Port:     25
   - Auth:     none (mailcow relay handles auth)
   - TLS:      off (we're on the same docker network)
3. Settings → Bounces → enable webhook
4. Create your first list: Lists → New List
5. Create a subscriber: Subscribers → New (or import a CSV)

After setup, Hermes can create campaigns, segments, and templates via the listmonk API.

EOF

ok "listmonk ready. Continue to 40-mailcow.sh once your sending domain is configured."
