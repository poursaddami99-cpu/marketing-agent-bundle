"""
Generate realistic browser fingerprints for stealth automation.

Each profile mimics a real Mac mini M4 (matching the agent's host) but with
varied subtleties that make each session look like a different real user.

We avoid the obvious tells that get detected:
  - Headless Chrome webdriver flag (Patchright handles this)
  - Navigator.webdriver === true
  - Missing chrome.runtime / chrome.csi
  - Mismatched UA vs platform vs screen
  - Static permissions / plugins
  - Canvas fingerprint that re-renders deterministically (we add noise)
  - WebGL vendor/renderer leaks
  - Timezone / locale inconsistencies
"""
from __future__ import annotations
import json
import random
from pathlib import Path

# Variations we cycle through
LANGUAGES = [
    ("en-US", "en-US,en;q=0.9"),
    ("en-GB", "en-GB,en;q=0.9"),
    ("en-CA", "en-CA,en;q=0.9"),
    ("en-AU", "en-AU,en;q=0.9"),
]
TIMEZONES = ["America/Los_Angeles", "America/New_York", "America/Chicago", "America/Denver"]
PLATFORMS = ["MacIntel"]
SCREEN_RES = [
    (2560, 1600),   # MBP 14"
    (3024, 1964),   # MBP 16"
    (2560, 1440),   # Studio Display
    (1920, 1080),   # External
]
COLOR_DEPTH = [24, 30]
PIXEL_RATIOS = [2, 2, 2, 1]  # mostly retina, occasionally 1
HARDWARE_CONCURRENCY = [8, 10, 12, 16]  # M-series cores
DEVICE_MEMORY = [8, 16, 32]

# Realistic Chrome versions on macOS Sonoma+
CHROME_VERSIONS = [
    "130.0.6723.91",
    "131.0.6778.85",
    "132.0.6834.83",
    "133.0.6945.86",
    "134.0.6998.45",
]

WEBGL_VENDORS = ["Google Inc. (Apple)", "Apple Inc."]
WEBGL_RENDERERS = [
    "ANGLE (Apple, Apple M4, OpenGL 4.1)",
    "ANGLE (Apple, Apple M4 Pro, OpenGL 4.1)",
]


def make_profile(seed: int | None = None) -> dict:
    rng = random.Random(seed)
    lang, accept_lang = rng.choice(LANGUAGES)
    tz = rng.choice(TIMEZONES)
    w, h = rng.choice(SCREEN_RES)
    chrome = rng.choice(CHROME_VERSIONS)
    major = chrome.split(".")[0]

    return {
        "user_agent": (
            f"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
            f"AppleWebKit/537.36 (KHTML, like Gecko) "
            f"Chrome/{chrome} Safari/537.36"
        ),
        "platform": rng.choice(PLATFORMS),
        "screen": {"width": w, "height": h},
        "viewport": {"width": w - rng.randint(0, 80), "height": h - rng.randint(80, 200)},
        "color_depth": rng.choice(COLOR_DEPTH),
        "pixel_ratio": rng.choice(PIXEL_RATIOS),
        "locale": lang,
        "accept_language": accept_lang,
        "timezone": tz,
        "hardware_concurrency": rng.choice(HARDWARE_CONCURRENCY),
        "device_memory": rng.choice(DEVICE_MEMORY),
        "webgl_vendor": rng.choice(WEBGL_VENDORS),
        "webgl_renderer": rng.choice(WEBGL_RENDERERS),
        "chrome_version": chrome,
        "sec_ch_ua": f'"Chromium";v="{major}", "Not(A:Brand";v="24", "Google Chrome";v="{major}"',
        "sec_ch_ua_platform": '"macOS"',
        "sec_ch_ua_mobile": "?0",
        # Plugin/permission masks that Patchright needs to apply at context creation
        "patchright_flags": {
            "ignore_default_args": ["--enable-automation"],
            "args": [
                "--disable-blink-features=AutomationControlled",
                "--disable-features=IsolateOrigins,site-per-process",
                "--disable-site-isolation-trials",
                f"--lang={lang}",
            ],
            "init_scripts": [
                # Mask webdriver flag
                "Object.defineProperty(navigator, 'webdriver', {get: () => undefined})",
                # Patch plugins length
                "Object.defineProperty(navigator, 'plugins', {get: () => [1,2,3,4,5]})",
                # Patch languages
                "Object.defineProperty(navigator, 'languages', {get: () => ['" + lang + "', 'en']})",
            ],
        },
    }


def main():
    out_dir = Path(__file__).parent
    # Generate 8 unique profiles
    for i in range(1, 9):
        profile = make_profile(seed=i * 7919)  # prime stride for variety
        path = out_dir / f"profile_{i:02d}.json"
        path.write_text(json.dumps(profile, indent=2))
    print(f"Generated 8 fingerprint profiles in {out_dir}")


if __name__ == "__main__":
    main()
