# Marketing Agent Kits — Index & Decision Guide

Two kits in this bundle. Same goal: turn a fresh Mac mini M4 (16GB) into a self-hosted marketing automation stack.

---

## 📦 Quick Comparison

| | **Free Kit** (`free/`) | **Full Kit** (`full/`) |
|---|---|---|
| Files | 23 | 49 |
| RAM | ~2.3 GB | ~4 GB |
| Disk | ~7 GB | ~12 GB |
| Setup time | 20-30 min | 30-60 min |
| Domain needed | No | Yes |
| Proxies needed | No | $15-30/mo |
| Monthly cost | **$0** | ~$15-30 |
| One-time cost | **$0** | ~$12 (domain) |

---

## 🤔 Decision Tree — Which Kit Do I Use?

```
START
  │
  ├── Do I need cold email outreach?
  │     │
  │     ├── YES → FULL KIT (needs domain + mailcow)
  │     │
  │     └── NO ↓
  │
  ├── Do I need to automate Instagram personal profiles?
  │     │
  │     ├── YES → FULL KIT (needs proxies + browser-use)
  │     │
  │     └── NO ↓
  │
  ├── Do I need to automate TikTok personal profiles?
  │     │
  │     ├── YES → FULL KIT
  │     │
  │     └── NO ↓
  │
  ├── Do I need a CRM to track contacts/deals?
  │     │
  │     ├── YES → FULL KIT (includes Twenty CRM)
  │     │
  │     └── NO ↓
  │
  ├── Do I need newsletters on my own domain?
  │     │
  │     ├── YES → FULL KIT (includes listmonk)
  │     │
  │     └── NO ↓
  │
  ├── Am I okay using only Bluesky + Discord + Mastodon
  │   + Reddit + Slack + Tumblr + Meta-approved channels?
  │     │
  │     ├── YES → FREE KIT ✅
  │     │
  │     └── NO → FULL KIT
  │
END
```

**Default for 80% of users:** start with the **Free Kit**. Upgrade later if needed.

---

## 📱 Platform Support Matrix

| Platform | Free Kit | Full Kit | Setup Time | Cost |
|---|---|---|---|---|
| **Bluesky** | ✅ | ✅ | 5 min | Free |
| **Discord** | ✅ | ✅ | 10 min | Free |
| **Mastodon** | ✅ | ✅ | 15 min | Free |
| **Reddit** | ✅ | ✅ | 15 min | Free |
| **Slack** | ✅ | ✅ | 15 min | Free |
| **Tumblr** | ✅ | ✅ | 15 min | Free |
| **YouTube** | ✅ | ✅ | 30 min + review | Free |
| **Threads** | ✅ | ✅ | 30 min + review | Free |
| **Facebook Pages** | ✅ | ✅ | 30 min + review | Free |
| **Instagram Business** | ✅ | ✅ | 30 min + review | Free |
| **Pinterest** | ✅ | ✅ | 30 min + review | Free |
| **LinkedIn** | ❌ | ✅ | 30 min | Free (limited) |
| **X (Twitter)** | ❌ | ✅ | 30 min | $100/mo |
| **Instagram personal** | ❌ | ✅ | 60 min + warmup | + $15-30/mo proxies |
| **TikTok personal** | ❌ | ✅ | 60 min + warmup | + $15-30/mo proxies |
| **Facebook personal** | ❌ | ✅ | 60 min + warmup | + $15-30/mo proxies |
| **YouTube personal (browser)** | ❌ | ✅ | 60 min + warmup | + $15-30/mo proxies |

## 📧 Email & Outreach

| Feature | Free Kit | Full Kit |
|---|---|---|
| **Cold email outreach** | ❌ | ✅ (mailcow + Twenty CRM) |
| **Newsletter from your domain** | ❌ | ✅ (listmonk + mailcow) |
| **Contact/deal tracking** | ❌ | ✅ (Twenty CRM) |
| **Reply triage** | ❌ | ✅ (Twenty + mailcow parsing) |
| **Required** | — | Domain ($12/yr) |

---

## 🔄 Migration Path (Free Kit → Full Kit)

When you outgrow the free tier:

### Step 1: Get a domain
- Buy at Namecheap, Cloudflare Registrar, or Porkbun (~$12/yr)
- Choose a subdomain for mail (e.g., `mail.yourdomain.com`)

### Step 2: Copy the full kit
```bash
cd ~
# Full kit is already in this bundle at ./full/
cd full
```

### Step 3: Run the additional setup scripts
```bash
bash scripts/30-listmonk.sh   # newsletter service
bash scripts/40-mailcow.sh    # mail server (longest step — DNS)
bash scripts/50-twenty.sh     # CRM
bash scripts/70-stealth.sh    # browser automation (optional)
bash scripts/80-ollama.sh     # embeddings (if not already)
```

### Step 4: Migrate data
- Postiz data: copy `data/` volume contents to the full kit
- n8n workflows: re-import (or export from free, import to full)
- OAuth credentials: copy from old `.env` to new `.env`

---

## 🏗️ When To Upgrade (Decision Triggers)

You'll know you need the full kit when:

- ✅ **You hit the free Meta API limit** (~50 posts/day across Threads/FB/IG)
- ✅ **You want to automate Instagram personal profile** (need proxies)
- ✅ **You start doing serious outreach** (need domain + CRM)
- ✅ **You want newsletters from your own domain** (deliverability)
- ✅ **You have more than 5 active social channels** (need CRM)
- ✅ **You're doing B2B and need LinkedIn** (free kit skips LinkedIn)

Don't upgrade if:
- ❌ You're still in the "try it out" phase
- ❌ You only need 3-5 channels
- ❌ Your audience is primarily on Bluesky/Mastodon/Discord
- ❌ You haven't posted consistently for 3+ months yet

---

## 💬 Common Questions

### "Can I run both kits simultaneously?"
Yes, but they'd use different ports. Set the free kit to use different ports if both are running. Or just stop one.

### "Can I start with the free kit and just add the stealth module?"
Yes! The full kit's `./full/stealth/` directory can be copied into `./free/`. Just run `bash scripts/70-stealth.sh` from the full kit on the free kit's directory.

### "Do I need both kits' bootstrap prompts?"
No. Use only `FREE_BOOTSTRAP_PROMPT.md` for the free kit, or only `BOOTSTRAP_PROMPT.md` for the full kit.

### "Will my data carry over when I upgrade?"
Partially. Postiz data and n8n workflows can be exported/imported. OAuth credentials can be copied. Brand voice files can be copied.

### "What about the 'Plus token plan' for MiniMax M3?"
Both kits work with any Hermes-compatible model. The Plus plan gives you more tokens (longer conversations, more posts per day).

---

## 🎓 Learning Path (suggested)

If you're new to marketing automation:

1. **Week 1**: Set up the free kit. Connect 3 channels (Bluesky, Discord, Mastodon).
2. **Week 2-4**: Post consistently. Learn what works.
3. **Month 2**: Add the Meta-approved channels (Threads, FB Pages, IG Business).
4. **Month 3+**: Decide if you need the full kit.
5. **When ready**: Buy a domain, switch to `./full/`.

---

## 📊 Final Comparison

| Aspect | Free Kit | Full Kit |
|---|---|---|
| **Best for** | Trying it out, small brands, hobby projects | Established businesses, agencies, growth-stage startups |
| **Channels** | 6 instant + 5 with review = 11 | 14+ (including browser-automated personal accounts) |
| **Outreach** | None | Cold email + CRM tracking |
| **Newsletter** | None (or Gmail SMTP, limited) | Full listmonk + your own domain |
| **RAM** | 2.3 GB | 4 GB |
| **Setup time** | 20-30 min | 30-60 min |
| **Ongoing cost** | $0 | $15-30/mo + $12/yr |
| **When you'll outgrow it** | 1-3 months | 6-12 months |

---

**TL;DR:** Start with the **free kit** unless you already know you need a domain and proxies. You can always upgrade later.