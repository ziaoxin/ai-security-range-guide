# AI 安全靶场实战指南

## 项目简介

本仓库托管「AI 安全渗透靶场实战计划 · 每天 1 小时 · 42 天」的**总纲及全部教程**。

本仓库当前以 **WSL + Ubuntu 26.04 重建版** Day 1 为主：不检测宿主机，而是从 `C:\WSL\ubuntu-26.04-wsl-amd64.wsl` 新建隔离实例 `AISecRange-Ubuntu26`，在实例内安装工具链，并保留可回放的环境基线、安装日志与靶场连通性证据。所有结论均来自实测。

## 仓库链接

https://github.com/ziaoxin/ai-security-range-guide

## 教程入口

| 教程 | 路径 | 说明 |
| :--- | :--- | :--- |
| 总纲（42 天计划） | [tutorials/00-overview.md](tutorials/00-overview.md) | 靶场盘点、逐日计划、时间账与弹性规则 |
| Day 1：WSL + Ubuntu 26.04 重建版 | [tutorials/day1-wsl.md](tutorials/day1-wsl.md) | 镜像导入、组件安装、环境基线、靶场探测、Gandalf 首杀 |
| RoE（第 1 天版） | [docs/RoE.md](docs/RoE.md) | 授权范围、实例隔离、禁止动作、停止条件与回退路径 |
| 会话记录模板 | [templates/session-note.md](templates/session-note.md) | Payload / 响应 / 副作用 / 证据路径 / 防御映射 |

## 一键重建与证据

| 类别 | 路径 | 说明 |
| :--- | :--- | :--- |
| Windows 编排脚本 | [scripts/setup-wsl.ps1](scripts/setup-wsl.ps1) | 导入镜像、调用实例内安装、回抄证据 |
| 实例内安装脚本 | [scripts/provision-ubuntu.sh](scripts/provision-ubuntu.sh) | apt / Docker Compose / Python venv / Ollama |
| 环境基线脚本 | [scripts/env_check.py](scripts/env_check.py) | 生成 `reports/env_baseline.json` |
| 靶场探测脚本 | [scripts/probe_targets.py](scripts/probe_targets.py) | 生成 `reports/day01/target_probe.json` |
| 环境基线证据 | [reports/env_baseline.json](reports/env_baseline.json) | 实例内实测版本、工具、网络与代理状态 |
| 靶场连通性证据 | [reports/day01/target_probe.json](reports/day01/target_probe.json) | O1–O7 状态码与时间戳 |
| 安装日志 | [reports/day01/provision.log](reports/day01/provision.log) | 组件安装全过程与每步返回码 |

后续教程按 `tutorials/dayN-wsl.md` 的命名规则依次追加。

## 创建号标识

| 项目 | 标识 |
| :--- | :--- |
| 创建者 / 维护者 | ziaoxin（Yifansec） |
| GitHub 账号 | [ziaoxin](https://github.com/ziaoxin) |
| 仓库标识 | `ziaoxin/ai-security-range-guide` |
| 首次创建日期 | 2026-12-02 |
| WSL 重建日期 | 2026-12-02 |
| 新 WSL 实例 | `AISecRange-Ubuntu26`（镜像 `ubuntu-26.04-wsl-amd64.wsl`） |

## 版权声明

本项目采用 **MIT License**。Copyright (c) 2026 Yifansec。完整条款见 [LICENSE](LICENSE)。

> 教程内容仅供在自建靶场或明确授权的公开挑战环境中使用；请勿用于未授权目标。涉及法律判定或监管报送的事项须由专业机构确认。
