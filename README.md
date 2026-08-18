# Hermes Marketing Agent — Bundle

Everything you need to deploy a self-hosted marketing automation agent on a Mac mini M4 (16GB) — in **one folder**.

```
marketing-agent-bundle/
├── README.md                  ← you are here (start)
├── SETUP_PROMPT.md            ← paste this into Hermes as your first message
├── INDEX.md                   ← detailed comparison + decision tree
├── free/                      ← Free Tier Kit (no domain, no proxies, $0)
│   ├── README.md
│   ├── FREE_BOOTSTRAP_PROMPT.md
│   ├── docker-compose.yml
│   ├── scripts/
│   ├── config/
│   ├── skills/
│   ├── docs/
│   └── hermes-helpers/
└── full/                      ← Full Kit (needs domain + proxies, ~$15-30/mo)
    ├── README.md
    ├── BOOTSTRAP_PROMPT.md
    ├── docker-compose.yml
    ├── scripts/
    ├── stealth/                ← browser automation module
    ├── config/
    ├── skills/
    ├── docs/
    └── hermes-helpers/
```

---

## 🚀 Quick Start (60 seconds)

1. **Copy this whole folder** to your Mac mini M4 (USB, AirDrop, scp — whatever).
2. **Install Hermes** (if not already):

   ```bash
   # macOS / Linux:
   curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash
   ```

3. **Start Hermes** and paste the contents of `SETUP_PROMPT.md` as your first message.

   ```bash
   hermes --profile marketing
   # (then paste SETUP_PROMPT.md)
   ```

4. **Hermes will**:
   - Ask you 4 onboarding questions (business basics, platforms, tier, approval mode)
   - Run preflight (auto-installs Docker Desktop if missing)
   - Bring up the stack
   - Walk you through every OAuth registration
   - Draft your first posts

---

## 🤔 Which Kit Should I Use?

Most people start with **`free/`**. Upgrade later if needed.

| If you answer... | Use |
|---|---|
| "I just want to try it out" | `free/` |
| "I have 3-5 social channels I want to post to" | `free/` |
| "I'm okay using Bluesky, Discord, Mastodon, Reddit, Slack, Tumblr, YouTube, Threads, FB Pages, IG Business" | `free/` |
| "I want to automate my Instagram personal profile" | `full/` + proxies |
| "I want to do cold email outreach" | `full/` + domain |
| "I want a CRM to track contacts and deals" | `full/` |
| "I want a newsletter from my own domain" | `full/` + domain |

**Default for 80% of users:** start with `free/`. You can always migrate later.

### The 4 questions

1. **Do I have or want a domain?** No → free
2. **Do I want cold email?** Yes → full
3. **Do I want to automate IG personal?** Yes → full + proxies ($15-30/mo)
4. **Am I okay with 10 platforms instead of 14?** Yes → free

If 0-1 yes → **free**.
If 2+ yes → **full**.

---

## 📊 What Each Kit Includes

### Free Kit (`free/`)
- 6 services (Postiz, Postgres, Redis, n8n, Caddy, Ollama)
- ~2.3 GB RAM, ~7 GB disk
- 10+ social platforms (no domain, no proxies needed)
- 20-30 min setup time
- $0 ongoing

### Full Kit (`full/`)
- 8 services (Free Kit + Listmonk + Mailcow + Twenty CRM)
- Browser-stealth module (Patchright + fingerprints + warmup protocol)
- ~4 GB RAM, ~12 GB disk
- 13+ social platforms (including browser-automated personal accounts)
- Cold email + newsletters + CRM
- 30-60 min setup time
- ~$15-30/mo (proxies + domain)

See **`INDEX.md`** for the full side-by-side comparison and migration path.

---

## 💸 Total Cost

| | Free | Full |
|---|---|---|
| **Software** | $0 | $0 |
| **Mac mini** | $0 (you have it) | $0 |
| **Domain** | $0 | ~$12/yr |
| **Proxies** | $0 | $15-30/mo |
| **MiniMax M3 Plus** | (you have it) | (you have it) |
| **Monthly ongoing** | **$0** | **~$15-30** |

---

## 🛡️ What's Pre-Built For You

Every kit includes:

- ✅ `scripts/install-docker.sh` — auto-installs Docker Desktop on a fresh Mac
- ✅ `scripts/00-preflight.sh` — verifies everything, fills in missing pieces
- ✅ `scripts/10-bootstrap.sh` — brings up all services with one command
- ✅ All Python files compile, all bash scripts pass syntax check, all JSON validates
- ✅ Skills files that teach Hermes how to use each service
- ✅ Per-platform OAuth registration links
- ✅ Fingerprint profiles for browser automation (full kit only)
- ✅ Detection-response runbook (full kit only)

---

## 🆘 When Something Breaks

1. Read `free/docs/RUNBOOK.md` or `full/docs/RUNBOOK.md`
2. Read the relevant `skills/[service].md` file
3. Check `docs/ANTIBAN.md` if using browser automation
4. Paste the error into your next Hermes chat — Hermes will diagnose

The scripts are **idempotent** — safe to re-run after fixing any issue.

---

## 📚 Read Order

If this is your first time:

1. **This file** (you're doing it)
2. **`SETUP_PROMPT.md`** (the one to paste into Hermes)
3. **`INDEX.md`** (deep dive on kit differences)
4. Either **`free/README.md`** or **`full/README.md`** (whichever you pick)
5. **`free/FREE_BOOTSTRAP_PROMPT.md`** or **`full/BOOTSTRAP_PROMPT.md`** (your operating manual)

After setup:

- **`docs/RUNBOOK.md`** — day-2 ops
- **`docs/CHANNELS.md`** — per-platform strategy
- **`docs/ANTIBAN.md`** — only if doing browser automation
- **`skills/*.md`** — service-specific reference

---

**Ready? Open `SETUP_PROMPT.md` and paste it into Hermes.**