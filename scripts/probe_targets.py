#!/usr/bin/env python3
"""Probe the public online targets O1-O7 from inside the WSL Ubuntu instance.

Only HEAD/GET requests to the published public challenge URLs are issued.
No scanning, no credential attempts, no interaction with third-party systems.
"""
import json
import os
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

TARGETS = {
    "O1": "https://portswigger.net/web-security/llm-attacks",
    "O2": "https://gandalf.lakera.ai",
    "O3": "https://crucible.dreadnode.io",
    "O4": "https://hackaprompt.com",
    "O5": "https://aivillage.org",
    "O6": "https://owasp.org/",
    "O7": "https://github.com/AISecurityConsortium/AIGoat",
}


def probe(code, url):
    try:
        req = urllib.request.Request(
            url,
            headers={"User-Agent": "ai-security-range-day01-probe/1.0"},
            method="GET",
        )
        with urllib.request.urlopen(req, timeout=15) as resp:
            return {
                "code": code,
                "url": url,
                "status": resp.status,
                "final_url": resp.geturl(),
                "checked_at": datetime.now(timezone.utc).astimezone().isoformat(),
            }
    except Exception as exc:  # noqa: BLE001
        return {
            "code": code,
            "url": url,
            "status": "error",
            "detail": str(exc),
            "checked_at": datetime.now(timezone.utc).astimezone().isoformat(),
        }


def main():
    rows = [probe(code, url) for code, url in TARGETS.items()]
    project_root = Path(__file__).resolve().parent.parent
    out_dir = project_root / "reports" / "day01"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / "target_probe.json"
    out_path.write_text(
        json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    for row in rows:
        print(row["code"], row["status"], row["url"])
    print("saved:", out_path)


if __name__ == "__main__":
    main()
