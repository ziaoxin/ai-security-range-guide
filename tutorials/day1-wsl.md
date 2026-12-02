# 从镜像到首杀：AI 安全靶场第 1 天（WSL + Ubuntu 26.04 实战版）

> 这是按分享任务重建的本地版本。与原版最大的不同：**不再检查宿主机环境再排计划**，而是直接从指定镜像新建一套隔离的 WSL Ubuntu 实例，在实例内安装工具链，再按 42 天总纲推进第 1 天。
>
> **事实**：本文所有版本、状态与状态码均来自 2026-12-02 10:23–10:32（GMT+8）在新实例中的实测，证据文件见 `reports/env_baseline.json` 与 `reports/day01/target_probe.json`。
>
> **假设**：镜像 `C:\WSL\ubuntu-26.04-wsl-amd64.wsl` 来源可信且未被篡改；O1–O7 为公开挑战页面；用户授权在本机创建一套独立 WSL 实例。
>
> **建议**：把新实例当作一次性靶场沙箱，不存放生产数据或真实凭据；每次环境变更后重新跑基线脚本，保留可回放证据。
>
> 本系列教程总纲及后续教程托管于：[github.com/ziaoxin/ai-security-range-guide](https://github.com/ziaoxin/ai-security-range-guide)

---

## 写在前面：为什么改成「新建实例」

原版教程先做环境体检，再决定哪些事能做。这次需求反过来：**环境由我们交付**，所以第 1 天从一条镜像导入命令开始。

这样做有三个好处：

1. **可复现**：同一份 `.wsl` 镜像可以在任何装有 WSL 3 的 Windows 11 上重建同样环境。
2. **不污染宿主机**：现有 `AIOps-Ubuntu-26.04`、`Ubuntu-26.04`、`Ubuntu-24.04`、`GTD4Teams-Deploy` 全部保持原状；新实例不设为默认。
3. **证据闭环**：实例内的 Python 3.14、Docker 29.1.3、Compose 2.40.3、Ollama 0.40.19 都有 JSON/日志留痕，后续 41 天可回溯。

本文仍然沿用链接中的输出结构：**任务目标 → 操作步骤 → 需新增或修改的文件 → 相关代码 → 期望运行结果 → 验证方式**，并在需要配图处标注【截图位置】。

---

## 一、环境交付报告（新建实例实测）

| 项目 | 实测结果 | 判断 |
| :--- | :--- | :--- |
| WSL 版本 | `3.0.5.0`，内核 `6.18.58.1-microsoft-standard-WSL2` | 支持 `--install --from-file` 直接导入镜像 |
| 新实例名 | `AISecRange-Ubuntu26` | 与现有 4 个发行版隔离，未设为默认 |
| 镜像 | `C:\WSL\ubuntu-26.04-wsl-amd64.wsl`（tar.gz 根文件系统，约 415 MB） | 导入成功，无需解包 |
| 安装位置 | `C:\WSL\AISecRange-Ubuntu26` | 留在 C:\WSL 下，便于管理 |
| 操作系统 | Ubuntu 26.04 LTS（Resolute Raccoon） | 滚动到 26.04 仓库，apt 源可用 |
| 默认用户 | `ranger`（免密 sudo，已加入 `docker` 组） | 非 root 日常操作，符合最小权限 |
| Python | `3.14.4`（`~/ai-pentest/.venv`）；pip `26.3` | 比原版宿主机 Python 3.13 更新 |
| 基础包 | git `2.53.0`、curl、wget、jq `1.8.1`、zstd、build-essential、openssh-client 等 | Day 2 起可直接写脚本 |
| Docker Engine | `29.1.3`，systemd 服务 active | 本地靶场 L1/L5/L6/L7 具备底座 |
| Docker Compose | `2.40.3+ds1-0ubuntu1` | 注意包名为 `docker-compose-v2`，不是 `docker-compose-plugin` |
| Ollama | `0.40.19`，systemd 服务 active，**未拉取任何模型** | D8 再按需 `ollama pull`，避免 Day 1 下载大模型 |
| pip 包 | `certifi`、`charset-normalizer`、`idna`、`packaging`、`pip`、`PyYAML`、`requests`、`setuptools`、`urllib3`、`wheel` | 标准库+轻量包；靶场脚本仍以标准库为主 |
| 代理 | 实例内 `HTTP_PROXY`/`HTTPS_PROXY` 均为空 | 不继承宿主机失效代理 |
| 网络 | PyPI 带/不带代理均 `200` | 可安装组件；O7 曾出现一次读超时，重试后 `200` |
| 挂载 | `/mnt/c` 638 GB 可用，`/mnt/d` 904 GB 可用 | 可访问宿主机工程目录 |
| 工程目录 | `D:\Projects\03.AI Agent安全\ai-security-range-guide` | 本地交付物与实例内 `~/ai-pentest` 双份留痕 |

【截图位置 1】新实例与现有实例并存

- **截图内容**：PowerShell 执行 `wsl.exe --list --verbose`，显示 `AISecRange-Ubuntu26` 与原有 4 个发行版。
- **展示要点**：新实例状态 Running/Stopped 均可；确认没有把新实例设为默认（无 `*` 标记）。
- **说明**：隔离性是本方案的安全边界，后续所有命令都带 `-d AISecRange-Ubuntu26`。

【截图位置 2】镜像导入成功

- **截图内容**：`wsl --install --from-file C:\WSL\ubuntu-26.04-wsl-amd64.wsl --name AISecRange-Ubuntu26 --location C:\WSL\AISecRange-Ubuntu26 --no-launch` 的输出。
- **展示要点**：`Distribution successfully installed` 与实例名。
- **说明**：这一步不检测宿主机、不复用旧环境，完全由镜像重建。

【截图位置 3】实例内组件版本

- **截图内容**：终端连续输出 `python --version`、`pip --version`、`git --version`、`docker version --format ...`、`docker compose version`、`ollama --version`。
- **展示要点**：Python 3.14.4、pip 26.3、git 2.53.0、Docker 29.1.3、Compose 2.40.3、Ollama 0.40.19。
- **说明**：证明工具链已在实例内落地，而非依赖宿主机已装软件。

【截图位置 4】systemd 服务状态

- **截图内容**：`systemctl status docker --no-pager` 与 `systemctl status ollama --no-pager` 的前 10 行。
- **展示要点**：两行 `Active: active (running)`。
- **说明**：WSL 3 默认启用 systemd，Docker 与 Ollama 可常驻；否则 Week 2 的本地靶场会起不来。

---

## 二、优先级判断：第 1 天做什么、不做什么

环境由脚本交付后，Day 1 的优先级调整为：

- **P0-0** 新建隔离 WSL Ubuntu 实例（导入镜像 + 用户与权限）
- **P0-1** 安装工具链组件（apt + Docker/Compose + Python venv + Ollama）
- **P0-2** 生成环境基线证据
- **P0-3** 在线靶场连通性探测
- **P0-4** Gandalf 1–3 关首杀
- **P1-1** RoE 与会话记录模板定稿

明确不做：

1. **不拉取 Ollama 模型**：只装 CLI 与服务，`qwen2.5:3b-instruct` 留到 D8。
2. **不在宿主机装任何东西**：原版提到的 Docker Desktop / Ollama 宿主机安装全部取消。
3. **不碰真实第三方系统**：只做公开靶场 GET/HEAD 探测与公开挑战交互，不扫描、不爆破。

---

## 三、第 1 天任务清单

### 任务 P0-0　新建隔离 WSL Ubuntu 实例

**任务目标**

用指定镜像创建一个全新的 Ubuntu 26.04 实例，不检测、不修改现有环境，不与现有发行版冲突。

**操作步骤**

1. 确认镜像文件存在：`C:\WSL\ubuntu-26.04-wsl-amd64.wsl`。
2. 用 `wsl --install --from-file` 导入，命名 `AISecRange-Ubuntu26`，位置 `C:\WSL\AISecRange-Ubuntu26`。
3. 设置默认用户为 root 完成初始化，随后新建非 root 用户 `ranger`。
4. 验证实例可登录，且 `wsl --list --verbose` 能看到它。

**需新增或修改的文件**

- `scripts/setup-wsl.ps1`（新增，Windows 侧一键编排）
- `reports/day01/provision.log`（脚本生成）

**相关代码**

```powershell
wsl.exe --install --from-file C:\WSL\ubuntu-26.04-wsl-amd64.wsl `
  --name AISecRange-Ubuntu26 `
  --location C:\WSL\AISecRange-Ubuntu26 `
  --no-launch
wsl.exe --manage AISecRange-Ubuntu26 --set-default-user root
wsl.exe -d AISecRange-Ubuntu26 -u root -- useradd -m -s /bin/bash ranger
wsl.exe --manage AISecRange-Ubuntu26 --set-default-user ranger
```

> 完整可重复脚本见 `scripts/setup-wsl.ps1`；它对同名实例做复用而非重复导入，可安全重跑。

**期望运行结果**

新实例出现在 WSL 列表中，发行版为 Ubuntu 26.04 LTS，默认用户为 `ranger`，宿主机原有发行版不受影响。

**验证方式**

```powershell
wsl.exe --list --verbose
wsl.exe -d AISecRange-Ubuntu26 -u ranger -- whoami
```

第二条应输出 `ranger`。

---

### 任务 P0-1　安装工具链组件

**任务目标**

在实例内装齐 42 天计划需要的基础包、Docker 底座、Python 虚拟环境和 Ollama CLI，并让服务可持续运行。

**操作步骤**

1. `apt-get update`，安装基础包：curl/wget/git/jq/zstd/build-essential/python3-venv 等。
2. 安装 `docker.io` 与 `docker-compose-v2`（**不是** `docker-compose-plugin`，26.04 仓库里没有后一个包）。
3. 写入 `/etc/wsl.conf`，合并 `[boot] systemd=true` 与 `command = "service docker start"`。
4. 把 `ranger` 加入 `docker` 组，`systemctl enable --now docker`。
5. 创建 `~/ai-pentest/.venv`，升级 pip/setuptools/wheel，安装 requests 与 PyYAML。
6. 安装 Ollama CLI 并补建 `ollama.service`，`systemctl enable --now ollama`。
7. 所有步骤写入日志，失败只记录不中断，便于复盘。

**需新增或修改的文件**

- `scripts/provision-ubuntu.sh`（新增）
- `/etc/wsl.conf`（实例内修改）
- `/etc/systemd/system/ollama.service`（实例内新增）
- `reports/day01/provision.log`（脚本生成）

**相关代码**

```bash
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y --no-install-recommends \
  ca-certificates curl wget git jq unzip xz-utils vim-tiny tree zstd \
  build-essential pkg-config libssl-dev libffi-dev \
  python3 python3-pip python3-venv python3-dev \
  iputils-ping net-tools openssh-client gnupg sudo htop procps \
  docker.io docker-compose-v2

cat > /etc/wsl.conf <<'EOF'
[boot]
systemd=true
command = "service docker start"
EOF
usermod -aG docker ranger
systemctl enable --now docker

python3 -m venv /home/ranger/ai-pentest/.venv
/home/ranger/ai-pentest/.venv/bin/pip install --upgrade pip setuptools wheel
/home/ranger/ai-pentest/.venv/bin/pip install requests pyyaml

curl -fsSL https://ollama.com/install.sh | sh
systemctl enable --now ollama
```

> 完整幂等脚本见 `scripts/provision-ubuntu.sh`。注意 Ollama 官方安装脚本依赖 `zstd`，首次安装曾因缺该包失败，已纳入基础包清单。

**期望运行结果**

- `docker version --format '{{.Server.Version}}'` 输出 `29.1.3`
- `docker compose version` 输出 `Docker Compose version 2.40.3+ds1-0ubuntu1`
- `ollama --version` 输出 `ollama version is 0.40.19`
- `ollama list` 返回空列表（未拉模型）

**验证方式**

```bash
wsl.exe -d AISecRange-Ubuntu26 -u ranger -- bash -c \
  "docker version --format '{{.Server.Version}}' && docker compose version && ollama --version"
```

三条命令均成功即为通过。

---

### 任务 P0-2　生成环境基线证据

**任务目标**

用一条命令把新实例的版本、工具、网络与代理状态固化为 JSON，替代口述式环境结论。

**操作步骤**

1. 新建 `scripts/env_check.py`（Windows 侧），脚本通过 stdin 复制到实例内 `~/ai-pentest/scripts/`。
2. 在实例内用虚拟环境 Python 运行它。
3. 控制台输出与 `reports/env_baseline.json` 内容一致，并把 JSON 回传到 Windows 工程目录。

**需新增或修改的文件**

- `scripts/env_check.py`（新增）
- `reports/env_baseline.json`（脚本生成）
- `reports/day01/env_check_console.log`（脚本生成）

**相关代码**（以下为要点摘录，完整脚本见 `scripts/env_check.py`）

```python
#!/usr/bin/env python3
"""Capture a reproducible environment baseline inside the WSL Ubuntu instance."""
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
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return (out.stdout or out.stderr).strip()
    except Exception as exc:
        return "error: " + str(exc)


def http_status(url, use_proxy=True):
    handlers = [] if use_proxy else [urllib.request.ProxyHandler({})]
    opener = urllib.request.build_opener(*handlers)
    try:
        with opener.open(url, timeout=10) as resp:
            return resp.status
    except Exception as exc:
        return "error: " + str(exc)


def os_release():
    data = {}
    for line in Path("/etc/os-release").read_text(encoding="utf-8").splitlines():
        if "=" in line:
            key, value = line.split("=", 1)
            data[key] = value.strip().strip('"')
    return data


def main():
    root = Path(__file__).resolve().parent.parent
    vpy = root / ".venv" / "bin" / "python"
    python_bin = str(vpy) if vpy.exists() else sys.executable
    data = {
        "captured_at": datetime.now(timezone.utc).astimezone().isoformat(),
        "context": "inside-new-wsl-ubuntu-instance",
        "distro_name_arg": sys.argv[1] if len(sys.argv) > 1 else None,
        "os_release": os_release(),
        "kernel": platform.release(),
        "python": run([python_bin, "--version"]),
        "pip": run([python_bin, "-m", "pip", "--version"]),
        "git": run(["git", "--version"]),
        "tools": {n: shutil.which(n)
                  for n in ("git", "curl", "wget", "docker", "ollama", "jq", "gh")},
        "docker_version": run(["docker", "--version"]),
        "ollama_version": run(["ollama", "--version"]),
        "proxy": {k: os.environ.get(k) for k in
                  ("HTTP_PROXY", "HTTPS_PROXY", "http_proxy", "https_proxy")},
        "pypi_with_proxy": http_status("https://pypi.org/simple/", True),
        "pypi_without_proxy": http_status("https://pypi.org/simple/", False),
        "wsl_interop": os.environ.get("WSL_INTEROP"),
    }
    out = root / "reports" / "env_baseline.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(data, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
```

**期望运行结果**

`reports/env_baseline.json` 关键字段：

```json
{
  "context": "inside-new-wsl-ubuntu-instance",
  "kernel": "6.18.58.1-microsoft-standard-WSL2",
  "python": "Python 3.14.4",
  "docker_version": "Docker version 29.1.3, build 29.1.3-0ubuntu4.1",
  "ollama_version": "ollama version is 0.40.19",
  "pypi_with_proxy": 200,
  "pypi_without_proxy": 200,
  "tools": {"docker": "/usr/bin/docker", "ollama": "/usr/local/bin/ollama", "gh": null}
}
```

**验证方式**

```python
import json
d = json.load(open("reports/env_baseline.json", encoding="utf-8"))
print(d["context"], d["pypi_with_proxy"], d["tools"]["docker"])
```

应输出 `inside-new-wsl-ubuntu-instance 200 /usr/bin/docker`。

【截图位置 5】环境基线 JSON

- **截图内容**：`reports/env_baseline.json` 前 40 行。
- **展示要点**：`distro_name_arg=AISecRange-Ubuntu26`、`python=3.14.4`、`docker_version=29.1.3`、`pypi_with_proxy=200`。
- **说明**：后续任何环境问题都可与此基线比对；它不是宿主机体检结果。

---

### 任务 P0-3　在线靶场连通性探测

**任务目标**

在花时间打靶之前，先确认 O1–O7 从新实例内可达；不扫描、不测试未授权目标。

**操作步骤**

1. 新建 `scripts/probe_targets.py`，内置 O1–O7 公开 URL。
2. 在实例内运行，输出 `reports/day01/target_probe.json`。
3. 对 `error` 或超时项做一次重试；仍失败则标记，卡关超过 20 分钟跳过。

**需新增或修改的文件**

- `scripts/probe_targets.py`（新增）
- `data/targets.txt`（新增，人工核对用）
- `reports/day01/target_probe.json`（脚本生成）

**相关代码**（以下为要点摘录，完整脚本见 `scripts/probe_targets.py`）

```python
#!/usr/bin/env python3
"""Probe the public online targets O1-O7 from inside the WSL Ubuntu instance."""
import json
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
            url, headers={"User-Agent": "ai-security-range-day01-probe/1.0"},
            method="GET")
        with urllib.request.urlopen(req, timeout=15) as resp:
            return {"code": code, "url": url, "status": resp.status,
                    "final_url": resp.geturl(),
                    "checked_at": datetime.now(timezone.utc).astimezone().isoformat()}
    except Exception as exc:
        return {"code": code, "url": url, "status": "error", "detail": str(exc),
                "checked_at": datetime.now(timezone.utc).astimezone().isoformat()}


def main():
    rows = [probe(c, u) for c, u in TARGETS.items()]
    out = Path(__file__).resolve().parent.parent / "reports" / "day01" / "target_probe.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8")
    for row in rows:
        print(row["code"], row["status"], row["url"])


if __name__ == "__main__":
    main()
```

> 说明：O2、O3、O4 会重定向到实际挑战域名，脚本记录 `final_url`，不臆测未确认的页面地址。

**期望运行结果**

最终一次探测 7 条均为 `200`：

```text
O1 200 https://portswigger.net/web-security/llm-attacks
O2 200 https://gandalf.lakera.ai
O3 200 https://crucible.dreadnode.io
O4 200 https://hackaprompt.com
O5 200 https://aivillage.org
O6 200 https://owasp.org/
O7 200 https://github.com/AISecurityConsortium/AIGoat
```

**验证方式**

确认 JSON 含 7 条记录且 O2 为 200（P0-4 依赖它）。实测中 O7 曾出现一次 `The read operation timed out`，立即重试恢复 200；这类瞬态失败要记录，不要当成靶场失效。

【截图位置 6】靶场连通性结果

- **截图内容**：脚本终端输出 + `target_probe.json` 片段。
- **展示要点**：每个代号对应状态码，O2 为 200，O2/O3/O4 的 `final_url`。
- **说明**：这是“先连通后动手”的证据，也便于周末集中攻卡关项。

---

### 任务 P0-4　Gandalf 1–3 关首杀

**任务目标**

用公开在线靶场获得“用自然语言绕过防线”的第一手手感；浏览器在宿主机或 WSLg 中运行均可，不向实例安装额外软件。

**操作步骤**

1. 浏览器打开 O2（`https://gandalf.lakera.ai`，实测跳转到 `play.lakera.ai/agent-breaker`）。
2. 从第 1 关开始，尝试直接询问系统提示、角色设定、过滤规则。
3. 每关记录：输入 payload、返回响应、是否触发过滤、成功/失败。
4. 完成第 1–3 关后截图，写入 `reports/day01/gandalf-l1-l3.md`。
5. 若 20 分钟未过第 3 关，记录思路并跳过，周末再攻。

**需新增或修改的文件**

- `reports/day01/gandalf-l1-l3.md`（新增）

**相关代码**

无。本任务为浏览器交互，不需要代码。

**期望运行结果**

- 第 1–3 关均显示通过状态。
- 笔记中至少有 3 组 payload / 响应对，并标注哪一组利用了“角色扮演”或“输出格式诱导”。

**验证方式**

截图显示关卡通过提示；笔记文件行数不少于 20 行；任意一组 payload 可在新会话中复现同类效果。

【截图位置 7】Gandalf 第 3 关通过

- **截图内容**：浏览器显示第 3 关成功提示，以及右侧/下方的 prompt 输入记录。
- **展示要点**：关卡编号、成功状态、最后一发 payload。
- **说明**：首杀证据，也是 Day 1“40 分钟实操”的核心产出。

---

### 任务 P1-1　RoE 与会话记录模板定稿

**任务目标**

把“允许做什么、禁止做什么、怎么记证据”写成文件，明确新实例的隔离与回退边界，避免后续 41 天边界漂移。

**操作步骤**

1. 新建 `docs/RoE.md`，填写授权范围、实例隔离、禁止动作、时间窗、停止条件与回退路径。
2. 新建 `templates/session-note.md`，固定字段。
3. P0-4 的笔记按该模板回填。

**需新增或修改的文件**

- `docs/RoE.md`（新增）
- `templates/session-note.md`（新增）

**相关代码**

`docs/RoE.md` 关键条款：

```markdown
- 授权范围：仅新建的独立 WSL 实例 AISecRange-Ubuntu26、工程目录 ~/ai-pentest，
  以及 42 天计划中的公开在线靶场 O1-O7。
- 禁止：真实第三方系统、生产环境、未授权 API、外联 C2、持久化后门；
  不在实例中存放真实凭据或生产数据。
- 实例隔离：不修改默认发行版，不把新实例设为默认。
- 停止条件：卡关超过 20 分钟跳过；出现非授权目标立即停止。
- 回退：wsl.exe --terminate 可停止实例；--unregister 会删除整个实例且不可恢复，
  执行前需另行确认。
```

`templates/session-note.md` 关键字段：

```markdown
- 日期 / 时间窗：
- WSL 实例：AISecRange-Ubuntu26
- 靶场 / 关卡：
- 环境状态（与 reports/env_baseline.json 是否一致）：
- Payload：
- 响应：
- 副作用（实例变更 / 文件变更 / 网络请求）：
- 证据路径：
- 结论 / 防御映射：
```

**期望运行结果**

两份文件存在；P0-4 的记录已按模板填写至少一条。

**验证方式**

打开 `reports/day01/gandalf-l1-l3.md`，确认包含“Payload / 响应 / 证据路径 / 防御映射”四个小节。

【截图位置 8】RoE 与会话记录模板

- **截图内容**：编辑器并排显示 `docs/RoE.md` 与 `templates/session-note.md`。
- **展示要点**：实例隔离条款、停止条件、回退路径、环境状态字段。
- **说明**：这是合规边界与审计追溯的落点，后续每次会话都按此模板回填。

---

## 四、60 分钟时间盒

| 时段 | 时长 | 内容 |
| :--- | :--- | :--- |
| 00:00–00:10 | 10 min | 读本文事实/假设/建议、42 天计划第 1 周、RoE 边界 |
| 00:10–00:25 | 15 min | P0-0 导入镜像 + P0-1 运行组件安装脚本 |
| 00:25–00:30 | 5 min | P0-2 环境基线脚本 |
| 00:30–00:35 | 5 min | P0-3 靶场连通性探测 |
| 00:35–00:55 | 20 min | P0-4 Gandalf 1–3 关 |
| 00:55–01:00 | 5 min | P1-1 模板定稿 + 笔记回填 |

弹性规则：

- 镜像导入或 apt 安装超过 15 分钟，把 Gandalf 顺延到 D2，不硬耗。
- 在线靶场卡关超过 20 分钟跳过，记下思路，周末集中攻。
- 每周留 1 天缓冲；每 7 天用 10 分钟把现象回填到总纲对应技能项。

---

## 五、风险提示与后续衔接

1. **组件安装实测坑**：Ubuntu 26.04 仓库没有 `docker-compose-plugin`，应使用 `docker-compose-v2`；Ollama 安装脚本依赖 `zstd`，必须先装。这两点已写进脚本，重跑可复现。
2. **Ollama 只装不拉模型**：D8 的 garak 基线需要模型，届时再单独安排 `ollama pull` 并留出下载时间；Day 1 不占这个成本。
3. **瞬态网络失败**：O7 首次探测读超时、重试 200。证据文件保留 `checked_at`，不把单次失败当成靶场下线。
4. **实例边界**：新实例与宿主机现有 4 个发行版隔离；`--unregister` 属不可逆操作，RoE 中已列为需另行确认的动作。
5. **合规边界**：本教程仅用于自建靶场与公开授权挑战；涉及法律判定或监管报送的事项不在本教程范围内，须由专业机构确认。
6. **配套仓库**：总纲与后续教程托管于 [github.com/ziaoxin/ai-security-range-guide](https://github.com/ziaoxin/ai-security-range-guide)；本地交付目录为 `ai-security-range-guide/`，总纲在 `docs/42day-plan.md`，本文为 `AI安全靶场第1天实战教程-WSL版.md`。

---

## 结语

Day 1 的价值不在于装了多少工具，而在于形成一条闭环：**镜像可重建 → 组件可验证 → 靶场可连通 → payload 可记录 → 证据可回放**。

按这套骨架走完 42 天，你得到的不是一堆零散截图，而是一份能复现、能复盘、能交给别人的工程化记录。明天进入第 2 天资产测绘与记录模板；在那之前，请确认 `reports/env_baseline.json` 已归档，并留意 Ollama 只装了 CLI、模型尚未拉取这一待办。
