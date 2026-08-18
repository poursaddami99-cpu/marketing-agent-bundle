"""
Platform warmup protocol.

A new account that starts posting 4x/day on day 1 gets flagged within hours.
This module enforces a gradual ramp-up so accounts look "natural."

The schedule is conservative — for higher-risk platforms (Instagram, TikTok),
you should consider warming accounts manually for at least a week before
delegating to the agent.

Usage:
    from stealth.platform_warmup import WarmupScheduler

    sched = WarmupScheduler(account_created_at=datetime(2026, 8, 1))
    if sched.is_warmed_up_for("instagram", action="post"):
        # safe to post
    else:
        print(sched.next_allowed_action("instagram", "post"))
"""
from __future__ import annotations
from dataclasses import dataclass
from datetime import datetime, timedelta


@dataclass
class WarmupSchedule:
    """How much activity is allowed each day of account age.

    Ramp-up phases:
      Phase 1 (days 1-3):     view-only. Browse, like sparingly. No posts/DMs.
      Phase 2 (days 4-7):     low engagement. 1 post max/day, 5 likes/hour.
      Phase 3 (days 8-14):    moderate. Up to 2 posts/day, 20 likes/hour.
      Phase 4 (days 15-30):   full. Up to platform max.
    """
    platform: str
    phase_1_days: int = 3   # view only
    phase_2_days: int = 7   # 1 post/day
    phase_3_days: int = 14  # 2 posts/day
    phase_4_days: int = 30  # full

    def phase_for(self, age_days: int) -> int:
        if age_days <= self.phase_1_days:
            return 1
        if age_days <= self.phase_2_days:
            return 2
        if age_days <= self.phase_3_days:
            return 3
        return 4

    def allowed_actions(self, age_days: int) -> dict[str, bool | int]:
        phase = self.phase_for(age_days)
        return {
            "view": True,
            "like": phase >= 1 and (5 if phase == 1 else 20 if phase <= 3 else 60),
            "follow": phase >= 2,
            "post": phase >= 2 and (1 if phase == 2 else 2 if phase == 3 else 5),
            "dm": phase >= 3,
            "comment": phase >= 2 and (3 if phase == 2 else 10 if phase == 3 else 25),
        }


PLATFORM_WARMUPS = {
    "instagram": WarmupSchedule("instagram", 3, 7, 14, 30),
    "tiktok":    WarmupSchedule("tiktok", 2, 5, 10, 21),
    "facebook":  WarmupSchedule("facebook", 5, 10, 20, 30),
    "youtube":   WarmupSchedule("youtube", 7, 14, 30, 60),
}


class WarmupScheduler:
    def __init__(self, account_created_at: datetime):
        self.created_at = account_created_at

    def age_days(self, now: datetime | None = None) -> int:
        now = now or datetime.utcnow()
        return max(0, (now - self.created_at).days)

    def is_warmed_up_for(self, platform: str, action: str) -> bool:
        sched = PLATFORM_WARMUPS.get(platform)
        if not sched:
            return True  # unknown platform — allow
        allowed = sched.allowed_actions(self.age_days())
        val = allowed.get(action, False)
        return bool(val)

    def next_allowed_action(self, platform: str, action: str) -> str:
        sched = PLATFORM_WARMUPS.get(platform)
        if not sched:
            return "OK"
        age = self.age_days()
        for phase_end in [sched.phase_1_days, sched.phase_2_days, sched.phase_3_days, sched.phase_4_days]:
            test = WarmupSchedule(sched.platform, phase_end, phase_end, phase_end, phase_end).allowed_actions(age)
            if test.get(action):
                return f"OK (phase {sched.phase_for(age)}, day {age})"
        return f"BLOCKED until account is {sched.phase_4_days} days old (currently day {age})"
