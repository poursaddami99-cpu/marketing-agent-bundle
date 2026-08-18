#!/usr/bin/env bash
# Final healthcheck — verify all services are up and reachable.
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[0;33m'; RED=$'\033[0;31m'; NC=$'\033[0m'
log()  { echo "${BLUE}[check]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }
warn() { echo "${YELLOW}[!]${NC} $*"; }
fail() { echo "${RED}[✗]${NC} $*"; }

echo
echo "═══════════════════════════════════════════════════════════════════════"
echo "  Hermes Marketing Agent — Health Check"
echo "═══════════════════════════════════════════════════════════════════════"
echo

# Services to check (name, URL)
declare -a SERVICES=(
  "postiz:http://localhost:4200"
  "listmonk:http://localhost:9000/api/health"
  "twenty:http://localhost:3000"
  "n8n:http://localhost:5678/healthz"
  "ollama:http://localhost:11434"
  "caddy:http://localhost"
)

TOTAL=${#SERVICES[@]}
PASS=0
FAIL=0

for entry in "${SERVICES[@]}"; do
  name="${entry%%:*}"
  url="${entry#*:}"
  if curl -sSf --max-time 5 "$url" >/dev/null 2>&1; then
    ok "$name ($url)"
    PASS=$((PASS+1))
  else
    fail "$name ($url)"
    FAIL=$((FAIL+1))
    echo "       Fix: docker logs marketing-$name"
  fi
done

echo
echo "Results: ${PASS}/${TOTAL} healthy"

# Docker resource usage
echo
echo "Docker resource usage:"
docker stats --no-stream --format "  {{.Name}}: CPU={{.CPUPerc}} MEM={{.MemUsage}}" \
  $(docker ps --filter name=marketing- --format "{{.Names}}") 2>/dev/null || true

if [[ $FAIL -eq 0 ]]; then
  echo
  echo "${GREEN}All systems go.${NC}"
  echo
  echo "Open these URLs to finish manual setup:"
  echo "  Postiz:    http://localhost:4200"
  echo "  Listmonk:  http://localhost:9000"
  echo "  Twenty:    http://localhost:3000"
  echo "  n8n:       http://localhost:5678"
else
  echo
  echo "${YELLOW}Some services need attention. Check logs and re-run setup scripts as needed.${NC}"
  exit 1
fi
