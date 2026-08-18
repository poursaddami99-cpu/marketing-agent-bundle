"""
Session manager: persists browser sessions across runs so the agent
doesn't appear to be a new device every time it opens a browser.

Stores:
  - Cookies (per platform, per account)
  - localStorage / sessionStorage
  - Fingerprint profile assignment (so account A always uses profile 1, etc.)

Cookies are stored as JSON in stealth/sessions/{platform}/{account}.json.
"""
from __future__ import annotations
import json
import random
from pathlib import Path
from typing import Any, TYPE_CHECKING

if TYPE_CHECKING:
    # Imports only needed for type checking / runtime use.
    # We keep these optional so the module can be imported on systems
    # where patchright isn't installed yet (kit bootstrap before 70-stealth.sh).
    from patchright.async_api import BrowserContext, Page


SESSIONS_DIR = Path(__file__).parent / "sessions"


def session_path(platform: str, account: str) -> Path:
    SESSIONS_DIR.mkdir(parents=True, exist_ok=True)
    (SESSIONS_DIR / platform).mkdir(exist_ok=True)
    return SESSIONS_DIR / platform / f"{account}.json"


def load_session(platform: str, account: str) -> dict[str, Any] | None:
    """Load a saved session. Returns None if no saved session."""
    p = session_path(platform, account)
    if not p.exists():
        return None
    return json.loads(p.read_text())


def save_session(platform: str, account: str, state: dict[str, Any]) -> None:
    """Persist browser state to disk."""
    p = session_path(platform, account)
    p.write_text(json.dumps(state, indent=2))


def assign_fingerprint(platform: str, account: str) -> dict:
    """Return a stable fingerprint profile for this account.

    Sticky assignment means account X always uses fingerprint Y — this
    matches how real users behave (one device per account).
    """
    p = session_path(platform, account)
    meta_path = p.parent / f"{account}.fingerprint"

    if meta_path.exists():
        idx = int(meta_path.read_text().strip())
    else:
        idx = random.randint(1, 8)
        meta_path.write_text(str(idx))

    profile_path = Path(__file__).parent / "fingerprint_profiles" / f"profile_{idx:02d}.json"
    return json.loads(profile_path.read_text())


async def attach_profile(context: "BrowserContext", profile: dict) -> None:
    """Apply fingerprint patches to a browser context via init scripts."""
    for script in profile["patchright_flags"]["init_scripts"]:
        await context.add_init_script(script)


async def load_cookies(context: "BrowserContext", platform: str, account: str) -> None:
    """Restore saved cookies to a context."""
    state = load_session(platform, account)
    if state and "cookies" in state:
        await context.add_cookies(state["cookies"])


async def persist_cookies(context: "BrowserContext", platform: str, account: str) -> None:
    """Save current cookies to disk."""
    cookies = await context.cookies()
    save_session(platform, account, {"cookies": cookies})


def list_accounts(platform: str) -> list[str]:
    """List all known accounts for a platform."""
    d = SESSIONS_DIR / platform
    if not d.exists():
        return []
    return [
        p.stem
        for p in d.iterdir()
        if p.is_file() and p.suffix == ".json"
    ]
