#!/usr/bin/env bash
# Pull the embedding model used by content engine for brand-voice RAG.
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; NC=$'\033[0m'
log()  { echo "${BLUE}[ollama]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }

log "Pulling nomic-embed-text (small, fast embedding model)..."
docker exec -i free-ollama ollama pull nomic-embed-text

ok "Embeddings ready. Hermes will use this for brand-voice RAG and content deduplication."
