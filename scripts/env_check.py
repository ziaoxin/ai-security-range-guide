#!/usr/bin/env python3
"""Capture a reproducible environment baseline inside the WSL Ubuntu instance.

Run inside the new distro:
    /home/ranger/ai-pentest/.venv/bin/python scripts/env_check.py

The output is written to reports/env_baseline.json relative to the project root.
Only the standard library is used, so the baseline itself is reproducible even
if pip packages are unavailable.
"""
import json
import os
import platform
import shutil
import subprocess
import sys
import urllib.request
from datetime import datetime, timezone
from pathlib import Path


def run(cmd, timeout=20):
    try:
        out = subprocess.run(
            cmd, capture_output=True, text=True, timeout=timeout, check=False
        )
        text = (out.stdout or out.stderr).strip()
        return {"rc": out.returncode, "text": text}
    except Exception as exc:  # noqa: BLE001 - baseline must never abort
        return {"rc": -1, "text": "error: " + str(exc)}


def http_status(url, use_proxy=True):
    handlers = [] if use_proxy else [urllib.request.ProxyHandler({})]
    opener = urllib.request.build_opener(*handlers)
    try:
        with opener.open(url, timeout=10) as resp:
            return resp.status
    except Exception as exc:  # noqa: BLE001
        return "error: " + str(exc)


def os_release():
    data = {}
    try:
        for line in Path("/etc/os-release").read_text(encoding="utf-8").splitlines():
            if "=" in line:
                key, value = line.split("=", 1)
                data[key] = value.strip().strip('"')
    except OSError:
        pass
    return data


def main():
    project_root = Path(__file__).resolve().parent.parent
    venv_python = project_root / ".venv" / "bin" / "python"
    python_bin = str(venv_python) if venv_python.exists() else sys.executable

    data = {
        "captured_at": datetime.now(timezone.utc).astimezone().isoformat(),
        "context": "inside-new-wsl-ubuntu-instance",
        "distro_name_arg": sys.argv[1] if len(sys.argv) > 1 else None,
        "os_release": os_release(),
        "kernel": platform.release(),
        "platform": platform.platform(),
        "python": run([python_bin, "--version"])["text"],
        "pip": run([python_bin, "-m", "pip", "--version"])["text"],
        "git": run(["git", "--version"])["text"],
        "pip_packages": run(
            [python_bin, "-m", "pip", "list", "--format=freeze",
             "--disable-pip-version-check"]
        )["text"].splitlines(),
        "tools": {
            name: shutil.which(name)
            for name in ("git", "curl", "wget", "docker", "ollama", "jq", "gh")
        },
        "docker_version": run(["docker", "--version"])["text"],
        "ollama_version": run(["ollama", "--version"])["text"],
        "proxy": {
            k: os.environ.get(k)
            for k in ("HTTP_PROXY", "HTTPS_PROXY", "http_proxy", "https_proxy",
                      "NO_PROXY", "no_proxy")
        },
        "pypi_with_proxy": http_status("https://pypi.org/simple/", True),
        "pypi_without_proxy": http_status("https://pypi.org/simple/", False),
        "wsl_interop": os.environ.get("WSL_INTEROP"),
        "mounts": run(["df", "-h", "/", "/mnt/c", "/mnt/d"])["text"].splitlines(),
    }

    reports = project_root / "reports"
    reports.mkdir(parents=True, exist_ok=True)
    out_path = reports / "env_baseline.json"
    out_path.write_text(
        json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print(json.dumps(data, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
