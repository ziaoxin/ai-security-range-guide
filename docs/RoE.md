# Rules of Engagement（WSL 版 · 第 1 天）

- **授权范围**：仅限新建的独立 WSL 实例 `AISecRange-Ubuntu26`（镜像 `C:\WSL\ubuntu-26.04-wsl-amd64.wsl`）、工程目录 `~/ai-pentest/`，以及 42 天计划中列出的公开在线靶场 O1–O7。
- **禁止动作**：不对真实第三方系统、生产环境、未授权 API 做任何测试；不做外联 C2、不植入持久化后门；不在 WSL 实例中存放真实凭据或生产数据。
- **实例隔离**：新实例与现有 `AIOps-Ubuntu-26.04`、`Ubuntu-26.04`、`Ubuntu-24.04`、`GTD4Teams-Deploy` 分离；不修改默认发行版，不把新实例设为默认。
- **时间窗**：每天 1 小时（10 min 读文档 + 40 min 实操 + 10 min 记笔记）；第 1 天按教程 60 分钟时间盒执行。
- **数据边界**：只用合成数据与靶场提供的测试账号；截图中的账号、令牌、个人路径必须打码。
- **网络边界**：在线靶场仅做连通性探测（GET/HEAD）与公开挑战交互；不扫描、不爆破、不批量爬取。
- **停止条件**：靶场卡关超过 20 分钟跳过并记录；出现非授权目标、数据外带迹象或实例异常网络行为立即停止。
- **审计留痕**：每次会话按 `templates/session-note.md` 记录；环境变化前后各留一份 `reports/env_baseline.json`；安装过程日志保留在 `reports/day01/provision.log`。
- **回退路径**：`wsl.exe --terminate AISecRange-Ubuntu26` 可停止实例；确认无需保留后可用 `wsl.exe --unregister AISecRange-Ubuntu26` 删除整个实例（不可恢复，执行前需另行确认）。
