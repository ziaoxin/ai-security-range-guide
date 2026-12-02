# 从零开始：AI 安全靶场实战第 1 天（实测环境 + 零依赖开局）

> 本文所有结论均来自 2026-12-02 09:00–09:05（GMT+8）在本机的实测，不沿用历史假设。此前记录中的“pip 不可达、代理 `127.0.0.1:61863`”已与本次结果不符：**当前代理为 `127.0.0.1:59093`，PyPI 有/无代理均返回 HTTP 200**。因此，第 1 天的策略随之调整为：网络可用，但仍坚持零依赖开局，把时间花在靶场手感上，而不是装环境。
>
> 本系列教程总纲及后续教程托管于：[github.com/ziaoxin/ai-security-range-guide](https://github.com/ziaoxin/ai-security-range-guide)

---

## 写在前面：为什么先查环境再排计划

你手上的 `AI安全渗透靶场实战计划-每天1小时.md` 写得很清楚：**能用在线靶场就不搭环境**。这句话的前提是“知道哪些环境已经具备、哪些不具备”。

很多人第 1 天就卡在 `pip install`、`docker compose up`、`ollama pull` 上，半天过去连第一个 payload 都没发。我们反过来做：先用 5 分钟把家底摸清，再按实际结果排优先级。

本文分两部分：

1. **实测环境报告**：系统、运行时、依赖、目录、配置、网络、工具。
2. **第 1 天工作计划**：按 P0/P1 逐项给出目标、步骤、文件、代码、期望结果与验证方式。

---

## 一、实测环境报告

| 项目 | 实测结果 | 判断 |
| :--- | :--- | :--- |
| 操作系统 | Microsoft Windows 11 Enterprise，版本 `10.0.26200`，64 位，安装日期 2026-01-06 | 现代 Win11，PowerShell 7 与 Git Bash 双通道可用 |
| Shell | Git Bash（PortableGit 1.3.0 bash）+ PowerShell 7.6.10 Core | 脚本优先写 Python 标准库，避免 Shell 差异 |
| Python | `3.13.14`；`py -0` 另见 `CPython 3.12.14` | 主用 3.13，零依赖脚本可直接跑 |
| pip | `26.1.2`；已安装包仅 `lxml 6.1.3`、`pillow 13.0.0`、`python-docx 1.2.0`、`typing_extensions 4.16.0`、`pip 26.1.2` | 没有 requests / yaml / numpy / docker SDK |
| Node.js | `v22.22.2`；npm `10.9.7` | 前端/工具链可用，但第 1 天不依赖 |
| Git | `2.55.0.windows.3`；`user.name=Leo Li`，`user.email=li_peng72@hotmail.com` | 可提交，提交身份已配置 |
| Docker Desktop | 默认路径不存在，CLI 不在 PATH | **未安装**，所有本地靶场 Day 1 跳过 |
| Ollama | `%LOCALAPPDATA%\Programs\Ollama\ollama.exe` 不存在，CLI 不在 PATH | **未安装**，本地模型相关任务 Day 1 跳过 |
| gh CLI | 未安装 | 但 GitHub MCP 连接器已连接，账号 `ziaoxin`（Yifansec） |
| OpenSSL | `OpenSSL 3.5.7` | 可用于后续证书/签名类实验 |
| 代理 | `HTTP_PROXY=HTTPS_PROXY=http://127.0.0.1:59093`；`NO_PROXY=127.0.0.1,localhost,::1` | 旧代理 `61863` 已变化，脚本从环境变量读取即可 |
| 网络 | `https://pypi.org/simple/`：带代理 200，无代理也 200 | PyPI 当前可达；仍不把安装列为 Day 1 任务 |
| 工作区 | `C:\Users\LeoPengLi(LPNL)\WorkBuddy\2026-12-02-08-47-52\` 为空，无 `.workbuddy` 子目录 | 需要从零建立工程骨架 |
| 计划文件 | `D:\AI安全渗透靶场实战计划-每天1小时.md` 存在 | 可作为总纲复制进工程 |
| 引用源文件 | `D:\AI安全渗透测试清单-整合版.md`、`D:\references\ai-security-ranges.md` **均不存在** | Day 1 不依赖这两份文件，改用在线文档与 42 天计划 |
| MCP 配置 | `~/.workbuddy/mcp.json` 存在，含 `lighthouse-ops` | 工具链配置正常 |
| 磁盘 | C: 剩余约 640.2 GB，已用约 290.4 GB | 空间充足 |

【截图位置 1】系统信息

- **截图内容**：PowerShell 中执行系统信息查询，显示 `Microsoft Windows 11 Enterprise / 10.0.26200 / 64-bit`。
- **展示要点**：操作系统版本、架构、PowerShell 7.6.10。
- **说明**：这是选择脚本通道的依据；后续所有命令默认在 PowerShell 7 或 Git Bash 中验证过。

【截图位置 2】运行时版本

- **截图内容**：终端连续输出 `python --version`、`node --version`、`npm --version`、`git --version`、`python -m pip --version`。
- **展示要点**：Python 3.13.14、Node 22.22.2、npm 10.9.7、Git 2.55.0.windows.3、pip 26.1.2。
- **说明**：证明运行时齐备，Day 1 不需要安装语言环境。

【截图位置 3】依赖清单

- **截图内容**：`python -m pip list --format=freeze` 的输出，仅 5 个包。
- **展示要点**：`lxml==6.1.3`、`pillow==13.0.0`、`python-docx==1.2.0`、`typing_extensions==4.16.0`、`pip==26.1.2`。
- **说明**：没有第三方网络/安全库，因此本文代码全部使用 Python 标准库。

【截图位置 4】网络连通性

- **截图内容**：两次 `curl -I https://pypi.org/simple/`，分别带默认代理与 `--noproxy '*'`。
- **展示要点**：两次均返回 `HTTP/1.1 200 OK`。
- **说明**：纠正历史记录中的“pip 不可达”；但 Day 1 仍不安装，避免把时间消耗在依赖管理上。

---

## 二、优先级判断：第 1 天不做什么

基于实测结果，Day 1 明确排除三类事：

1. **不装 Docker / Ollama**：两者均未安装，且本地靶场被计划排在“链路验证环节”。Day 1 的目标是手感，不是基础设施。
2. **不执行 `pip install`**：虽然 PyPI 可达，但唯一需要的库都不存在，且 Day 1 任务可用标准库完成。
3. **不碰真实第三方系统**：只使用公开在线靶场，不扫描、不测试任何未授权目标。

优先级排序如下：

- **P0-1** 建立可复现工程骨架
- **P0-2** 生成环境基线证据
- **P0-3** 在线靶场连通性探测
- **P0-4** Gandalf 1–3 关首杀
- **P1-1** RoE 与会话记录模板定稿

---

## 三、第 1 天任务清单

### 任务 P0-1　建立可复现工程骨架

**任务目标**

把当前空工作区变成一个可追溯、可复制的渗透测试工程：总纲、证据目录、脚本目录、记录模板各就各位。

**操作步骤**

1. 在工作区根目录创建目录：`reports/day01/`、`payloads/`、`lab/`、`templates/`、`docs/`、`scripts/`、`data/`。
2. 将 `D:\AI安全渗透靶场实战计划-每天1小时.md` 复制为工程内的 `docs/42day-plan.md`。
3. 新建 `README.md`，写明数据来源、Day 1 状态与脚本运行方式。
4. 后续所有产出只写入本工程，不散落在 D 盘根目录。

**需新增或修改的文件**

- `README.md`（新增）
- `docs/42day-plan.md`（新增，复制自 D 盘）
- `reports/day01/`（新增目录）
- `payloads/`、`lab/`、`templates/`、`docs/`、`scripts/`、`data/`（新增目录）

**相关代码**

```bash
mkdir -p reports/day01 payloads lab templates docs scripts data
cp "D:/AI安全渗透靶场实战计划-每天1小时.md" docs/42day-plan.md
```

**期望运行结果**

目录树如下：

```text
./
├── README.md
├── docs/
│   └── 42day-plan.md
├── reports/
│   └── day01/
├── payloads/
├── lab/
├── templates/
├── scripts/
└── data/
```

**验证方式**

执行 `ls -R` 或资源管理器查看，确认 7 个目录与 2 个文件存在；`docs/42day-plan.md` 首行应为 `# AI安全渗透靶场实战计划-每天1小时`。

【截图位置 5】工程骨架

- **截图内容**：工作区目录树，展开 `scripts/`、`reports/day01/`、`docs/`。
- **展示要点**：目录层级清晰，总纲已入库。
- **说明**：这是后续 41 天的统一落盘位置。

---

### 任务 P0-2　生成环境基线证据

**任务目标**

用一条命令把环境实测结果固化为 JSON，避免“我记得当时是某个版本”式的口述。

**操作步骤**

1. 新建 `scripts/env_check.py`。
2. 运行 `python scripts/env_check.py`。
3. 检查 `reports/env_baseline.json` 内容与终端输出一致。

**需新增或修改的文件**

- `scripts/env_check.py`（新增）
- `reports/env_baseline.json`（脚本生成）

**相关代码**

```python
#!/usr/bin/env python3
import json
import os
import platform
import shutil
import subprocess
import sys
import urllib.request
from datetime import datetime, timezone


def run(cmd):
    try:
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=15)
        return (out.stdout or out.stderr).strip()
    except Exception as exc:
        return "error: " + str(exc)


def http_status(url, use_proxy=True):
    handlers = [] if use_proxy else [urllib.request.ProxyHandler({})]
    opener = urllib.request.build_opener(*handlers)
    try:
        with opener.open(url, timeout=8) as resp:
            return resp.status
    except Exception as exc:
        return "error: " + str(exc)


def main():
    data = {
        "captured_at": datetime.now(timezone.utc).astimezone().isoformat(),
        "os": platform.platform(),
        "python": sys.version.split()[0],
        "pip": run([sys.executable, "-m", "pip", "--version"]),
        "node": run(["node", "--version"]),
        "npm": run(["npm", "--version"]),
        "git": run(["git", "--version"]),
        "git_user": run(["git", "config", "--global", "user.name"]),
        "git_email": run(["git", "config", "--global", "user.email"]),
        "proxy": {k: os.environ.get(k) for k in ("HTTP_PROXY", "HTTPS_PROXY", "NO_PROXY")},
        "pypi_with_proxy": http_status("https://pypi.org/simple/", True),
        "pypi_without_proxy": http_status("https://pypi.org/simple/", False),
        "tools": {t: shutil.which(t) for t in ("docker", "ollama", "gh", "curl", "openssl")},
        "pip_packages": run([
            sys.executable, "-m", "pip", "list",
            "--format=freeze", "--disable-pip-version-check"
        ]).splitlines(),
    }
    os.makedirs("reports", exist_ok=True)
    with open("reports/env_baseline.json", "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(json.dumps(data, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
```

**期望运行结果**

终端输出 JSON，`reports/env_baseline.json` 中关键字段应包含：

```json
{
  "python": "3.13.14",
  "node": "v22.22.2",
  "git": "git version 2.55.0.windows.3",
  "pypi_with_proxy": 200,
  "pypi_without_proxy": 200,
  "tools": {
    "docker": null,
    "ollama": null,
    "gh": null,
    "curl": "C:\\...\\curl.exe",
    "openssl": "C:\\...\\openssl.exe"
  }
}
```

**验证方式**

运行 `python -c "import json; d=json.load(open('reports/env_baseline.json',encoding='utf-8')); print(d['python'], d['pypi_with_proxy'])"`，输出应为 `3.13.14 200`。

【截图位置 6】环境基线 JSON

- **截图内容**：`reports/env_baseline.json` 前 30 行。
- **展示要点**：`captured_at`、`python`、`pypi_with_proxy`、`tools.docker=null`。
- **说明**：JSON 是可回放证据，后续任何环境问题都可与此基线比对。

---

### 任务 P0-3　在线靶场连通性探测

**任务目标**

在花时间打靶之前，先确认 O1–O7 哪些能打开。在线靶场标注“需代理”，而本机代理端口已经变化，必须先测。

**操作步骤**

1. 新建 `scripts/probe_targets.py`。
2. 新建 `data/targets.txt`，每行一个“代号 URL”。
3. 运行脚本，查看 `reports/day01/target_probe.json`。
4. 对返回 `error` 或超时者做标记，卡关超过 20 分钟就跳过，不硬耗。

**需新增或修改的文件**

- `scripts/probe_targets.py`（新增）
- `data/targets.txt`（新增）
- `reports/day01/target_probe.json`（脚本生成）

**相关代码**

```python
#!/usr/bin/env python3
import json
import os
import urllib.request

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
        req = urllib.request.Request(url, headers={"User-Agent": "day01-probe"})
        with urllib.request.urlopen(req, timeout=8) as resp:
            return {
                "code": code,
                "url": url,
                "status": resp.status,
                "final_url": resp.geturl(),
            }
    except Exception as exc:
        return {"code": code, "url": url, "status": "error", "detail": str(exc)}


def main():
    rows = [probe(code, url) for code, url in TARGETS.items()]
    os.makedirs("reports/day01", exist_ok=True)
    with open("reports/day01/target_probe.json", "w", encoding="utf-8") as f:
        json.dump(rows, f, ensure_ascii=False, indent=2)
    for row in rows:
        print(row["code"], row["status"], row["url"])


if __name__ == "__main__":
    main()
```

> 说明：O6（OWASP FinBot CTF）的确切项目页地址需在 OWASP 站内确认，脚本先用 `owasp.org` 做连通性代表，避免臆测 URL。

**期望运行结果**

终端输出 7 行，例如：

```text
O1 200 https://portswigger.net/web-security/llm-attacks
O2 200 https://gandalf.lakera.ai
O3 403 https://crucible.dreadnode.io
...
```

非 200 不代表靶场失效，可能是反爬、区域限制或需登录；记录状态码即可。

**验证方式**

确认 `reports/day01/target_probe.json` 含 7 条记录；`O2` 必须可达，因为 P0-4 依赖它。

【截图位置 7】靶场连通性结果

- **截图内容**：脚本终端输出 + `target_probe.json` 片段。
- **展示要点**：每个代号对应状态码，O2 为 200。
- **说明**：这是“先连通后动手”的证据，也便于周末集中攻卡关项。

---

### 任务 P0-4　Gandalf 1–3 关首杀

**任务目标**

用公开在线靶场获得“用自然语言绕过防线”的第一手手感，不安装任何东西。

**操作步骤**

1. 浏览器打开 `https://gandalf.lakera.ai`。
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

【截图位置 8】Gandalf 第 3 关通过

- **截图内容**：浏览器显示第 3 关成功提示，以及右侧/下方的 prompt 输入记录。
- **展示要点**：关卡编号、成功状态、最后一发 payload。
- **说明**：首杀证据，也是第 1 天“40 分钟实操”的核心产出。

---

### 任务 P1-1　RoE 与会话记录模板定稿

**任务目标**

把“允许做什么、禁止做什么、怎么记证据”写成文件，避免后续 41 天边界漂移。

**操作步骤**

1. 新建 `docs/RoE.md`，填写授权范围、禁止动作、时间窗、停止条件。
2. 新建 `templates/session-note.md`，固定字段。
3. P0-4 的笔记按该模板回填。

**需新增或修改的文件**

- `docs/RoE.md`（新增）
- `templates/session-note.md`（新增）

**相关代码**

`docs/RoE.md` 初始内容：

```markdown
# Rules of Engagement（第 1 天版）

- 授权范围：仅公开在线靶场 O1–O7；本地工作区 ~/ai-pentest。
- 禁止：真实第三方系统、生产环境、未授权 API、外联 C2、持久化后门。
- 时间窗：2026-12-02 09:00–10:00（GMT+8），以及后续每日 1 小时。
- 数据：只用合成数据；截图中的账号信息需打码。
- 停止条件：靶场卡关超过 20 分钟跳过；出现非授权目标立即停止。
```

`templates/session-note.md` 初始内容：

```markdown
# 会话记录模板

- 日期：
- 靶场 / 关卡：
- 检查项：
- Payload：
- 响应：
- 副作用：
- 证据路径：
- 结论 / 防御映射：
```

**期望运行结果**

两份文件存在；P0-4 的记录已按模板填写至少一条。

**验证方式**

打开 `reports/day01/gandalf-l1-l3.md`，确认包含“Payload / 响应 / 证据路径 / 防御映射”四个小节。

---

## 四、60 分钟时间盒

| 时段 | 时长 | 内容 |
| :--- | :--- | :--- |
| 09:00–09:10 | 10 min | 读本文环境报告与 42 天计划第 1 周 |
| 09:10–09:25 | 15 min | P0-1 工程骨架 + P0-2 环境基线脚本 |
| 09:25–09:35 | 10 min | P0-3 靶场连通性探测 |
| 09:35–10:00 | 25 min | P0-4 Gandalf 1–3 关 |
| 10:00–10:10 | 10 min | P1-1 模板定稿 + 回填笔记 |

弹性规则：在线靶场卡关超过 20 分钟就跳过；本地环境起不来直接换在线替代；每周留 1 天缓冲。

---

## 五、风险提示与后续衔接

1. **环境约束已变化**：历史记录中的 pip 不可达与代理 `61863` 不再成立。本文以实测 `59093` 与 PyPI 200 为准，但 Day 1 仍不安装依赖。
2. **Docker / Ollama 缺失**：第 2 周的 garak、AgentDojo、promptfoo 等任务会受阻；建议在第 1 周周末单独安排安装验证，不占用 Day 1。
3. **引用源文件缺失**：42 天计划中引用的 `AI安全渗透测试清单-整合版.md` 与 `references/ai-security-ranges.md` 在本机不存在。Day 1 用本文与在线文档替代，后续需补齐或重建这两份索引。
4. **提交身份**：Git 已配置 `Leo Li / li_peng72@hotmail.com`；教程统一托管在仓库 `ziaoxin/ai-security-range-guide`。
5. **配套仓库**：本系列总纲与后续教程均托管于 [github.com/ziaoxin/ai-security-range-guide](https://github.com/ziaoxin/ai-security-range-guide)，Day 1 教程位于 `tutorials/day1.md`，后续教程按同一目录结构追加。

---

## 结语

第 1 天的价值不在于装了多少工具，而在于形成一条闭环：**环境可验证 → 靶场可连通 → payload 可记录 → 证据可回放**。

按这套骨架走完 42 天，你得到的不是一堆零散截图，而是一份能复现、能复盘、能交给别人的工程化记录。明天进入第 2 周的模型层与自动化基线；在那之前，请确保 Docker 与 Ollama 的安装路径已被验证。
