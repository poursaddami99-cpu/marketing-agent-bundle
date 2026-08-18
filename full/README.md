# Hermes Marketing Agent — USB Bootstrap Kit

A self-contained, **open-source, self-hosted** marketing automation stack that bootstraps itself from a single prompt. Drop the kit on a fresh Mac mini M4 (16GB), hand Hermes the bootstrap prompt, and walk away.

---

## 🎯 What This Does

Once running, the agent will:

- **Plan & post** to **every major social channel** (X, LinkedIn, Threads, Bluesky, Mastodon, Discord, Reddit, Pinterest, Slack, Instagram, Facebook, TikTok, YouTube) using a hybrid of official APIs + stealth browser automation where APIs aren't available.
- **Run email newsletters** (via listmonk) with subscriber management, segmentation, and analytics.
- **Run cold email outreach** from a self-hosted mail server (mailcow) with proper SPF/DKIM/DMARC.
- **Track contacts & deals** in a self-hosted CRM (Twenty).
- **Orchestrate everything** through n8n workflows triggered by the agent.
- **Approve before posting** — human-in-the-loop by default.

---

## 🧰 Stack (all OSS, all self-hosted, all on the M4)

| Layer | Service | Stars | License |
|---|---|---|---|
| Brain | Hermes Agent (MiniMax M3) | — | — |
| Orchestration | [n8n-io/n8n](https://github.com/n8n-io/n8n) | 200k | Sustainable Use |
| Social scheduler | [gitroomhq/postiz-app](https://github.com/gitroomhq/postiz-app) | 34.5k | AGPL-3.0 |
| Postiz agent bridge | [gitroomhq/postiz-agent](https://github.com/gitroomhq/postiz-agent) | 404 | fair-code |
| Newsletter/email | [knadh/listmonk](https://github.com/knadh/listmonk) | 22.7k | AGPL-3.0 |
| Mail server | [mailcow/mailcow-dockerized](https://github.com/mailcow/mailcow-dockerized) | 13.3k | GPL-3.0 |
| CRM | [twentyhq/twenty](https://github.com/twentyhq/twenty) | 30k+ | AGPL-3.0 |
| Browser stealth | [browser-use/browser-use](https://github.com/browser-use/browser-use) + [microsoft/playwright](https://github.com/microsoft/playwright) + [Kaliiiiiiiiii-Vinyzu/patchright](https://github.com/Kaliiiiiiiiii-Vinyzu/patchright) | 108k + 75k + 4k | MIT |

---

## 📦 What's In This Kit

```
marketing-agent-kit/
├── README.md                  ← you are here
├── BOOTSTRAP_PROMPT.md        ← the one prompt you hand to Hermes
├── docker-compose.yml         ← all services
├── .env.example               ← config template
├── scripts/
│   ├── install-docker.sh      ← ⭐ auto-installs Docker Desktop on fresh Mac
│   ├── 00-preflight.sh        ← macOS sanity checks (calls install-docker.sh)
│   ├── 10-bootstrap.sh        ← main entry: docker, dirs, env
│   ├── 20-postiz.sh           ← postiz + oauth setup
│   ├── 30-listmonk.sh         ← listmonk init + admin
│   ├── 40-mailcow.sh          ← mailcow + DNS records
│   ├── 50-twenty.sh           ← twenty CRM init
│   ├── 60-n8n.sh              ← n8n + workflows import
│   ├── 70-stealth.sh          ← browser-use + patchright + fingerprint DB
│   ├── 80-ollama.sh           ← local embeddings
│   └── 99-healthcheck.sh      ← verify all services up
├── stealth/
│   ├── fingerprint_profiles/  ← realistic browser fingerprints per platform
│   ├── antiban_engine.py      ← human-like timing, mouse, scroll, jitter
│   ├── session_manager.py     ← cookie jar + proxy rotation
│   └── platform_warmup.py     ← gradual account warmup protocol
├── skills/
│   ├── postiz.md
│   ├── listmonk.md
│   ├── mailcow.md
│   ├── twenty-crm.md
│   ├── browser-stealth.md
│   ├── antiban-protocol.md
│   └── content-engine.md
├── config/
│   ├── postiz.json
│   ├── listmonk.toml
│   ├── mailcow.conf
│   ├── n8n-workflows/         ← exported workflows to import
│   └── caddy/Caddyfile        ← local reverse proxy
├── data/                      ← mounted volumes (created at runtime)
├── secrets/                   ← generated certs, API keys (gitignored)
└── docs/
    ├── ARCHITECTURE.md        ← system diagram
    ├── ANTIBAN.md             ← the full stealth runbook
    ├── CHANNELS.md            ← per-platform strategy
    └── RUNBOOK.md             ← day-2 operations
```

---

## 🚀 How To Use (the short version)

1. **Copy this whole folder to a USB stick.**
2. **Plug it into the fresh Mac mini M4.**
3. **Copy the folder to `~/marketing-agent-kit`** (or anywhere you want).
4. **Install Hermes Agent** on the Mac mini (one command, see `BOOTSTRAP_PROMPT.md`).
5. **Start a new Hermes session and paste the contents of `BOOTSTRAP_PROMPT.md`** as your first message.
6. Hermes will:
   - Run preflight checks
   - Install Docker Desktop if missing
   - Generate secure secrets
   - Bring up all services
   - Open the right ports via Cloudflare Tunnel (or local)
   - Hand you a checklist of next steps (which OAuth apps to register, which DNS records to add, etc.)
7. You answer the prompts one by one — Hermes drives.

**Estimated time from "cold machine" to "all services running":** 30–60 minutes.

---

## 💸 Cost

| Item | Cost |
|---|---|
| Mac mini M4 (you have) | $0 |
| Sending domain (e.g., Namecheap) | ~$12/yr |
| Cloudflare Tunnel | $0 |
| MiniMax M3 Plus subscription | (you have) |
| Optional residential proxies (for browser stealth) | $0–$30/mo |
| **Total ongoing** | **~$12–$372/yr** |

No SaaS fees. No per-seat pricing. No token-gated features.

---

## ⚖️ License & Compliance Notes

- This stack is for **legitimate marketing on accounts you own**. Spam and unauthorized scraping are not condoned.
- Browser-automation channels (Instagram, TikTok, Facebook personal profiles) violate platform ToS and carry ban risk. See `docs/ANTIBAN.md` for the mitigation protocol — and accept the risk before enabling.
- The included browser-stealth module uses techniques (Patchright fingerprint masking, human-like timing, residential proxies, cookie persistence) to reduce detection. It does not eliminate it.
- For outreach, always include an unsubscribe link and comply with CAN-SPAM / GDPR / CASL.

---

## 🛟 Support

If something breaks, every script in `scripts/` is idempotent and safe to re-run. Logs are in `data/<service>/logs/`.

Hermes reads `BOOTSTRAP_PROMPT.md` and walks itself through the setup. If you want to start fresh, delete `data/` and re-run.

---

**Ready? See `BOOTSTRAP_PROMPT.md`.**
