# Hermes Marketing Agent — FREE TIER Kit

A **$0-cost**, **no-domain**, **no-proxy** version of the marketing agent stack.
Drop it on a fresh Mac mini M4 (16GB) and start posting to ~10 social platforms within an hour.

---

## 🎯 What This Kit Includes

| Service | Purpose | RAM | Disk |
|---|---|---|---|
| **Postiz** | Social media scheduling (the workhorse) | 1.2GB | 3GB |
| **Postgres** | Database for Postiz + n8n | 300MB | 1GB |
| **Redis** | Queue for Postiz | 100MB | 100MB |
| **n8n** | Workflow automation | 300MB | 1GB |
| **Caddy** | Reverse proxy (localhost routing) | 50MB | 50MB |
| **Ollama** | Local embeddings (optional) | 300MB idle / 4GB loaded | 2GB |
| **Total** | | **~2.3GB idle** | **~7GB** |

**Fits comfortably in 16GB Mac mini with room to spare.**

## 💸 What's $0

- ✅ All software: free, open source, MIT/AGPL
- ✅ All API access: free tiers only
- ✅ Domain: none needed (all services run on localhost)
- ✅ Proxies: none needed (we only use official APIs)
- ✅ Mail server: not included (skip cold email)
- ✅ CRM: not included (skip outreach)
- ✅ Browser stealth: not included (skip IG/TikTok/FB personal)

---

## 📱 Supported Platforms (all free)

| Platform | API | Approval time | Setup |
|---|---|---|---|
| **Bluesky** | App password | None | 5 min ⭐ |
| **Discord** | Bot token | None | 10 min ⭐ |
| **Reddit** | OAuth | None | 15 min ⭐ |
| **Slack** | Bot token | None | 15 min ⭐ |
| **Mastodon** | OAuth | Auto | 15 min ⭐ |
| **YouTube** | Google OAuth | 1-2 days | 30 min |
| **Threads** | Meta Graph | 1-3 days | 30 min |
| **Facebook Pages** | Meta Graph | 1-3 days | 30 min |
| **Instagram Business** | Meta Graph | 1-3 days | 30 min |
| **Pinterest** | Pinterest API | 1-7 days | 30 min |
| **Tumblr** | OAuth | None | 15 min |

**Not supported in this kit (need $$$):**
- ❌ X (Twitter) — $100/mo Basic tier required for write API
- ❌ TikTok personal — needs browser automation + proxies
- ❌ IG personal profile — needs browser automation + proxies
- ❌ FB personal profile — needs browser automation + proxies
- ❌ Cold email — needs domain

---

## 📦 Kit Structure

```
marketing-agent-kit-free/
├── README.md                       ← you are here
├── FREE_BOOTSTRAP_PROMPT.md        ← the one prompt to hand Hermes
├── docker-compose.yml              ← 6 services (lean)
├── .env.example
├── scripts/
│   ├── install-docker.sh           ← ⭐ auto-installs Docker Desktop on fresh Mac
│   ├── 00-preflight.sh             ← macOS sanity checks (calls install-docker.sh)
│   ├── 10-bootstrap.sh             ← generate secrets, pull images, start
│   ├── 20-postiz.sh                ← Postiz setup + OAuth walkthrough
│   ├── 60-n8n.sh                   ← n8n setup
│   ├── 80-ollama.sh                ← pull embeddings model
│   └── 99-healthcheck.sh           ← verify all services up
├── config/
│   ├── caddy/Caddyfile             ← reverse proxy
│   ├── brand_voice.md              ← fill this in for content generation
│   └── n8n-workflows/              ← exported workflow stubs
├── skills/
│   ├── postiz.md
│   ├── content-engine.md
│   └── free-tier-guide.md
├── docs/
│   ├── ARCHITECTURE.md
│   ├── CHANNELS.md                 ← per-platform strategy
│   └── RUNBOOK.md                  ← day-2 ops
├── data/                           ← volumes (created at runtime)
├── secrets/                        ← API keys (gitignored)
└── hermes-helpers/                 ← install-hermes.sh + MCP config
```

---

## 🚀 How To Use

1. **Copy** this folder to a USB stick.
2. **Plug into** the Mac mini M4.
3. **Copy** to `~/marketing-agent-kit-free/`.
4. **Run preflight**: `bash scripts/00-preflight.sh`
   - This **auto-installs Docker Desktop** if missing (handles Homebrew, Xcode CLT, Gatekeeper, daemon startup).
   - Will take 5-15 minutes the first time while Docker downloads.
5. **Run bootstrap**: `bash scripts/10-bootstrap.sh`
6. **Install Hermes CLI**: `bash hermes-helpers/install-hermes.sh`
7. **Start Hermes**, paste the contents of `FREE_BOOTSTRAP_PROMPT.md` as your first message.
8. **Walk through the prompts** — Hermes drives the whole setup.

**Estimated time from "cold machine" to "all services running":** 30-45 minutes (including Docker install).

### What `00-preflight.sh` does for you

The first time on a fresh Mac, this script:
- ✅ Installs Homebrew (if missing) — prompts for password
- ✅ Installs Xcode Command Line Tools (if missing) — shows system dialog
- ✅ Installs Docker Desktop (~1GB download) via Homebrew Cask
- ✅ Handles Gatekeeper "unidentified developer" warning
- ✅ Starts Docker Desktop and waits for the daemon to respond
- ✅ Verifies `docker compose` works
- ✅ Verifies network reachability to GitHub, Docker Hub, ghcr.io
- ✅ Creates `.env` from `.env.example` if missing

If anything fails, you get a clear error message and the next step to take.

---

## 🆚 Full Kit vs Free Kit

| Feature | Full Kit | Free Kit (this one) |
|---|---|---|
| Social scheduling (Postiz) | ✅ | ✅ |
| Official API platforms (10+) | ✅ | ✅ |
| Browser-stealth (IG/TikTok/FB) | ✅ | ❌ |
| Cold email outreach (mailcow) | ✅ | ❌ |
| CRM (Twenty) | ✅ | ❌ |
| Newsletter (listmonk) | ✅ | ❌ (use gmail SMTP if you really need one) |
| Domain needed | Yes | No |
| Proxies needed | Maybe | No |
| RAM usage | ~4GB | ~2.3GB |
| Disk usage | ~12GB | ~7GB |
| Setup time | 30-60 min | 20-30 min |
| Files in kit | 48 | ~25 |

---

## 💡 When To Upgrade To The Full Kit

You'll know you need the full version when:
- ✅ You want to automate **Instagram personal profiles** (need browser + proxies)
- ✅ You want to do **cold email outreach** (need domain)
- ✅ You want **inbound newsletters** on your own domain
- ✅ You want **contact/deal tracking** beyond what Postiz's built-in lists offer
- ✅ You're hitting the 50/day limit on free Meta API quota

To upgrade: copy the full kit (`marketing-agent-kit/`) over this one and re-run the full bootstrap.

---

## ⚖️ License & Compliance

- All software in this kit is open source (MIT, AGPL-3.0, or GPL-3.0).
- All API access is via official free tiers.
- We do not scrape, automate via browser, or violate any platform's terms of service in this kit.
- For cold email or browser automation later, see `marketing-agent-kit/` and its `docs/ANTIBAN.md`.

---

**Ready? See `FREE_BOOTSTRAP_PROMPT.md`.**
