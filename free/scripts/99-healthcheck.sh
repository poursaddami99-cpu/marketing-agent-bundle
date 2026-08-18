#!/usr/bin/env bash
# Final healthcheck for the free-tier kit
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; RED=$'\033[0;31m'; NC=$'\033[0m'
log()  { echo "${BLUE}[check]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }
warn() { echo "${YELLOW}[!]${NC} $*"; }
fail() { echo "${RED}[✗]${NC} $*"; }

echo
echo "═══════════════════════════════════════════════════════════════════════"
echo "  Hermes Marketing Agent (Free Tier) — Health Check"
echo "═══════════════════════════════════════════════════════════════════════"
echo

declare -a SERVICES=(
  "postiz:http://localhost:4200"
  "n8n:http://localhost:5678/healthz"
  "ollama:http://localhost:11434"
  "caddy:http://localhost"
)

PASS=0; FAIL=0
for entry in "${SERVICES[@]}"; do
  name="${entry%%:*}"; url="${entry#*:}"
  if curl -sSf --max-time 5 "$url" >/dev/null 2>&1; then
    ok "$name ($url)"
    PASS=$((PASS+1))
  else
    fail "$name ($url)"
    echo "       Fix: docker logs free-$name"
    FAIL=$((FAIL+1))
  fi
done

echo
echo "Results: ${PASS}/${#SERVICES[@]} healthy"
echo
echo "Docker resource usage:"
docker stats --no-stream --format "  {{.Name}}: CPU={{.CPUPerc}} MEM={{.MemUsage}}" \
  $(docker ps --filter name=free- --format "{{.Names}}") 2>/dev/null || true

if [[ $FAIL -eq 0 ]]; then
  echo
  echo "${GREEN}All systems go.${NC}"
  echo
  echo "Next: open http://localhost:4200 (Postiz) to start scheduling posts."
else
  echo
  echo "${YELLOW}Some services need attention. Check logs and re-run setup scripts.${NC}"
  exit 1
fi
