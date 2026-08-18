#!/usr/bin/env bash
# Hermes Marketing Agent — Preflight Checks
# Run this first. Idempotent. Safe to re-run.
# AUTO-INSTALLS Docker Desktop if missing.

set -euo pipefail

RED=$'\033[0;31m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; BLUE=$'\033[0;34m'; NC=$'\033[0m'
log()  { echo "${BLUE}[hermes]${NC} $*"; }
ok()   { echo "${GREEN}[✓]${NC} $*"; }
warn() { echo "${YELLOW}[!]${NC} $*"; }
fail() { echo "${RED}[✗]${NC} $*"; exit 1; }

KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$KIT_ROOT"

log "Running preflight checks..."

# OS
OS="$(uname -s)"
ARCH="$(uname -m)"
if [[ "$OS" != "Darwin" ]]; then
  warn "Not macOS (you are on $OS/$ARCH). This kit is tuned for macOS but most steps work on Linux too."
fi
if [[ "$ARCH" != "arm64" && "$ARCH" != "x86_64" ]]; then
  fail "Unsupported architecture: $ARCH"
  exit 1
fi
ok "OS: $OS / $ARCH"

# Hardware (mac only)
if command -v system_profiler >/dev/null 2>&1; then
  RAM_GB=$(system_profiler SPHardwareDataType 2>/dev/null | awk '/Memory:/ {print $2}')
  CHIP=$(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo "unknown")
  ok "Chip: $CHIP"
  ok "RAM: ${RAM_GB}GB"
  if [[ "${RAM_GB:-0}" -lt 8 ]]; then
    fail "Need at least 8GB RAM (16GB+ recommended for full kit). Found ${RAM_GB}GB."
  fi
  if [[ "${RAM_GB:-0}" -lt 16 ]]; then
    warn "RAM is under 16GB. Some services may need to be disabled in full kit."
  fi
fi

# Admin check
if ! sudo -n true 2>/dev/null; then
  warn "Sudo not cached — some installs (Homebrew, Docker Desktop) will prompt for password."
fi

# Required CLI tools
NEEDED=(curl jq git openssl python3 brew)
MISSING=()
for cmd in "${NEEDED[@]}"; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    MISSING+=("$cmd")
  fi
done

if [[ ${#MISSING[@]} -gt 0 ]]; then
  warn "Missing tools: ${MISSING[*]}"
  if command -v brew >/dev/null 2>&1; then
    log "Installing missing tools via Homebrew..."
    brew install "${MISSING[@]}" || true
  else
    log "Installing Homebrew first..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Add brew to PATH (Apple Silicon uses /opt/homebrew, Intel uses /usr/local)
    if [[ "$ARCH" == "arm64" ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
      echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
    else
      eval "$(/usr/local/bin/brew shellenv)"
      echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
    fi
    brew install "${MISSING[@]}"
  fi
fi
ok "All required CLI tools present"

# Docker — auto-install if missing
if ! command -v docker >/dev/null 2>&1; then
  log "Docker not found. Auto-installing Docker Desktop…"
  bash "$KIT_ROOT/scripts/install-docker.sh"
else
  ok "Docker present: $(docker --version)"
fi

# Verify Docker daemon is responsive
if ! docker info >/dev/null 2>&1; then
  warn "Docker daemon not responding. Attempting to start it…"
  if [[ -d "/Applications/Docker.app" ]]; then
    open -a Docker
  else
    bash "$KIT_ROOT/scripts/install-docker.sh"
  fi
  log "Waiting up to 90s for Docker daemon…"
  DOCKER_READY=0
  for i in {1..30}; do
    sleep 3
    if docker info >/dev/null 2>&1; then
      DOCKER_READY=1
      break
    fi
    printf "."
  done
  echo
  if [[ $DOCKER_READY -eq 1 ]]; then
    ok "Docker is up"
  else
    fail "Docker still not responding. Run 'open -a Docker', wait, then re-run preflight."
    exit 1
  fi
else
  ok "Docker daemon: responsive"
fi

# Verify docker compose
if ! docker compose version >/dev/null 2>&1; then
  fail "docker compose not available. Update Docker Desktop to the latest version."
  exit 1
fi
ok "docker compose: $(docker compose version | head -1)"

# Network
log "Checking network reachability..."
for host in github.com registry.hub.docker.com ghcr.io api.github.com; do
  if curl -sSf --max-time 5 "https://$host/" >/dev/null 2>&1 || \
     curl -sSf --max-time 5 "https://$host" >/dev/null 2>&1; then
    ok "Reachable: $host"
  else
    warn "Unreachable: $host (may be captive portal or firewall)"
  fi
done

# Disk space
if command -v df >/dev/null; then
  FREE_GB=$(df -g "$HOME" | awk 'NR==2 {print $4}')
  ok "Free disk: ${FREE_GB}GB"
  if [[ "${FREE_GB:-0}" -lt 25 ]]; then
    warn "Less than 25GB free. Postgres + Mailcow + Ollama will need ~20GB."
  fi
fi

# .env
if [[ ! -f ".env" ]]; then
  if [[ -f ".env.example" ]]; then
    log "Creating .env from .env.example..."
    cp .env.example .env
    chmod 600 .env
    warn "Created .env. You'll fill in secrets in the next step."
  else
    fail "No .env.example found. Kit is corrupt."
    exit 1
  fi
fi
ok ".env present"

# Hermes CLI check
if ! command -v hermes >/dev/null 2>&1; then
  warn "Hermes CLI not found in PATH."
  warn "After preflight passes, run: bash hermes-helpers/install-hermes.sh"
fi

log "Preflight complete. ${GREEN}Ready for bootstrap.${NC}"
echo
echo "Next step: scripts/10-bootstrap.sh"
echo "Or re-test Docker: scripts/install-docker.sh"
