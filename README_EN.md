# AI Security Range Practice Guide

## Overview

This repository hosts the **outline and all tutorials** for the "AI Security Penetration Testing Range Practice - 1 Hour a Day, 42 Days" series.

This repository currently features the **rebuilt WSL + Ubuntu 26.04 edition** of Day 1. It does not audit the host. Instead it imports `C:\WSL\ubuntu-26.04-wsl-amd64.wsl` into an isolated instance named `AISecRange-Ubuntu26`, installs the toolchain inside it, and keeps replayable evidence: an environment baseline, installation logs, and online range probe results. All conclusions are based on measured results.

## Repository

https://github.com/ziaoxin/ai-security-range-guide

## Tutorials

| Tutorial | Path | Description |
| :--- | :--- | :--- |
| Overview (42-day plan) | [tutorials/00-overview.md](tutorials/00-overview.md) | Range inventory, daily schedule, time budget, and fallback rules |
| Day 1: WSL + Ubuntu 26.04 rebuild | [tutorials/day1-wsl.md](tutorials/day1-wsl.md) | Image import, toolchain install, environment baseline, range probing, Gandalf first blood |
| Rules of Engagement | [docs/RoE.md](docs/RoE.md) | Scope, instance isolation, prohibited actions, stop conditions, rollback |
| Session note template | [templates/session-note.md](templates/session-note.md) | Payload / response / side effects / evidence path / defense mapping |

## One-command rebuild and evidence

| Category | Path | Description |
| :--- | :--- | :--- |
| Windows orchestration | [scripts/setup-wsl.ps1](scripts/setup-wsl.ps1) | Import image, run in-guest installation, copy evidence back |
| In-guest installation | [scripts/provision-ubuntu.sh](scripts/provision-ubuntu.sh) | apt / Docker Compose / Python venv / Ollama |
| Baseline script | [scripts/env_check.py](scripts/env_check.py) | Generates `reports/env_baseline.json` |
| Probe script | [scripts/probe_targets.py](scripts/probe_targets.py) | Generates `reports/day01/target_probe.json` |
| Baseline evidence | [reports/env_baseline.json](reports/env_baseline.json) | Measured versions, tools, network and proxy state inside the instance |
| Probe evidence | [reports/day01/target_probe.json](reports/day01/target_probe.json) | Status codes and timestamps for O1-O7 |
| Installation log | [reports/day01/provision.log](reports/day01/provision.log) | Full installation trace with per-step return codes |

Later tutorials will follow the `tutorials/dayN-wsl.md` naming pattern.

## Creator ID

| Item | Identifier |
| :--- | :--- |
| Creator / maintainer | ziaoxin (Yifansec) |
| GitHub account | [ziaoxin](https://github.com/ziaoxin) |
| Repository ID | `ziaoxin/ai-security-range-guide` |
| First created | 2026-12-02 |
| WSL rebuild | 2026-12-02 |
| New WSL instance | `AISecRange-Ubuntu26` (image `ubuntu-26.04-wsl-amd64.wsl`) |

## License

This project is licensed under the **MIT License**. Copyright (c) 2026 Yifansec. See [LICENSE](LICENSE) for the full text.

> Tutorial content is intended only for self-built ranges or explicitly authorized public challenge environments. Do not use it against unauthorized targets. Legal determinations and regulatory filings must be confirmed by qualified professionals.
