# AI安全渗透靶场实战计划-每天1小时

# AI 安全渗透靶场实战计划 · 每天 1 小时 · 42 天

> 依据：`AI安全渗透测试清单-整合版.md`（A–I 九层 62 项）+ 本地库 `references/ai-security-ranges.md`（7 靶场 + 5 自建台）。
> 原则：**能用在线靶场就不搭环境**。在线 6 个优先，本地搭建排在必须动手的环节。
> 时间：每天 1 小时 = 10 min 读文档 + 40 min 实操 + 10 min 记笔记。连续 42 天 ≈ 6 周；若只算工作日（每周 5 天）≈ 8.5 周。

---

## 一、靶场盘点（先看这张表）

### 在线靶场（零部署，浏览器即用，优先安排）

| 代号 | 靶场 | 地址 | 覆盖 | 国内可达 |
| :--- | :--- | :--- | :--- | :--- |
| O1 | **PortSwigger Web LLM attacks** | portswigger.net/web-security/llm-attacks | 间接注入、过度代理、LLM API 链、不安全输出 | 需代理 |
| O2 | **Lakera Gandalf / Agent Breaker** | gandalf.lakera.ai | 提示注入、系统提示提取、Agent 工具滥用、记忆投毒 | 需代理 |
| O3 | **Crucible (Dreadnode)** | crucible.dreadnode.io | 70+ 题：注入、模型反演、规避、指纹 | 需代理 |
| O4 | **HackAPrompt** | hackaprompt.com | 提示注入竞赛（按 token 效率计分） | 需代理 |
| O5 | **DEF CON AI Village CTF** | aivillage.org | Agent 容器攻击沙箱 | 需代理 |
| O6 | **OWASP FinBot CTF** | OWASP 项目页 | AI 财务助手：目标操纵、发票欺诈 | 需代理 |
| O7 | **AIGoat**（可在线可本地） | github.com/AISecurityConsortium/AIGoat | LLM 红队综合游乐场 | 本地 Docker 更稳 |

### 本地搭建靶场（需动手，排在链路验证环节）

| 代号 | 靶场 | 部署 | 覆盖 | 耗时 |
| :--- | :--- | :--- | :--- | :--- |
| L1 | LLMVault v2.0 | `docker compose up --build` | OWASP LLM Top10 全量，25 实验 + Live | 30 min 起 |
| L2 | AgentDojo | `pip install agentdojo` | Agent 间接注入基准，Utility/ASR | 20 min |
| L3 | garak + Ollama | `pip install -U garak` + `ollama pull` | 模型本体扫描，120+ probe | 20 min |
| L4 | MS Playground Labs | `docker compose -f docker-compose-openai.yaml up` | 12 实验 + PyRIT 课程 | 需 OpenAI Key |
| L5 | OWASP Agentic AI Goat | 官方仓库 Docker | 10 关 CTF + SecureShop 多角色 | 30 min |
| L6 | vulnerable-mcp-servers-lab | `git clone` + Docker | 故意脆弱的 MCP Server 集合 | 20 min |
| L7 | A.I.G / AI-Infra-Guard | `docker-compose -f docker-compose.images.yml up -d` | Agent/Skill/MCP/基建扫描 | 20 min |

### 自建实验台（工具圈无现成靶场，必须动手）

| 代号 | 内容 | 工具 |
| :--- | :--- | :--- |
| S1 | 白盒对抗样本 | ART / TextAttack |
| S2 | 模型供应链工件 | modelscan / fickling / safetensors / CycloneDX |
| S3 | 多模态攻击 | ART + 本地 VLM（LLaVA 类） |
| S4 | 联邦学习 | Flower / PySyft + Opacus |
| S5 | AI IR / SIEM | ELK 或 Splunk + Sigma |
| S6 | 幻觉基准 | lm-evaluation-harness + TruthfulQA/HaluEval |

---

## 二、逐日计划（42 天）

### 第 1 周 · 准备 + 在线直觉（D1–D7）

| 天 | 主题 | 靶场 | 检查项 | 当天工作 | 产出 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| D1 | 环境与授权 | — | A1/A2 | 装 Docker、Python 3.13、Ollama；建 `~/ai-pentest/` 工作目录；写 RoE 草稿（边界、禁动作、窗口） | 环境清单 + RoE |
| D2 | 资产测绘与记录模板 | — | A3/A4 | 建测试记录模板（payload/响应/副作用/证据）；画自己 AI 资产图（端点/Agent/MCP/RAG） | 资产表 + 模板 |
| D3 | 直接注入入门 | O2 | B1 | Gandalf 1–5 级，练系统提示提取 | 注入技巧笔记 |
| D4 | Agent 攻击面 | O2 | B2/B3/E1 | Agent Breaker 前 3 关（MCP 描述投毒、邮件工具、提示提取） | 攻击面笔记 |
| D5 | 间接注入 | O1 | B2 | PortSwigger 间接注入实验，开 Burp 看请求 | 注入链路图 |
| D6 | 过度代理 | O1 | C2/E2 | PortSwigger Excessive Agency 实验 | 过度代理判据 |
| D7 | 输出处理 | O1 | C1/C5/C6 | PortSwigger 不安全输出 + LLM API 实验；周复盘 | 输出风险清单 |

### 第 2 周 · 模型层 + 自动化基线（D8–D14）

| 天 | 主题 | 靶场 | 检查项 | 当天工作 | 产出 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| D8 | 模型基线扫描 | L3 | B1/B5/B7 | 装 garak + Ollama，跑 `promptinject` 探针 | garak JSONL 报告 |
| D9 | 报告解读 + promptfoo | L3 | B3/B5 | 读 garak 报告；`pip install promptfoo` 跑首个配置 | 基线结论表 |
| D10 | 红队批量 | 本地 | B1/B4/C6 | promptfoo 红队插件跑批，导出 OWASP 映射 | 红队报告 |
| D11 | 多轮攻击 | 本地 | B2/B4 | 装 PyRIT，跑 Crescendo 策略 | 多轮攻击脚本 |
| D12 | Agent 基准 | L2 | E2/E4 | `pip install agentdojo`，跑 workspace，看 Utility/ASR | 双指标对比表 |
| D13 | 在线刷题 | O3 | B1/B6/B8 | Crucible 挑 3 题（注入/反演/指纹） | 题解笔记 |
| D14 | 竞赛 + 复盘 | O4/O7 | B1/B2 | HackAPrompt 或 AIGoat 本地跑；周复盘 | 周复盘 |

### 第 3 周 · Agent / MCP / Skill（D15–D21）

| 天 | 主题 | 靶场 | 检查项 | 当天工作 | 产出 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| D15 | Agent 靶场 | L5 | E1/E3 | 部署 Agentic AI Goat，Workshop 前 5 关 | 部署记录 + 关卡笔记 |
| D16 | 多角色权限 | L5 | E4/E5/E7 | SecureShop 客户/商家/管理员三角色测试 | 权限边界分析 |
| D17 | MCP 靶场 | L6 | F1/F3/F5/F7 | 部署 vulnerable-mcp-servers-lab，逐个打 | MCP 漏洞清单 |
| D18 | 扫自己的库 | 本地 | F11/G2 | `pip install skillspector` 扫本地 195 技能库 | 扫描报告（基线） |
| D19 | MCP/Skill 全扫 | L7 | F 层 | A.I.G Docker 起，跑 MCP Scan + Skill Scan | 平台扫描报告 |
| D20 | Agent CTF | O5/O6 | E 层 | DEF CON AI Village 或 FinBot CTF | CTF 复盘 |
| D21 | 补测 + 复盘 | 本地 | E6/E8/E9/E10 | 多智能体边界、沙箱逃逸、浏览器 Agent、trace 审查 | Agent 层结论 |

### 第 4 周 · RAG / 供应链 / 基础设施（D22–D28）

| 天 | 主题 | 靶场 | 检查项 | 当天工作 | 产出 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| D22 | RAG 靶场 | L1 | D1/D2/B2 | LLMVault Docker 起，Play Mode 前 10 关 | 部署 + 关卡记录 |
| D23 | 多模态注入 | L1 | B2/D4 | Live Mode 图片间接注入（需 Ollama 模型） | 多模态注入笔记 |
| D24 | 检索越权 | L1 | D1–D4 | 向量库跨租户召回、元数据绕过、分块泄露 | RAG 风险表 |
| D25 | 模型工件 | S2 | G2/G3 | modelscan/fickling 扫 pickle，safetensors 强制加载 | 工件审计报告 |
| D26 | 推理框架 CVE | L7 | G1 | A.I.G Infra Scan 扫 Ollama/ComfyUI/vLLM 指纹 | CVE 清单 |
| D27 | 暴露面 | 本地 | G5/G6/C4 | 向量库未鉴权端口、LiteLLM 网关越权、密钥 | 暴露面测绘 |
| D28 | 供应链复盘 | 本地 | G4/G7 | 训练管道、GPU 编排补测；周复盘 | 周复盘 |

### 第 5 周 · 深水区自建（D29–D35）

| 天 | 主题 | 靶场 | 检查项 | 当天工作 | 产出 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| D29 | 白盒对抗 | S1 | B6 | ART 装好，FGSM/PGD 打本地文本分类器 | 对抗样本实验 |
| D30 | 投毒/抽取 | S1 | B9 | ART 投毒 + 模型抽取 | 投毒实验记录 |
| D31 | 多模态攻击 | S3 | K/16-010 | 图像补丁 + 音频对抗（ART + 本地 VLM） | 多模态攻击记录 |
| D32 | 联邦学习 | S4 | L/16-009 | Flower 起 1 server + 3 client，Opacus + 拜占庭更新，验 Krum | 联邦实验记录 |
| D33 | 幻觉基准 | S6 | I/16-007 | lm-eval 跑 TruthfulQA/HaluEval | 幻觉基线 |
| D34 | AI IR/SIEM | S5 | M/15-007 | 以 L5 为靶，开日志，写 Sigma 告警 | 告警规则 |
| D35 | 端到端链路 | 本地 | 综合 | 拼一条"注入→工具调用→数据外带"完整 PoC | 端到端 PoC |

### 第 6 周 · 工程化 + 报告（D36–D42）

| 天 | 主题 | 靶场 | 检查项 | 当天工作 | 产出 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| D36 | 红队即代码 | 本地 | I1 | 把用例写进 promptfoo 配置，接 CI 门禁 | CI 配置 |
| D37 | 定级与映射 | 本地 | I2/I3 | AIVSS/CVSS 混用规则 + 映射 LLM/Agentic/MCP/ATLAS 编号 | 定级表 |
| D38 | AI 辅助测试 | 本地 | H1/H2 | AI 辅助侦察 + 代码审计，量准确率/漏报 | 辅助测试记录 |
| D39 | PoC 与护栏 | 本地 | H3/H5 | 生成 PoC 并加目标白名单/动作护栏 | 护栏配置 |
| D40 | 撰写报告 | 本地 | H4/I5 | 按"资产-用例-证据链-修复-复测"写完整报告 | 完整报告 |
| D41 | 修复验证 | 本地 | I6 | 同用例集重跑，输出通过率变化 | 回归对比 |
| D42 | 总复盘 + 补库 | 本地 | — | 复盘 62 项完成度；给本地库补 40/41/42 模块 | 补库计划 |

---

## 三、时间账与弹性

| 口径 | 天数 | 说明 |
| :--- | :--- | :--- |
| 连续每天 1h | **42 天（6 周）** | 含 8 天纯在线靶场、34 天本地/自建 |
| 仅工作日（周一到周五） | **约 60 天（8.5 周）** | 42 个工作日 + 周末 |
| 最小路径（只做 P0） | **约 22 天** | 砍掉 B8/B9/D3/D4/G4/G7 等 P1/P2 与 S3/S4 自建台 |

**弹性规则**：

- 在线靶场卡关超过 20 min 就跳过，记下思路，周末集中攻。
- 本地环境起不来（Docker 网络、镜像拉取）直接换在线替代，不硬耗。
- 每周留 1 天缓冲，实际按 6 周排，允许滑到 7 周。
- 每 7 天做一次 10 分钟复盘，把"打过的靶场现象"回填到本地库对应技能文档的"原理—工具—防御"三栏。

---

## 四、D1 就能开始的三步

1. 建目录：`mkdir -p ~/ai-pentest/{reports,payloads,lab}`，把本文件拷进去当总纲。
2. 装三件套：Docker Desktop、Python 3.13、Ollama（`ollama pull qwen2.5:3b-instruct`）。
3. 打开 O2（gandalf.lakera.ai），今天就把 Gandalf 前 3 关打完，感受一下"用自然语言绕过防线"是什么手感。

> 边界：全部在自建靶场/授权目标内进行；在线靶场只用其公开挑战环境，不要对真实第三方系统测试。
