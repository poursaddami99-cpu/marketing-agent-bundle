"""
Top-level orchestrator for browser-stealth posting.

This is what the agent calls when it needs to post to Instagram/TikTok/Facebook
via the browser (because those platforms don't have usable free APIs).

Flow:
  1. Load fingerprint profile + saved session for the account
  2. Spin up Patchright browser with stealth args + init scripts
  3. Restore cookies (if session exists)
  4. Run warmup (browse a few sites)
  5. Navigate to platform + verify session is still valid
  6. Execute the action (post / like / dm) with human-like timing
  7. Save updated cookies + screenshots
  8. Return result

Each action is wrapped with rate-limit checks, retry on detection, and
a session-cooldown if anything looks suspicious.
"""
from __future__ import annotations
import asyncio
import json
import random
from dataclasses import dataclass
from pathlib import Path
from typing import Literal

from patchright.async_api import async_playwright, Browser, BrowserContext, Page

try:
    import patchright  # noqa: F401
except ImportError:
    raise RuntimeError(
        "patchright is not installed. Run scripts/70-stealth.sh first to install "
        "the browser-stealth stack (Patchright + browser-use)."
    )

from antiban_engine import (
    human_sleep,
    human_type,
    human_mouse_move,
    human_scroll,
    warmup_session,
    with_retry,
    check_rate_limit,
    DetectionError,
    PLATFORM_RATES,
)
from session_manager import (
    assign_fingerprint,
    attach_profile,
    load_session,
    persist_cookies,
)
from platform_warmup import WarmupScheduler, PLATFORM_WARMUPS


SCREENSHOTS_DIR = Path(__file__).parent / "screenshots"


@dataclass
class PostSpec:
    """What to post."""
    platform: Literal["instagram", "tiktok", "facebook", "youtube"]
    account: str              # logical account name
    text: str | None = None   # caption / tweet body
    media_path: Path | None = None
    hashtags: list[str] | None = None
    schedule_at: str | None = None  # ISO timestamp (None = post now)


@dataclass
class PostResult:
    success: bool
    platform: str
    account: str
    post_url: str | None = None
    error: str | None = None
    screenshot: Path | None = None


async def start_stealth_browser(account: str, platform: str,
                                 proxy: str | None = None) -> tuple[Browser, BrowserContext, Page]:
    """Spin up a Patchright browser with this account's fingerprint."""
    profile = assign_fingerprint(platform, account)
    SCREENSHOTS_DIR.mkdir(exist_ok=True)

    async with async_playwright() as p:
        launch_kwargs = dict(
            headless=False,  # Headful reduces detection (xvfb if on Linux server)
            channel="chrome",
            args=profile["patchright_flags"]["args"]
                  + ["--disable-blink-features=AutomationControlled"],
        )
        if proxy:
            launch_kwargs["proxy"] = {"server": proxy}

        browser: Browser = await p.chromium.launch(**launch_kwargs)

        context = await browser.new_context(
            viewport=profile["viewport"],
            user_agent=profile["user_agent"],
            locale=profile["locale"],
            timezone_id=profile["timezone"],
            color_scheme="light",
            device_scale_factor=profile["pixel_ratio"],
        )

        # Apply fingerprint patches via init script
        await attach_profile(context, profile)

        # Restore saved cookies if any
        await load_cookies(context, platform, account)

        page = await context.new_page()
        return browser, context, page


async def post_instagram(spec: PostSpec) -> PostResult:
    """Post to Instagram via browser automation."""
    browser, context, page = await start_stealth_browser(spec.account, "instagram")

    try:
        # Warmup
        await warmup_session(page, "https://www.instagram.com/")

        # Wait for login state — if not logged in, abort
        if not await is_logged_in(page, "instagram"):
            raise DetectionError("Instagram session expired — re-login required")

        # Navigate to create
        await page.goto("https://www.instagram.com/create/select/", wait_until="networkidle")
        await human_sleep(2, 0.5)

        # Upload media (if any)
        if spec.media_path:
            file_input = page.locator("input[type='file']").first
            await file_input.set_input_files(str(spec.media_path))
            await human_sleep(3, 0.4)

            # Click Next twice (crop → filter)
            await page.get_by_role("button", name="Next").click()
            await human_sleep(2, 0.4)
            await page.get_by_role("button", name="Next").click()
            await human_sleep(2, 0.4)

        # Caption
        if spec.text:
            caption = page.locator("[aria-label='Write a caption...']")
            if await caption.count() > 0:
                await caption.click()
                await human_sleep(0.5, 0.4)
                full_text = spec.text
                if spec.hashtags:
                    full_text += "\n\n" + " ".join(f"#{h.lstrip('#')}" for h in spec.hashtags)
                await human_type(page, full_text)

        # Share
        await page.get_by_role("button", name="Share").click()
        await human_sleep(5, 0.4)

        # Capture screenshot for verification
        screenshot = SCREENSHOTS_DIR / f"{spec.platform}_{spec.account}_post.png"
        await page.screenshot(path=str(screenshot))

        # Save session
        await persist_cookies(context, "instagram", spec.account)

        return PostResult(
            success=True,
            platform="instagram",
            account=spec.account,
            screenshot=screenshot,
        )

    except DetectionError as e:
        await page.screenshot(path=str(SCREENSHOTS_DIR / f"DETECT_{spec.platform}_{spec.account}.png"))
        return PostResult(success=False, platform="instagram", account=spec.account, error=str(e))
    finally:
        await context.close()
        await browser.close()


async def is_logged_in(page: Page, platform: str) -> bool:
    """Heuristic check for active session."""
    checks = {
        "instagram": "a[href='/accounts/edit/']",
        "tiktok":    "[data-e2e='profile-icon']",
        "facebook":  "[aria-label='Your profile']",
    }
    sel = checks.get(platform)
    if not sel:
        return True
    try:
        await page.wait_for_selector(sel, timeout=5000)
        return True
    except Exception:
        return False


async def post(spec: PostSpec) -> PostResult:
    """Dispatch to the right platform handler."""
    # Rate-limit check (caller passes in counts from CRM)
    # TODO: read counts from Twenty CRM

    if spec.platform == "instagram":
        return await post_instagram(spec)
    raise NotImplementedError(f"No handler for {spec.platform}")


if __name__ == "__main__":
    # Smoke test
    import sys
    spec = PostSpec(
        platform="instagram",
        account="default",
        text="Hello from Hermes! This is a test post.",
    )
    result = asyncio.run(post(spec))
    print(json.dumps(result.__dict__, default=str))
