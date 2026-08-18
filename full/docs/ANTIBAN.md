# Anti-Ban Runbook

**Read this BEFORE enabling any browser-automated channel (Instagram, TikTok, Facebook, YouTube).**

This is the operational reference for keeping accounts alive while automating social platforms that don't offer usable free APIs.

---

## TL;DR — The Five Non-Negotiables

1. **Residential proxies** — never use datacenter IPs for IG/TikTok/FB. Budget $5–$30/mo.
2. **Account warmup** — minimum 7 days (TikTok), 14 days (Instagram/Facebook), 30 days (YouTube) of human-like activity before delegating to the agent.
3. **Rate limits** — conservative. 2–5 posts/day max. Most platforms allow power users to do more, but bot detection rewards patience.
4. **One device, one account** — never run two browsers concurrently on the same account.
5. **Detection response** — back off immediately on any signal. Don't try to "push through."

---

## The Detection Landscape (2026)

### What platforms check (most → least)

1. **Behavioral patterns** — actions per unit time, time-of-day, session length
2. **Network origin** — IP type (datacenter vs residential), IP reputation, geo consistency
3. **Device fingerprint** — UA, screen, plugins, canvas/WebGL, automation tells
4. **Account signals** — age, follower/following ratio, post history, verification level
5. **Content signals** — duplicate text, hashtag stuffing, link patterns, image hashing
6. **Graph signals** — who interacts with you, mutual connections, network topology

### What's "free" vs "banned"

| Technique | Safe? | Why |
|---|---|---|
| Real human types the post in the app | ✅ Safe | Native client, real fingerprint |
| Official Graph API with approved scopes | ✅ Safe | Platforms want this for partners |
| Browser automation with Patchright + residential proxy + warmup | ⚠️ Grey | Reduces detection but not zero risk |
| Browser automation with default Playwright + datacenter IP | ❌ Banned within hours | Easy to detect |
| Puppeteer/Selenium without stealth | ❌ Banned within minutes | navigator.webdriver = true |
| API calls without app review | ❌ Rejected | Apps need platform approval |

---

## Platform-Specific Notes

### Instagram

**Detection** — strongest on Meta's side. Uses device attestation, behavioral ML, content hashing.

**Mitigation** —
- Use at most 2-3 actions per hour during warmup
- Don't follow/unfollow in rapid succession (the classic IG growth hack → instant flag)
- Posts with links in caption are penalized — put links in bio
- Hashtag sets must vary: rotating from a pool of 100+ hashtags, never the same 30 twice
- Stories: view 30-50 before posting your own; mimics a real user

**Recommended actions/day**:
- Warmup (days 1-3): 20 likes, 5 follows, 0 posts
- Phase 2 (days 4-7): 50 likes, 10 follows, 1 post
- Phase 3 (days 8-14): 100 likes, 30 follows, 2 posts
- Phase 4 (day 15+): 200 likes, 50 follows, 3 posts, 10 stories

### TikTok

**Detection** — strong. ByteDance runs ML on every interaction.

**Mitigation** —
- Video uploads must look natural (length 15-60s, not 1s)
- Use trending sounds (sourced from /foryou page analysis)
- Don't post the same video twice
- Comments should be varied, not "🔥🔥🔥"

**Recommended actions/day**:
- Warmup: view + like only
- Phase 2: 1 video/day
- Phase 3: 2 videos/day
- Phase 4: 4 videos/day + 50 comments + 30 follows

### Facebook (personal profile)

**Detection** — moderate. Pages are different (Graph API works).

**Mitigation** —
- Most FB automation tools target Groups, which is the noisiest detection surface
- Profile posting is similar to Instagram — same Meta ML
- Use a Facebook Page if you can (Pages have better API access and lower scrutiny)

**Recommended actions/day**:
- Phase 4: 5 posts, 30 comments, 50 likes

### YouTube

**Detection** — Google's strongest (SafetyNet/Play Integrity on mobile, reCAPTCHA on web).

**Mitigation** —
- YouTube Studio via official API is the safest path (apply at console.cloud.google.com)
- Browser automation: very high risk. Most "YouTube upload bots" get caught within 5-10 uploads.
- Consider YouTube Data API v3 — quota is 10,000 units/day, each upload costs 1600 units (so ~6 uploads/day free).

**Recommended actions/day**:
- Phase 4: 2 videos/day max via browser, or use API

---

## Proxy Selection

### Types (worst → best for our use)

| Type | Cost | Ban risk |
|---|---|---|
| Free public proxy | $0 | Instant ban |
| Datacenter proxy (cheapest) | $1/GB | High ban risk for IG/TikTok |
| Datacenter proxy (premium, "clean" IP) | $3-5/GB | Medium ban risk |
| ISP proxy (static residential IP from ISP) | $2-3/IP | Low |
| Residential rotating | $5-15/GB | Lowest |
| Mobile proxy (3G/4G) | $20-50/mo | Lowest but expensive |

**Recommendation**: residential rotating with sticky sessions. IPRoyal is a good starter ($0.80/GB), Smartproxy mid-tier, Bright Data premium.

### Configuration

```bash
# .env
PROXY_LIST=http://user:pass@resi1.example.com:8000,http://user:pass@resi2.example.com:8000
```

Format: one proxy per line in `stealth/proxies/` if you want per-account assignment.

### Per-account proxy assignment

In `stealth/proxies/`, create `instagram_main.json`:
```json
{
  "proxy": "http://user:pass@resi1.example.com:8000",
  "geo": {"country": "US", "state": "CA", "city": "San Francisco"},
  "assigned_at": "2026-08-10T15:00:00Z"
}
```

If no per-account file, the orchestrator picks from `PROXY_LIST` round-robin.

---

## Fingerprint Maintenance

### When to regenerate profiles

- After a permanent ban on the account (new account = new profile)
- Every 6 months (browsers update, fingerprint drift)
- If detection rate spikes unexpectedly

```bash
cd stealth/fingerprint_profiles
python3 generate.py
```

### When to clear a profile

If a profile has been associated with a banned account, retire it. Don't reuse.

### What changes per profile (current setup)

- User-Agent (Chrome version varies)
- Screen resolution (8 variants)
- Locale (4 variants)
- Timezone (4 variants)
- Hardware concurrency / device memory
- WebGL vendor / renderer
- Init scripts (same content but executed in fresh contexts)

What stays the same (and that's intentional):
- Platform (macOS)
- Browser engine family (Chromium)

---

## Detection Response Playbook

### Tier 1: CAPTCHA appears

**Action**:
1. Screenshot: `stealth/screenshots/DETECT_<platform>_<account>_<timestamp>.png`
2. Stop the current session
3. Log a Detection event in Twenty CRM (Activity type "Detection")
4. Back off for 24 hours minimum
5. When resuming, reduce activity by 50% for the next 7 days

**Why**: solving CAPTCHAs from automation is detectable (mouse trajectory, timing).

### Tier 2: "Suspicious activity" warning or action block

**Action**:
1. Stop all automation on this account for 24 hours
2. Manually open the platform in a real browser
3. Browse for 15-30 minutes (acts as "proof of humanity")
4. The platform may ask for ID verification — provide it
5. After 24-48 hours, resume at 50% previous rate

### Tier 3: Shadow ban (posts invisible)

**Action**:
1. Test: log in from a different account (or incognito), search for your hashtags
2. If your posts aren't appearing → confirmed shadow ban
3. Stop posting for 3-7 days
4. Don't repeat the same content/hashtags
5. Engage genuinely with others (like, comment) for 5-10 minutes/day
6. Resume at 30% rate, fully new content

### Tier 4: Permanent ban

**Action**:
1. Stop. Don't appeal — appeals rarely work and waste energy.
2. Create new account with different:
   - Email
   - Phone number
   - Profile photo
   - Username (don't reuse any part)
   - Fingerprint profile (new one from `generate.py`)
   - Proxy IP
3. Wait 30+ days before connecting the new account to automation
4. Start over with full warmup protocol

---

## Monitoring Dashboard

Hermes logs every action to Twenty CRM. Track these metrics:

- **Post success rate** (% of scheduled posts that go live)
- **Detection events** (count per week)
- **Engagement rate** (likes + comments / impressions)
- **Account age** vs **activity volume** (sanity check)

Sudden drop in engagement + spike in detection events = time to back off.

---

## Tools Reference

### Patchright (the undetectable Playwright)

```python
from patchright.async_api import async_playwright

async with async_playwright() as p:
    browser = await p.chromium.launch(
        headless=False,
        channel="chrome",  # not chromium
        args=["--disable-blink-features=AutomationControlled"],
    )
    context = await browser.new_context(
        viewport={"width": 2560, "height": 1440},
        user_agent="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)...",
        locale="en-US",
        timezone_id="America/Los_Angeles",
    )
    # Apply fingerprint patches
    await context.add_init_script("""
        Object.defineProperty(navigator, 'webdriver', {get: () => undefined});
        Object.defineProperty(navigator, 'plugins', {get: () => [1,2,3,4,5]});
    """)
```

### Browser-use (LLM-driven browser agent)

Use `browser-use` when you want the LLM to decide what to click/type. For posting, we use Patchright directly (more deterministic).

```python
from browser_use import Agent
agent = Agent(
    task="Post this image to Instagram with caption 'Hello world'",
    llm=ChatOpenAI(model="gpt-4o"),
)
result = await agent.run()
```

### Captcha solving — DON'T

We do NOT solve CAPTCHAs automatically. If a CAPTCHA appears, abort and let a human handle it. The detection cost of "solved 1000 CAPTCHAs perfectly" is worse than the inconvenience of waiting 24h.

---

## Cost Analysis

| Item | Cost | Why |
|---|---|---|
| Residential proxy | $5-15/mo per account | Required for IG/TikTok |
| Burner accounts (annual) | $0 | Use free email + Google Voice numbers |
| SMS verification | $0.20/number | For accounts that need phone verification (one-time) |
| Detection recovery time | $$ | Lost posting days = lost reach |
| Permanent ban | $$$ | Lost account + followers |

**The math**: spend $15/mo on proxies to avoid a $0 saved by being "clever" with datacenter IPs that get you banned in week 1.

---

## When NOT to use this kit

Some things are out of scope:

- **Buying followers/engagement** — these are fake accounts, and platforms detect them
- **Mass DM spam** — even with proxies, this gets caught within 48h
- **Impersonation** — illegal and immediately reported by real users
- **Coordinated inauthentic behavior** — platforms share signals across their networks

This kit is for **legitimate businesses marketing their own product**. Not for spam farms, not for growth-hacking scams, not for political astroturfing.

If your use case is "I have a small business and want to maintain a presence on social without hiring an agency" — you're in the right place.

---

## See Also

- `stealth/orchestrate.py` — main entry point
- `stealth/antiban_engine.py` — human-like timing primitives
- `stealth/platform_warmup.py` — ramp-up schedule
- `skills/browser-stealth.md` — quick reference
- `skills/antiban-protocol.md` — short version of this doc
