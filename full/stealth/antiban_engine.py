"""
Anti-ban engine for browser automation.

Three layers of mitigation:
  1. Realistic fingerprint (loaded from fingerprint_profiles/)
  2. Human-like timing (jittered delays, randomized scroll, mouse arcs)
  3. Behavioral patterns (warmup, varied post times, occasional 'user' actions)

Why this matters: platforms detect automation through:
  - Browser fingerprint anomalies (handled by Patchright + this module)
  - Timing patterns (always exactly 5min apart → flag)
  - Behavioral lack (no scrolling, no random mouse movement)
  - Network origin (datacenter IP → flag, residential proxy → safer)
  - Account age (new account posting 20x/day → flag)

The orchestrator (orchestrate.py) calls into this module to wrap each action.
"""
from __future__ import annotations
import asyncio
import math
import random
from typing import Awaitable, Callable, TypeVar

T = TypeVar("T")


# ── Timing jitter ───────────────────────────────────────────────────────

def jitter(base_seconds: float, variance: float = 0.4) -> float:
    """Add human-like jitter to a base delay.

    Humans don't wait exact intervals. Use a log-normal distribution which
    approximates real reaction time distribution.
    """
    sigma = math.sqrt(math.log(1 + variance ** 2))
    mu = math.log(base_seconds) - sigma ** 2 / 2
    return max(0.1, random.lognormvariate(mu, sigma))


async def human_sleep(base_seconds: float, variance: float = 0.4):
    await asyncio.sleep(jitter(base_seconds, variance))


# ── Human-like input ────────────────────────────────────────────────────

async def human_type(page, text: str, wpm_min: int = 35, wpm_max: int = 80):
    """Type one character at a time with realistic per-key timing.

    Includes occasional typos + corrections (1.5% rate) — real humans do this.
    """
    chars_per_sec_avg = ((wpm_min + wpm_max) / 2) * 5 / 60  # wpm → cps
    for ch in text:
        # Per-key delay (some keys slower — capitals, numbers, special)
        base = 1.0 / chars_per_sec_avg
        if ch.isupper():
            base *= 1.2
        elif ch in "@#$%^&*()_+{}|:<>?":
            base *= 1.4
        elif ch == " ":
            base *= 0.8
        await asyncio.sleep(jitter(base, variance=0.5))

        await page.keyboard.type(ch, delay=0)

        # Occasional typo + backspace
        if random.random() < 0.015 and ch.isalpha():
            wrong = random.choice([c for c in "abcdefghijklmnopqrstuvwxyz" if c != ch.lower()])
            await page.keyboard.type(wrong.upper() if ch.isupper() else wrong)
            await human_sleep(0.15, 0.5)
            await page.keyboard.press("Backspace")
            await human_sleep(0.1, 0.5)


async def human_mouse_move(page, target_x: int, target_y: int,
                            steps_min: int = 20, steps_max: int = 60):
    """Move mouse in a Bezier-curve-like path with variable speed.

    Not a straight line — that screams bot.
    """
    box = await page.evaluate(
        "() => ({w: window.innerWidth, h: window.innerHeight})"
    )
    start_x = random.randint(0, box["w"])
    start_y = random.randint(0, box["h"])

    steps = random.randint(steps_min, steps_max)
    # Random control point for curve
    cp1_x = (start_x + target_x) / 2 + random.randint(-100, 100)
    cp1_y = (start_y + target_y) / 2 + random.randint(-100, 100)

    for i in range(steps + 1):
        t = i / steps
        # Cubic-ish ease (slow start, fast middle, slow end)
        ease = t * t * (3 - 2 * t)
        # Quadratic bezier with jitter
        x = (1 - t) ** 2 * start_x + 2 * (1 - t) * t * cp1_x + t ** 2 * target_x
        y = (1 - t) ** 2 * start_y + 2 * (1 - t) * t * cp1_y + t ** 2 * target_y
        x += random.uniform(-2, 2)
        y += random.uniform(-2, 2)
        await page.mouse.move(x, y)
        # Variable step delay
        await asyncio.sleep(jitter(0.008, variance=0.6))


async def human_scroll(page, direction: str = "down", amount: int | None = None):
    """Scroll with variable speed and pauses — like reading."""
    if amount is None:
        amount = random.randint(200, 600)
    delta = amount if direction == "down" else -amount

    # Scroll in chunks
    chunks = random.randint(3, 8)
    per_chunk = delta // chunks
    for _ in range(chunks):
        await page.mouse.wheel(0, per_chunk)
        await human_sleep(random.uniform(0.05, 0.2), 0.5)
        # Occasional pause to "read"
        if random.random() < 0.3:
            await human_sleep(random.uniform(0.5, 2.0), 0.5)


# ── Session warmup ──────────────────────────────────────────────────────

async def warmup_session(page, target_url: str):
    """Before doing real work, browse 2-3 unrelated sites.

    A bot that opens instagram.com directly and immediately posts has a
    'cold-start' pattern that platforms flag. Real users browse around first.
    """
    warmup_sites = [
        "https://news.ycombinator.com",
        "https://www.wikipedia.org",
        "https://www.reddit.com",
        "https://www.bbc.com/news",
        "https://www.nytimes.com",
        "https://www.theverge.com",
    ]
    random.shuffle(warmup_sites)
    for site in warmup_sites[:random.randint(1, 3)]:
        await page.goto(site, wait_until="domcontentloaded")
        await human_sleep(random.uniform(2, 5), 0.4)
        await human_scroll(page, "down", random.randint(300, 800))
        await human_sleep(random.uniform(1, 3), 0.4)
    # Now go to the actual target
    await page.goto(target_url, wait_until="domcontentloaded")
    await human_sleep(random.uniform(3, 7), 0.4)


# ── Action rates (per platform) ─────────────────────────────────────────

# Conservative defaults — tune these down for new accounts.
# These match what a "real power user" might do, not what automation scripts usually do.

PLATFORM_RATES = {
    "instagram": {
        "max_posts_per_day": 3,
        "max_likes_per_hour": 60,
        "max_follows_per_day": 40,
        "max_dms_per_day": 20,
        "min_seconds_between_actions": 30,
        "warmup_days": 14,  # account must age this long before posting
    },
    "tiktok": {
        "max_posts_per_day": 4,
        "max_likes_per_hour": 80,
        "max_follows_per_day": 50,
        "max_dms_per_day": 25,
        "min_seconds_between_actions": 25,
        "warmup_days": 7,
    },
    "facebook": {
        "max_posts_per_day": 5,
        "max_likes_per_hour": 100,
        "max_follows_per_day": 30,
        "max_dms_per_day": 30,
        "min_seconds_between_actions": 20,
        "warmup_days": 14,
    },
    "youtube": {
        "max_posts_per_day": 2,
        "max_likes_per_hour": 50,
        "max_follows_per_day": 20,
        "max_dms_per_day": 0,
        "min_seconds_between_actions": 60,
        "warmup_days": 30,
    },
}


def check_rate_limit(platform: str, action: str, count_today: int) -> tuple[bool, str]:
    """Returns (allowed, reason)."""
    rates = PLATFORM_RATES.get(platform, {})
    limit_key = f"max_{action}s_per_day"
    limit = rates.get(limit_key)
    if limit is None:
        return True, ""
    if count_today >= limit:
        return False, f"Hit daily limit of {limit} {action}s for {platform}"
    return True, ""


# ── Retry with backoff on detection ─────────────────────────────────────

async def with_retry(
    fn: Callable[[], Awaitable[T]],
    max_attempts: int = 3,
    base_delay: float = 5.0,
) -> T:
    """Retry an action with exponential backoff if it raises.
    Detection signals (CAPTCHA, 'suspicious activity', etc.) should raise
    a `DetectionError` from inside `fn`.
    """
    last_exc: Exception | None = None
    for attempt in range(1, max_attempts + 1):
        try:
            return await fn()
        except DetectionError as e:
            last_exc = e
            wait = base_delay * (2 ** (attempt - 1)) + jitter(2.0)
            await asyncio.sleep(wait)
    raise last_exc  # type: ignore


class DetectionError(Exception):
    """Raised when the platform shows signs of detecting automation."""
    pass
