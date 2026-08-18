#!/usr/bin/env bash
# Ollama: pull the embedding model we use for brand-voice RAG and content similarity.
set -euo pipefail
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

BLUE=$'\033[0;34m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; NC=$'\033[0m'
log()  { echo "${BLUE}[ollama]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }

log "Pulling nomic-embed-text (best small embedding model)..."
docker exec -i marketing-ollama ollama pull nomic-embed-text

ok "Embeddings ready. Hermes will use this for brand-voice RAG and content deduplication."
