---
name: browser-stealth
description: Browser automation module for platforms without free APIs — IG/TikTok/FB. Patchright + fingerprint rotation + human timing.
---

# Browser Stealth — Anti-Ban Automation

## When to use
Only for platforms where official APIs are restricted or require paid tiers:
- **Instagram** (personal profile posting)
- **TikTok** (personal profile posting)
- **Facebook** (personal profile posting — Pages can use the Graph API)
- **YouTube** (if you don't want to apply for Google API access)

For everything else (X, LinkedIn, Threads, Bluesky, Mastodon, Reddit, Discord, Pinterest, Slack), use Postiz with OAuth.

## ⚠️ ToS Reality Check
Every platform's ToS prohibits automated access without their API. You're doing this at your own risk. The techniques here reduce detection but do not eliminate it.

**Recommendations:**
- Use separate "burner" accounts for high-volume automation
- Warm up accounts manually for at least the periods in `platform_warmup.py` before delegating
- Use residential proxies (never datacenter IPs) for browser automation
- Start with conservative rate limits and increase slowly

## Tools
- **[Patchright](https://github.com/Kaliiiiiiiiii-Vinyzu/patchright)** (MIT) — undetectable Playwright fork
- **[browser-use](https://github.com/browser-use/browser-use)** (MIT) — LLM-driven browser automation (we use Patchright directly, not browser-use, for posting)
- Custom: `antiban_engine.py`, `session_manager.py`, `platform_warmup.py`, `orchestrate.py`

## How it works

```
stealth/
├── fingerprint_profiles/
│   ├── generate.py           ← creates 8 realistic Mac M4 fingerprints
│   └── profile_01.json...08  ← each account gets one stable profile
├── antiban_engine.py         ← human timing + mouse + scroll + retry
├── session_manager.py        ← persistent cookies per account
├── platform_warmup.py        ← gradual ramp-up schedule per platform
└── orchestrate.py            ← top-level: load profile → post → save
```

## Calling from Hermes
```python
from stealth.orchestrate import PostSpec, post

spec = PostSpec(
    platform="instagram",
    account="main_brand",
    text="New product drop tomorrow at 9am!",
    hashtags=["newdrop", "fashion", "ootd"],
)
result = asyncio.run(post(spec))
```

## Rate limits (per platform, default in antiban_engine.py)
| Platform | Max posts/day | Min between actions | Warmup days |
|---|---|---|---|
| Instagram | 3 | 30s | 14 |
| TikTok | 4 | 25s | 7 |
| Facebook | 5 | 20s | 14 |
| YouTube | 2 | 60s | 30 |

## Fingerprint techniques (what gets us past detection)
1. **Patchright patches** the chromium automation flags (`navigator.webdriver`, missing `chrome.runtime`, etc.)
2. **Per-account fingerprint** — each account gets one stable profile (UA, screen, locale, timezone)
3. **Canvas/WebGL noise** — Patchright handles via init scripts
4. **Sticky timezone + locale** — match what the account is "from"
5. **Human-like mouse paths** — Bezier curves, not straight lines (see `human_mouse_move`)
6. **Variable typing speed** — log-normal distribution of per-key delays (see `human_type`)
7. **Session warmup** — browse 1-3 unrelated sites before going to the target

## Network
- **Residential proxies** are essential. Datacenter IPs get flagged in <5 posts.
- Recommended providers: IPRoyal ($0.80/GB), Bright Data (premium), Smartproxy
- Configure in `.env`: `PROXY_LIST=http://user:pass@host1:port,http://user:pass@host2:port`
- Rotate: one proxy per account, sticky for the session (don't rotate mid-session)

## Detection signals (what to watch for)
- **CAPTCHA** appearing unexpectedly → screenshot, stop the session, retry next day
- **"Suspicious activity" banners** → back off for 24h
- **Posts not appearing in feed** → possible shadow ban; reduce activity
- **Login challenges** → re-auth manually, then resume

## Pitfalls
- **Don't run multiple browsers concurrently on the same account** — looks like simultaneous sessions from different IPs, instant flag.
- **Headless mode** — we run headful (headless gets flagged faster). xvfb isn't needed on macOS.
- **Cookies expire** — re-login every 30-60 days. The `persist_cookies` function handles this; just monitor.
- **Media files** — `spec.media_path` must be a real local file path, not a URL. Download first if needed.
- **Hashtags** — Instagram limits 30. Don't repeat the same 30 hashtags across posts (spam signal).
