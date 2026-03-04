# OpenClaw 一键部署方案（初学者版，Windows + macOS）

更新时间：2026-03-04（北京时间）

## 1. 这份文档适合谁

- 第一次接触 OpenClaw，需要最快跑通。
- 只想按步骤执行，不想先读大量背景资料。
- 需要同时支持 Windows 和 macOS。

## 2. OpenClaw 是什么？

OpenClaw 是一个开源的“个人 AI 助手网关 + 多端工具”项目。它的定位不是单一聊天网页，而是把你的 AI 助手接入你自己的设备、终端和消息渠道。

你日常可以用它做：

- 在本地启动个人 AI 网关，保持常驻。
- 通过命令行向助手发任务（如总结、计划、回复草稿）。
- 接入多渠道消息（例如 Telegram、Slack、Discord、WhatsApp 等，按需配置）。
- 使用自动化能力（如定时任务、Webhook、工具调用、技能）。

## 3. OpenClaw 是谁做的？

根据官方仓库与官方文档可核验信息：

- 项目仓库属于 `openclaw/openclaw` 组织。
- 官方文档 lore 中写明“Creator: Peter（Peter Steinberger）”。
- 贡献者列表里 `steipete`（Peter Steinberger）是主要贡献者之一并长期维护。

说明：官方 `package.json` 未直接写 author 字段，因此“由谁做出来”这里基于官方文档 + 仓库贡献记录的交叉判断。

## 4. OpenClaw 和豆包、千问有什么区别？

先给结论：

- OpenClaw 更像“你自己可控的个人 Agent 运行层（本地/自托管优先）”。
- 豆包、千问更像“云端现成 AI 产品/模型平台（开箱即用）”。

对比（初学者视角）：

| 对比项 | OpenClaw | 豆包 | 千问（阿里云千问 / 灵积 DashScope） |
|---|---|---|---|
| 形态 | 开源项目 + 本地网关 + CLI/多端 | 云端聊天产品（网页/App） | 云端模型与平台服务（MaaS/API） |
| 部署位置 | 你自己的机器（本地、WSL、Linux 等） | 平台托管 | 平台托管 |
| 可控性 | 高（可改配置、脚本、技能、路由） | 中（以平台能力为主） | 高于普通聊天产品（面向开发者 API），但仍是云平台主导 |
| 上手门槛 | 较高（需要安装与配置） | 最低 | 中（会用控制台/API 更佳） |
| 典型用户 | 想要“个人 Agent 基础设施”的开发者/进阶用户 | 普通用户 | 企业/开发者 |

## 5. 一键部署文件清单

本目录已提供：

- `docs/deploy/openclaw-install-macos.sh`
- `docs/deploy/openclaw-install-windows.ps1`
- `docs/deploy/openclaw-oneclick-deploy-guide.md`（本文）

---

## 6. macOS 一键部署教程

### 6.1 前置条件

- macOS 13+（建议）。
- 能访问外网。
- 终端可用（Terminal/iTerm2）。

### 6.2 执行脚本

```bash
cd /Users/qianzhang/Documents/03_work/06_yehu/02_项目/108_agent/src/agent/docs/deploy
chmod +x ./openclaw-install-macos.sh
./openclaw-install-macos.sh
```

可选参数：

```bash
# 干运行（只检查，不真正安装）
./openclaw-install-macos.sh --dry-run

# 使用 git 方式安装，并跳过 onboard
./openclaw-install-macos.sh --method git --no-onboard
```

### 6.3 安装后验证

```bash
openclaw --version
openclaw onboard --install-daemon
openclaw gateway status
openclaw dashboard
```

如果 `openclaw` 未找到，重开终端后重试。

---

## 7. Windows 一键部署教程（推荐 WSL2）

官方推荐 Windows 使用 WSL2（Ubuntu）。这是最稳妥路径。

### 7.1 前置条件

- Windows 10/11。
- PowerShell 5+。
- 建议管理员权限执行首次安装。

### 7.2 执行脚本（WSL 推荐模式）

```powershell
cd C:\Users\<你的用户名>\Documents\03_work\06_yehu\02_项目\108_agent\src\agent\docs\deploy
PowerShell -ExecutionPolicy Bypass -File .\openclaw-install-windows.ps1 -Mode WSL
```

如果你已安装的是 `Ubuntu-24.04`：

```powershell
PowerShell -ExecutionPolicy Bypass -File .\openclaw-install-windows.ps1 -Mode WSL -Distro Ubuntu-24.04
```

可选参数：

```powershell
# 干运行
PowerShell -ExecutionPolicy Bypass -File .\openclaw-install-windows.ps1 -Mode WSL -DryRun

# 使用 git 安装并跳过 onboard
PowerShell -ExecutionPolicy Bypass -File .\openclaw-install-windows.ps1 -Mode WSL -InstallMethod git -NoOnboard
```

### 7.3 不推荐但可用：Native 模式

```powershell
PowerShell -ExecutionPolicy Bypass -File .\openclaw-install-windows.ps1 -Mode Native
```

Native 模式可能遇到 PATH、Node、Git 问题，WSL2 更稳定。

### 7.4 安装后验证（在 WSL 内执行）

```bash
openclaw --version
openclaw onboard --install-daemon
openclaw gateway status
openclaw dashboard
```

---

## 8. 常见问题

### Q1：提示 Node 版本不够

OpenClaw 当前要求 Node 22+（官方文档/安装脚本）。更新 Node 后重试。

### Q2：Windows 报 `openclaw is not recognized`

通常是 PATH 未刷新。关闭并重开 PowerShell，或按提示把 npm 全局目录加入用户 PATH。

### Q3：为什么你这里推荐 WSL2？

因为官方文档明确把 Windows 的推荐路线放在 WSL2，工具链兼容性更好。

---

## 9. 已完成的验证

我已执行的验证（2026-03-04）：

- 核对官方安装入口可访问：`https://openclaw.ai/install.sh`、`https://openclaw.ai/install.ps1`（HTTP 200）。
- 核对官方安装文档与参数：`docs/install/installer.md`。
- 核对官方 Windows 推荐：`docs/platforms/windows.md`（WSL2 推荐）。
- 核对 macOS 脚本语法：`bash -n docs/deploy/openclaw-install-macos.sh`。
- 核对 macOS 脚本干运行路径：`./docs/deploy/openclaw-install-macos.sh --dry-run`（仅流程验证，不执行真实安装）。
- 当前环境无 `pwsh`，因此 Windows 脚本未做本机执行，仅做静态审阅。

---

## 10. 信息来源（可复查）

OpenClaw 官方：

- https://github.com/openclaw/openclaw
- https://api.github.com/repos/openclaw/openclaw
- https://api.github.com/repos/openclaw/openclaw/readme
- https://api.github.com/repos/openclaw/openclaw/contents/docs/install/installer.md
- https://api.github.com/repos/openclaw/openclaw/contents/docs/platforms/windows.md
- https://api.github.com/repos/openclaw/openclaw/contents/docs/start/getting-started.md
- https://api.github.com/repos/openclaw/openclaw/contents/docs/start/lore.md
- https://api.github.com/users/steipete

豆包/千问相关官方页面：

- https://www.doubao.com/chat/
- https://www.volcengine.com/docs/82379
- https://www.volcengine.com/docs/82379/1330310
- https://www.aliyun.com/product/tongyi
- https://dashscope.aliyun.com/

---

引用规范：`.spec/README.md`, `.spec/core/overview.md`, `.spec/ops/index.md`, `.spec/ops/docker-compose.md`
