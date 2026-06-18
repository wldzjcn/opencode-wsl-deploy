# OpenCode WSL 一键部署脚本

> 一份生产级的 OpenCode 在 WSL 环境的部署、配置、管理自动化方案

[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](CHANGELOG.md)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](#许可证)
[![Tested on](https://img.shields.io/badge/tested-Ubuntu%2024.04%20LTS-orange.svg)](#前置要求)
[![OpenCode](https://img.shields.io/badge/opencode-v1.17.7-purple.svg)](https://opencode.ai)

---

## 目录

- [1. 概述](#1-概述)
- [2. 核心特性](#2-核心特性)
- [3. 前置要求](#3-前置要求)
- [4. 快速开始](#4-快速开始)
- [5. 详细用法](#5-详细用法)
- [6. 典型场景](#6-典型场景)
- [7. 配置详解](#7-配置详解)
- [8. 部署后的目录结构](#8-部署后的目录结构)
- [9. 日常运维](#9-日常运维)
- [10. 故障排查 FAQ](#10-故障排查-faq)
- [11. 卸载与回滚](#11-卸载与回滚)
- [12. 自定义扩展](#12-自定义扩展)
- [13. 安全考虑](#13-安全考虑)
- [14. 与同类工具对比](#14-与同类工具对比)
- [15. 开发与测试](#15-开发与测试)
- [16. 版本历史](#16-版本历史)
- [17. 许可证](#17-许可证)
- [18. 相关链接](#18-相关链接)

---

## 1. 概述

**`setup-opencode-wsl.sh`** 是一份针对 WSL (Ubuntu 24.04 LTS) 环境的 OpenCode 一键部署脚本。它把零散的 8 个部署步骤（环境检查、依赖安装、配置文件写入、systemd 集成、systemd-env 转换、ufw 防火墙、冒烟测试、状态汇总）封装成一个**幂等、可参数化、可回滚**的命令。

### 1.1 项目组成

本项目包含：

- **`setup-opencode-wsl.sh`** - 核心部署脚本（本文件主角）
- **`docs/`** - 4 份标准开源文档（README/CHANGELOG/CONTRIBUTING/SECURITY）
- **`.github/`** - Issue 模板、PR 模板、3 个 CI 工作流
- **`tools/`** - 辅助工具脚本（见 [§1.2](#12-项目工具)）
- **`LICENSE`** - MIT 许可证

### 1.2 项目工具

[`tools/init-git-repo.sh`](tools/README.md) 是一键 Git 仓库初始化脚本，可独立使用：

```bash
# 在新项目目录里
bash tools/init-git-repo.sh -e you@example.com -r git@github.com:you/proj.git --push
```

详见 [tools/README.md](tools/README.md)。

### 解决什么问题

| 痛点 | 脚本如何解决 |
|---|---|
| 部署 OpenCode 要敲 10+ 条命令 | 一条命令搞定 |
| 重复执行会破坏现有配置 | 幂等设计 + 自动备份 |
| `bash -c` 模式下找不到 npm-global 工具 | 脚本开头自动 prepend PATH |
| systemd 不认 `export KEY=...` 格式 env | 自动从 `~/.env.secrets` 转换 |
| 团队成员配置不一致 | 参数化 + 可锁定 provider |
| 新机器复现成本高 | 一条命令从 0 到可用 ≤ 2 分钟 |
| 卸载时容易残留文件 | `--uninstall` 完整回滚 |

### 设计目标

- **零依赖**：只用 bash + Python 3 + 系统自带工具（curl / git / sudo），不强制要 jq / yq / ansible
- **幂等**：重复跑不破坏现有配置
- **可逆**：`--uninstall` 完整清理
- **可审计**：每步都有彩色日志、状态、退出码
- **可参数化**：端口、provider、LAN 全部可指定
- **WSL 友好**：处理 WSLg、Mirrored 网络、systemd、ufw 等 WSL 特有场景

---

## 2. 核心特性

| 维度 | 实现 |
|---|---|
| **一键部署** | 8 步完整流程，单命令搞定 |
| **幂等执行** | 重复运行不破坏配置（自动 `.bak.${TIMESTAMP}` 备份） |
| **PATH 自愈** | 脚本开头 prepend `~/.local/bin`、`~/.npm-global/bin`、`~/bin` |
| **多 Provider** | `deepseek` / `anthropic` / `openai` / `google` 可选启用 |
| **环境变量适配** | 自动从 `~/.env.secrets` 转换 systemd 兼容格式（去 `export`） |
| **systemd 集成** | 自动写入 service、安全加固（ProtectSystem/ReadWritePaths） |
| **systemd 健康** | `daemon-reload` + `enable` + `restart` + 状态检查 |
| **ufw 集成** | 自动启用、幂等放行 LAN 网段、保留 SSH |
| **LAN 自适应** | `auto` 模式从 `hostname -I` 推断 /24 |
| **冒烟测试** | 读默认 model 跑一次 `ping`，端到端验证 |
| **状态汇总** | 部署后打印服务地址、常用命令、卸载方式 |
| **完整卸载** | `--uninstall` 一键回滚（含交互确认） |
| **彩色输出** | 成功 ✓、警告 !、失败 ✗ 一目了然 |
| **零外部依赖** | 只依赖 bash + python3 + 系统自带工具 |
| **错误处理** | `set -euo pipefail` 严格模式 + 明确退出码 |
| **WSL 优化** | WSLg、Mirrored 网络、systemd 状态自检 |

---

## 3. 前置要求

### 系统要求

| 项目 | 要求 | 备注 |
|---|---|---|
| 操作系统 | **Ubuntu 24.04 LTS**（其他 Debian 系尽量兼容） | 推荐 WSL 2 |
| WSL | systemd 启用（`/etc/wsl.conf` 中 `systemd=true`） | 脚本会自检 |
| 权限 | 普通用户 + sudo 能力 | 不需要 root |
| 磁盘 | ≥ 500 MB 可用 | OpenCode + Node 依赖 |
| 内存 | ≥ 2 GB 可用 | 跑 server 约 200 MB |

### 工具要求（脚本会自动检查并安装缺失项）

- `bash` ≥ 4.0
- `python3` ≥ 3.6（仅用于 JSON 合并，无需 jq/yq）
- `curl` 或 `wget`
- `sudo`
- `systemctl`（systemd 环境）
- `ufw`（可选，缺失时跳过防火墙步骤）

### 必需的环境变量（按需设置）

| 变量 | 对应 Provider | 来源 |
|---|---|---|
| `DEEPSEEK_API_KEY` | deepseek | https://platform.deepseek.com |
| `ANTHROPIC_API_KEY` | anthropic | https://console.anthropic.com |
| `OPENAI_API_KEY` | openai | https://platform.openai.com |
| `GOOGLE_API_KEY` | google | https://aistudio.google.com |

> **只需要一个**就能完成部署，脚本会根据启用的 provider 列表 + 环境变量是否存在自动写入配置。

---

## 4. 快速开始

### 4.1 30 秒 TL;DR

```bash
# 1. 下载脚本
mkdir -p ~/bin && cd ~/bin
curl -fsSL https://your-mirror/setup-opencode-wsl.sh -o setup-opencode-wsl.sh
chmod +x setup-opencode-wsl.sh

# 2. 设置至少一个 API Key
export DEEPSEEK_API_KEY="sk-xxxxxxxxxxxx"

# 3. 一键部署
./setup-opencode-wsl.sh

# 4. 验证
opencode run --model deepseek/deepseek-chat "ping"
```

### 4.2 完整流程（首次部署）

```bash
# === 步骤 1: 准备 API Key ===
# 把 Key 写入 ~/.env.secrets (chmod 600)
cat >> ~/.env.secrets <<'EOF'

# === OpenCode Providers ===
export DEEPSEEK_API_KEY="sk-xxxxxxxxxxxx"
export ANTHROPIC_API_KEY="sk-ant-xxxxxxxxxxxx"   # 可选
export OPENAI_API_KEY="sk-xxxxxxxxxxxx"           # 可选
export GOOGLE_API_KEY="xxxxxxxxxxxx"              # 可选
EOF
chmod 600 ~/.env.secrets
source ~/.zshrc   # 立即生效

# === 步骤 2: 跑脚本 ===
./setup-opencode-wsl.sh
```

**预期输出**：

```
╭─────────────────────────────────────────────╮
│  OpenCode WSL 部署脚本 v1.0.0                  │
╰─────────────────────────────────────────────╯

  Providers:  deepseek
  Port:       4096
  LAN:        auto
  systemd:    yes
  firewall:   yes
  smoke test: yes

[*] 步骤 1/8: 环境前置检查
[✓] 基础工具齐全
[✓] systemd 运行中: running
[✓] opencode.ai 可达
[*] 步骤 2/8: 安装 OpenCode
[✓] opencode v1.17.7 安装成功
...
[✓] 全部完成 🎉
```

### 4.3 部署完成后

```bash
# 服务管理
sudo systemctl status opencode.service
sudo systemctl restart opencode.service
sudo journalctl -u opencode.service -f

# 单次执行
opencode run --model deepseek/deepseek-chat "解释这个错误"

# 启动 TUI（推荐在项目根目录）
cd ~/projects/my-app
opencode

# 局域网访问
# 浏览器/手机 App: http://192.168.1.7:4096
```

---

## 5. 详细用法

### 5.1 命令行参数

| 参数 | 长选项 | 默认值 | 说明 |
|---|---|---|---|
| `-p LIST` | `--providers LIST` | `deepseek` | 启用的 provider，逗号分隔。可选：`deepseek`、`anthropic`、`openai`、`google` |
| `-P PORT` | `--port PORT` | `4096` | server 监听端口 |
| `-l CIDR` | `--lan CIDR` | `auto` | 放行的 LAN 网段。`auto` 从 `hostname -I` 推断 /24 |
| | `--no-systemd` | 关闭 | 跳过 systemd 服务安装 |
| | `--no-firewall` | 关闭 | 跳过 ufw 防火墙配置 |
| | `--no-smoke` | 关闭 | 跳过冒烟测试 |
| | `--uninstall` | 关闭 | 卸载模式（清理一切） |
| `-y` | `--yes` | 关闭 | 非交互模式（保留以兼容） |
| `-v` | `--verbose` | 关闭 | 详细输出 |
| `-h` | `--help` | — | 显示帮助 |

### 5.2 环境变量

| 变量 | 必需 | 说明 |
|---|---|---|
| `DEEPSEEK_API_KEY` | 至少一个 | 启用 deepseek provider |
| `ANTHROPIC_API_KEY` | 至少一个 | 启用 anthropic provider |
| `OPENAI_API_KEY` | 至少一个 | 启用 openai provider |
| `GOOGLE_API_KEY` | 至少一个 | 启用 google provider |

> 环境变量可从当前 shell、`~/.env.secrets`、或 systemd 兼容的 `~/.config/opencode/systemd-env` 读取。

### 5.3 返回码

| 退出码 | 含义 |
|---|---|
| `0` | 全部步骤成功 |
| `1` | 通用错误（详见日志） |
| `2` | 参数错误 |
| `126` | 命令不可执行（权限问题） |
| `127` | 命令未找到 |

---

## 6. 典型场景

### 6.1 个人开发机（最常见）

```bash
# 默认：deepseek + 4096 + systemd + ufw + 冒烟测试
./setup-opencode-wsl.sh
```

### 6.2 团队标准化（锁定 provider）

```bash
# 团队统一用 Claude，写入项目 opencode.json
./setup-opencode-wsl.sh -p anthropic
```

把生成的 `opencode.json` 提交到 Git，所有成员跑同一份脚本得到相同配置。

### 6.3 多 provider 灵活切换

```bash
# 一次部署多个，按需切换
./setup-opencode-wsl.sh -p deepseek,anthropic,openai,google

# 切换默认模型
opencode --model anthropic/claude-sonnet-4-5
# 或在 TUI 里按 Ctrl+M
```

### 6.4 纯本地（不开服务、不开端口）

```bash
# 用于离线 / 临时场景
./setup-opencode-wsl.sh --no-systemd --no-firewall

# 用完即弃
opencode run "..."
```

### 6.5 自定义端口和 LAN

```bash
# 端口冲突时改端口
./setup-opencode-wsl.sh -P 8080

# 多网段 / VPN 场景
./setup-opencode-wsl.sh -l 10.0.0.0/8
```

### 6.6 CI/CD 中的代码审查

```bash
# 装到 CI runner 上, 不开服务
./setup-opencode-wsl.sh --no-systemd --no-firewall --no-smoke

# CI 脚本里直接调用
opencode run --model gpt-5 "审查这次 diff" --output review.md
```

### 6.7 跨机器复现（最有价值）

```bash
# 在新机器上
scp old-machine:~/bin/setup-opencode-wsl.sh ~/bin/
scp old-machine:~/.env.secrets ~/        # 同步 API Key
chmod 600 ~/.env.secrets
source ~/.zshrc

./setup-opencode-wsl.sh   # 2 分钟从 0 到可用
```

### 6.8 Docker 容器内使用

```dockerfile
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y curl python3 sudo
COPY setup-opencode-wsl.sh /usr/local/bin/
ENV DEEPSEEK_API_KEY=""
RUN /usr/local/bin/setup-opencode-wsl.sh --no-systemd --no-firewall
ENTRYPOINT ["opencode"]
```

```bash
docker build -t opencode-sandbox .
docker run -it --rm -e DEEPSEEK_API_KEY opencode-sandbox run "hello"
```

---

## 7. 配置详解

### 7.1 `~/.config/opencode/opencode.json`

OpenCode 的主配置文件，脚本会**幂等合并**以下字段：

```json
{
  "$schema": "https://opencode.ai/config.json",
  "model": "deepseek/deepseek-v4-pro",
  "autoupdate": "notify",
  "permission": {
    "read": "allow",
    "grep": "allow",
    "glob": "allow",
    "list": "allow",
    "edit": "ask",
    "bash": "ask",
    "webfetch": "allow"
  },
  "compaction": { "auto": true, "prune": true },
  "theme": "system",
  "watcher": {
    "ignore": [
      "**/node_modules/**", "**/dist/**", "**/build/**",
      "**/.next/**", "**/.nuxt/**", "**/.venv/**",
      "**/__pycache__/**", "**/target/**", "**/.git/**",
      "**/coverage/**", "**/.cache/**", "**/.parcel-cache/**",
      "**/.turbo/**", "**/.svelte-kit/**", "**/.angular/**"
    ]
  },
  "provider": {
    "deepseek": {
      "npm": "@ai-sdk/openai-compatible",
      "options": {
        "baseURL": "https://api.deepseek.com/v1",
        "apiKey": "{env:DEEPSEEK_API_KEY}",
        "setCacheKey": true
      }
    }
  }
}
```

**字段说明**：

| 字段 | 作用 | 脚本是否修改 |
|---|---|---|
| `$schema` | JSON Schema 验证 | ✅ 强制保留 |
| `model` | 默认模型 | ✅ 首次写入时设置 |
| `autoupdate` | 自动更新策略 | ✅ 设为 `notify` |
| `permission` | 工具调用权限策略 | ✅ 默认值（edit/bash = ask） |
| `compaction` | 上下文自动压缩 | ✅ `auto + prune` |
| `theme` | TUI 主题 | ✅ `system` |
| `watcher.ignore` | 文件监视忽略列表 | ✅ 15 项默认 |
| `provider` | LLM provider 配置 | ✅ 按 `-p` 参数和环境变量 |

> **幂等合并规则**：脚本只补缺，不覆盖已存在的字段。如需修改已部署的配置，请手动编辑 `opencode.json`，下次跑脚本会保留你的修改。

### 7.2 `~/.config/opencode/systemd-env`

systemd 兼容的环境变量文件（不含 `export` 前缀，chmod 600）：

```
DEEPSEEK_API_KEY=sk-xxxxxxxxxxxx
ANTHROPIC_API_KEY=sk-ant-xxxxxxxxxxxx
```

**生成规则**：
1. 优先从 `~/.env.secrets` 转换（`grep -v '^#' | sed 's/^export //'`）
2. 追加当前 shell 中的 OpenCode 相关 Key
3. 自动去重 + 跳过空行 + chmod 600

### 7.3 `/etc/systemd/system/opencode.service`

```ini
[Unit]
Description=OpenCode Server
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=wanglongde
Group=wanglongde
WorkingDirectory=/home/wanglongde
EnvironmentFile=/home/wanglongde/.config/opencode/systemd-env
ExecStart=/home/wanglongde/.npm-global/bin/opencode serve --hostname 0.0.0.0 --port 4096
Restart=on-failure
RestartSec=3
StandardOutput=journal
StandardError=journal

NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=read-only
ReadWritePaths=/home/wanglongde/.local/share/opencode /home/wanglongde/.config/opencode /home/wanglongde/.cache

[Install]
WantedBy=default.target
```

**安全加固**：
- `NoNewPrivileges`：禁止提权
- `PrivateTmp`：隔离 /tmp
- `ProtectSystem=strict`：文件系统只读
- `ProtectHome=read-only`：家目录只读
- `ReadWritePaths`：仅 3 个目录可写

### 7.4 ufw 规则

```
4096/tcp    ALLOW    192.168.1.0/24    # opencode-lan
```

**自动行为**：
- ufw 未启用时，自动启用（默认 deny 入站）
- 保留 SSH（22/tcp）放行
- 幂等放行（重复跑不重复添加规则）
- `--uninstall` 时同步删除

---

## 8. 部署后的目录结构

### 8.1 部署产物（用户在系统上的文件）

```
~/
├── .config/
│   └── opencode/
│       ├── opencode.json         # 主配置 (脚本写入)
│       ├── opencode.json.bak.*   # 备份 (脚本自动)
│       ├── systemd-env           # systemd env (chmod 600)
│       ├── systemd-env.bak.*     # 备份
│       ├── package.json          # plugin 依赖
│       └── node_modules/         # plugin 运行时
├── .local/
│   └── share/opencode/           # session / cache 数据
├── .npm-global/
│   └── bin/opencode              # 二进制
├── .env.secrets                  # 你的 API Key (chmod 600)
└── bin/
    ├── setup-opencode-wsl.sh     # 本脚本
    └── README.md                 # 本文档
└── /etc/systemd/system/
    └── opencode.service          # systemd 单元
```

### 8.2 本项目仓库结构

```
opencode-wsl-deploy/                      # 本仓库
├── setup-opencode-wsl.sh                  # 核心部署脚本
├── README.md                              # 本文档
├── CHANGELOG.md                           # 变更日志
├── CONTRIBUTING.md                        # 贡献指南
├── SECURITY.md                            # 安全政策
├── LICENSE                                # MIT 许可证
├── tools/                                 # 辅助工具
│   ├── init-git-repo.sh                   #   - 一键 Git 仓库初始化
│   └── README.md                          #   - 工具说明
└── .github/
    ├── ISSUE_TEMPLATE/                    # 4 个 Issue 表单
    ├── PULL_REQUEST_TEMPLATE.md            # PR 模板
    └── workflows/                         # 3 个 CI 工作流
        ├── ci.yml                         #   - 主 CI
        ├── release.yml                    #   - 自动发布
        └── wsl-test.yml                   #   - WSL 真实环境测试
```

---

## 9. 日常运维

### 9.1 服务管理

```bash
# 状态
sudo systemctl status opencode.service
sudo systemctl is-active opencode.service

# 启停
sudo systemctl start opencode.service
sudo systemctl stop opencode.service
sudo systemctl restart opencode.service

# 开机自启
sudo systemctl enable opencode.service
sudo systemctl disable opencode.service

# 日志
sudo journalctl -u opencode.service -f          # 实时
sudo journalctl -u opencode.service -n 100      # 最近 100 行
sudo journalctl -u opencode.service --since today
```

### 9.2 配置更新

```bash
# 切换默认模型
vim ~/.config/opencode/opencode.json
# 改 "model" 字段

# 增删 provider
# 1) 编辑 ~/.env.secrets 添加 Key
# 2) 重跑脚本: ./setup-opencode-wsl.sh -p deepseek,anthropic
# 3) 重启服务: sudo systemctl restart opencode.service
```

### 9.3 Session 管理

```bash
opencode session list              # 列出所有 session
opencode session show <id>         # 查看详情
opencode session continue <id>     # 续接
opencode session delete <id>       # 删除

# 导出/导入
opencode export <session-id> > session.json
opencode import session.json
```

### 9.4 Token 用量统计

```bash
opencode stats                     # 总用量
opencode stats --by-model          # 按模型分组
```

### 9.5 备份策略

**建议**：

```bash
# 1) 每日备份配置和 session（添加到 crontab）
cat > ~/bin/backup-opencode.sh <<'EOF'
#!/usr/bin/env bash
BACKUP_DIR=~/backups/opencode/$(date +%Y%m%d)
mkdir -p "$BACKUP_DIR"
tar -czf "$BACKUP_DIR/config.tar.gz" -C ~/.config/opencode .
tar -czf "$BACKUP_DIR/data.tar.gz" -C ~/.local/share/opencode .
find ~/backups/opencode -type d -mtime +30 -exec rm -rf {} +
EOF
chmod +x ~/bin/backup-opencode.sh

# 2) crontab -e 添加:
# 0 3 * * * ~/bin/backup-opencode.sh
```

---

## 10. 故障排查 FAQ

### Q1: `command -v opencode` 找不到

**症状**：脚本第 2 步误判"未安装"。

**根因**：`bash -c` 模式不加载 `.zshrc`/`.bashrc`。

**解法**：v1.0.0+ 脚本已自动 prepend PATH。如仍出现，手动执行：

```bash
export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:$HOME/bin:$PATH"
which opencode
```

### Q2: systemd service 启动失败：`status=1/FAILURE`

**症状**：`sudo systemctl status opencode.service` 显示 `active: activating (auto-restart)` 反复重启。

**排查**：

```bash
sudo journalctl -u opencode.service -n 30 --no-pager
```

**常见原因**：

| 错误信息 | 原因 | 解法 |
|---|---|---|
| `Unrecognized key: editor` | v1.17 schema 不接受此字段 | 脚本已自动移除 |
| `Ignoring invalid environment assignment 'export ...'` | env 文件用了 shell 格式 | 脚本已自动转换 |
| `Cannot find module 'bun'` | plugin 缺运行时 | `curl -fsSL https://bun.sh/install \| bash` |
| `EADDRINUSE :::4096` | 端口被占 | `-P <其他端口>` 重跑 |
| `OPENCODE_SERVER_PASSWORD is not set` | 警告，不影响运行 | 加密码：见 [安全考虑](#13-安全考虑) |

### Q3: `opencode run` 报 401 / 403 / Network

```bash
# 1) 确认 Key 已注入
env | grep -E "API_KEY" | sed 's/=.*/=***/'

# 2) 重新 source
source ~/.env.secrets
source ~/.zshrc

# 3) 测试裸调用
curl -fsS https://api.deepseek.com/v1/chat/completions \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-chat","messages":[{"role":"user","content":"hi"}],"max_tokens":16}' | head

# 4) 如果 service 模式也跑不通
sudo systemctl restart opencode.service
sudo journalctl -u opencode.service -n 20
```

### Q4: ufw 规则冲突 / 已有

**症状**：`跳过添加已经存在的规则` 是正常行为，**不报错**。

**如需重置**：

```bash
sudo ufw delete allow from 192.168.1.0/24 to any port 4096 proto tcp
./setup-opencode-wsl.sh   # 重新添加
```

### Q5: 重跑脚本会破坏配置吗？

**不会**。脚本所有操作都是幂等的：

- `opencode.json`：备份后合并（不覆盖已存在的字段）
- `systemd-env`：备份后转换
- `systemd service`：直接覆盖（service 文件是脚本生成的）
- `ufw 规则`：检查存在性后再添加

### Q6: 怎么从 deepseek 切换到 anthropic？

```bash
# 1) 添加 Key
echo 'export ANTHROPIC_API_KEY="sk-ant-..."' >> ~/.env.secrets
source ~/.zshrc

# 2) 重跑脚本启用 anthropic
./setup-opencode-wsl.sh -p deepseek,anthropic

# 3) 切换默认模型
vim ~/.config/opencode/opencode.json
# 改 "model": "anthropic/claude-sonnet-4-5"

# 4) 重启服务
sudo systemctl restart opencode.service
```

### Q7: 怎么在 WSL 中访问 OpenCode server？

**方法 A：浏览器** - 直接打开 `http://127.0.0.1:4096`

**方法 B：TUI attach** - `opencode attach http://127.0.0.1:4096`

**方法 C：手机 / 局域网设备** - `http://192.168.1.7:4096`（需 LAN 放行）

**方法 D：异地** - 推荐 Tailscale，零配置：

```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up
# 手机装 Tailscale App，用 100.x 地址访问
```

### Q8: 桌面端怎么装？

```bash
# WSLg 环境下
cd /tmp
curl -L -o opencode-desktop.deb \
  https://github.com/anomalyco/opencode/releases/latest/download/opencode-desktop-linux-x64.deb
sudo dpkg -i opencode-desktop.deb
sudo apt-get install -f -y
opencode-desktop &
```

### Q9: 内存占用太高？

**默认**：`opencode serve` 约 200 MB。

**调优**：

```bash
# 限制 systemd 内存
sudo systemctl edit opencode.service
# 添加:
# [Service]
# MemoryMax=512M

sudo systemctl daemon-reload
sudo systemctl restart opencode.service
```

### Q10: 怎么彻底重置（清空一切重装）？

```bash
# 1) 卸载
./setup-opencode-wsl.sh --uninstall

# 2) 手动删除残留
rm -rf ~/.config/opencode ~/.local/share/opencode

# 3) 重新部署
./setup-opencode-wsl.sh
```

---

## 11. 卸载与回滚

### 11.1 一键卸载

```bash
./setup-opencode-wsl.sh --uninstall
```

**交互式询问**（可跳过）：

```
[ ] 停 systemd 服务 (y/N)
[ ] 删 ufw 规则 (y/N)
[ ] 删除配置目录 ~/.config/opencode (y/N)
[ ] 删除数据目录 ~/.local/share/opencode (y/N)
[ ] 卸载 opencode 二进制 (y/N)
```

**完全卸载 + 一键通过**：

```bash
yes | ./setup-opencode-wsl.sh --uninstall
```

### 11.2 手动回滚（更可控）

```bash
# 1) 停服务
sudo systemctl stop opencode.service
sudo systemctl disable opencode.service
sudo rm /etc/systemd/system/opencode.service
sudo systemctl daemon-reload

# 2) 删防火墙规则
sudo ufw delete allow from 192.168.1.0/24 to any port 4096 proto tcp

# 3) 删配置和数据
rm -rf ~/.config/opencode
rm -rf ~/.local/share/opencode

# 4) 卸二进制
npm uninstall -g opencode-ai

# 5) 清 API Key（可选）
vim ~/.env.secrets   # 手动删 OpenCode 相关
```

---

## 12. 自定义扩展

### 12.1 新增 Provider

**场景**：脚本不支持某个 provider（如 Azure、自建中转）。

**解法**：

```bash
# 1) 跑一次默认部署
./setup-opencode-wsl.sh

# 2) 手动编辑 opencode.json 加 provider
vim ~/.config/opencode/opencode.json
```

```json
{
  "provider": {
    "my-proxy": {
      "npm": "@ai-sdk/openai-compatible",
      "options": {
        "baseURL": "https://my-proxy.com/v1",
        "apiKey": "{env:MY_PROXY_KEY}"
      },
      "models": {
        "gpt-5": {},
        "claude-sonnet-4-5": {}
      }
    }
  },
  "model": "my-proxy/gpt-5"
}
```

```bash
# 3) 添加 env
echo 'export MY_PROXY_KEY="sk-..."' >> ~/.env.secrets
source ~/.zshrc

# 4) 重启服务
sudo systemctl restart opencode.service
```

### 12.2 修改端口

```bash
# 方式 A：脚本参数（重装）
./setup-opencode-wsl.sh -P 8080

# 方式 B：手动改 service
sudo systemctl edit opencode.service
# 添加:
# [Service]
# ExecStart=
# ExecStart=/home/wanglongde/.npm-global/bin/opencode serve --hostname 0.0.0.0 --port 8080
sudo systemctl daemon-reload
sudo systemctl restart opencode.service
```

### 12.3 加 systemd 资源限制

```bash
sudo systemctl edit opencode.service
```

```ini
[Service]
# CPU 限制（50% 单核）
CPUQuota=50%

# 内存限制
MemoryMax=1G
MemoryHigh=768M

# 文件描述符
LimitNOFILE=524288

# 进程数
LimitNPROC=65535
```

```bash
sudo systemctl daemon-reload
sudo systemctl restart opencode.service
```

### 12.4 加 systemd timer 自动备份

参考文档配套的 `opencode-backup.service` + `opencode-backup.timer`：

```bash
# /etc/systemd/system/opencode-backup.service
[Unit]
Description=OpenCode daily backup

[Service]
Type=oneshot
User=wanglongde
ExecStart=/bin/bash -c '\
  mkdir -p ~/backups/opencode/$(date +\%Y\%m\%d) && \
  tar -czf ~/backups/opencode/$(date +\%Y\%m\%d)/sessions.tar.gz \
    -C ~/.local/share/opencode . && \
  find ~/backups/opencode -type d -mtime +30 -exec rm -rf {} +'
```

```bash
# /etc/systemd/system/opencode-backup.timer
[Unit]
Description=Daily OpenCode backup

[Timer]
OnCalendar=*-*-* 03:30:00
Persistent=true

[Install]
WantedBy=timers.target
```

```bash
sudo systemctl enable --now opencode-backup.timer
systemctl list-timers | grep opencode
```

---

## 13. 安全考虑

### 13.1 风险点

| 风险 | 严重度 | 默认防护 |
|---|---|---|
| OpenCode 任意执行 bash | 中 | `permission.bash = "ask"`（每次询问） |
| 服务暴露 LAN | 中 | ufw 默认 deny，仅放行 192.168.1.0/24 |
| API Key 泄露 | 高 | `chmod 600` + systemd-env 独立文件 |
| 文件系统破坏 | 低 | systemd `ProtectSystem=strict` + `ReadWritePaths` |
| 进程提权 | 低 | `NoNewPrivileges=true` |

### 13.2 加固建议

#### (1) 给 server 加密码

```bash
# 生成密码
PASSWORD=$(openssl rand -hex 16)
echo "OPENCODE_SERVER_PASSWORD=$PASSWORD" \
  >> ~/.config/opencode/systemd-env
chmod 600 ~/.config/opencode/systemd-env
sudo systemctl restart opencode.service

# 客户端访问时
opencode attach http://192.168.1.7:4096 --password "$PASSWORD"
```

#### (2) 严格限制 LAN

```bash
# 只放行自己的电脑（IP 自查）
sudo ufw delete allow from 192.168.1.0/24 to any port 4096 proto tcp
sudo ufw allow from 192.168.1.100 to any port 4096 proto tcp comment "opencode-my-laptop"
```

#### (3) 跑不可信代码用 Docker 沙箱

见 [Docker 集成示例](#docker-集成)（如需，告诉我，我加进来）。

#### (4) 定期轮换 API Key

```bash
# 1) 在 Provider 控制台生成新 Key
# 2) 替换
sed -i 's/old-key/new-key/' ~/.env.secrets
source ~/.zshrc
# 3) 重启
sudo systemctl restart opencode.service
# 4) 验证
opencode run --model deepseek/deepseek-chat "ping"
```

#### (5) 启用自动安全更新

```bash
sudo apt install -y unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
```

---

## 14. 与同类工具对比

| 维度 | 本脚本 | 手动部署 | Ansible | Docker |
|---|---|---|---|---|
| 学习曲线 | 零 | 高 | 中 | 中 |
| 单机部署 | ✅ 30 秒 | ⏱️ 10+ 分钟 | ⏱️ 5+ 分钟 | ⏱️ 2 分钟 |
| 多机一致 | ⚠️ 需 scp | ❌ 易漂移 | ✅ 强项 | ✅ 强项 |
| 状态管理 | 幂等 | 无 | ✅ 强项 | ❌ 无状态 |
| 适合 WSL | ✅ 专门优化 | ✅ | ⚠️ 需额外适配 | ⚠️ 需 Docker-in-WSL |
| 依赖 | bash + python3 | 无 | ansible | docker |
| 卸载 | ✅ 一键 | 手动 | ✅ 一键 | ✅ docker rm |

**推荐场景**：

- **个人 / 团队 ≤ 5 台** → 本脚本
- **团队 ≥ 10 台** → Ansible
- **完全环境隔离** → Docker
- **企业级多云** → Terraform + Ansible

---

## 15. 开发与测试

### 15.1 本地开发

```bash
# 克隆到本地
git clone https://github.com/your/repo.git
cd opencode-wsl-deploy

# 编辑
vim setup-opencode-wsl.sh

# 语法检查
bash -n setup-opencode-wsl.sh

# ShellCheck（推荐）
shellcheck setup-opencode-wsl.sh
```

### 15.2 测试

```bash
# 1) 语法检查
bash -n setup-opencode-wsl.sh

# 2) 帮助输出
./setup-opencode-wsl.sh --help

# 3) 在已部署环境跑（验证幂等性）
./setup-opencode-wsl.sh --no-smoke

# 4) 干跑（不修改系统）
./setup-opencode-wsl.sh --no-systemd --no-firewall --no-smoke

# 5) 卸载测试（推荐在临时环境）
./setup-opencode-wsl.sh --uninstall
```

### 15.3 CI 集成

```yaml
# .github/workflows/test.yml
name: test
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Syntax check
        run: bash -n setup-opencode-wsl.sh
      - name: Help output
        run: ./setup-opencode-wsl.sh --help
      - name: ShellCheck
        uses: ludeeus/action-shellcheck@master
```

### 15.4 贡献指南

欢迎 PR！建议流程：

1. Fork
2. 创建 feature branch（`git checkout -b feature/amazing-feature`）
3. 提交（`git commit -m 'feat: add amazing feature'`）
4. 推送（`git push origin feature/amazing-feature`）
5. 提 PR

**代码风格**：

- Bash 风格：4 空格缩进、`set -euo pipefail`、函数命名 `snake_case`
- 注释：每个函数有 docstring，每步有彩色日志
- 错误处理：明确退出码 + 友好提示
- 幂等性：所有修改操作都先检查再执行

---

## 16. 版本历史

### v1.0.0（2026-06-17）

**首次发布**：

- ✅ 一键部署 OpenCode 1.17.x 到 WSL
- ✅ 8 步完整流程（环境检查 → 安装 → 配置 → env → systemd → ufw → 冒烟 → 汇总）
- ✅ 幂等设计 + 自动备份
- ✅ 多 provider 支持（deepseek / anthropic / openai / google）
- ✅ systemd 集成 + 安全加固
- ✅ ufw 防火墙 + LAN 自适应
- ✅ 完整卸载模式
- ✅ 详细彩色日志
- ✅ 实测在 Ubuntu 24.04 LTS / WSL 2 / systemd 环境

**已知问题**：

- v1.17 schema 不接受 `editor` 字段（已自动处理）
- 暂不支持 Windows 原生（仅 WSL）
- 暂不内置 Docker 沙箱（计划 v1.1）

**Roadmap**：

- [ ] v1.1: 加 Docker 沙箱支持（`--sandbox` 参数）
- [ ] v1.1: 加 systemd timer 自动备份
- [ ] v1.2: 支持多 user（多 OpenCode 实例）
- [ ] v1.2: 国际化（i18n）
- [ ] v2.0: 支持 OpenCode Desktop 一键安装

---

## 17. 许可证

本项目采用 [MIT License](LICENSE) 开源。

```
MIT License

Copyright (c) 2026 王龙德 & WPS 灵犀

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
```

---

## 18. 相关链接

### 项目文档

- [📚 docs/README.md](docs/README.md) — **项目文档中心索引**（推荐起点）
- [❓ docs/FAQ.md](docs/FAQ.md) — 8 大类 29 个常见问题与故障排查
- [📝 docs/PR_EXAMPLE.md](docs/PR_EXAMPLE.md) — PR 提交完整示例
- [🤝 CONTRIBUTING.md](CONTRIBUTING.md) — 贡献指南（含 PR 提交规范 §10）
- [🔒 SECURITY.md](SECURITY.md) — 安全政策
- [📋 CHANGELOG.md](CHANGELOG.md) — 变更日志
- [⚖️ LICENSE](LICENSE) — MIT 许可证

### 官方资源

- [OpenCode 官网](https://opencode.ai)
- [OpenCode 文档](https://opencode.ai/docs)
- [OpenCode GitHub（主线）](https://github.com/sst/opencode)
- [OpenCode GitHub（Go 版本）](https://github.com/opencode-ai/opencode)
- [OpenCode 桌面端](https://opencode.ai/download)
- [OpenCode Discord](https://opencode.ai/discord)
- [OpenCode X (Twitter)](https://x.com/opencode)
- [OpenCode npm](https://www.npmjs.com/package/opencode-ai)

### 关联规范

- [LSP (Language Server Protocol)](https://microsoft.github.io/language-server-protocol/)
- [ACP (Agent Client Protocol)](https://agentclientprotocol.com/)
- [MCP (Model Context Protocol)](https://modelcontextprotocol.io/)

### WSL 相关

- [WSL 官方文档](https://learn.microsoft.com/en-us/windows/wsl/)
- [WSLg (Linux GUI apps)](https://learn.microsoft.com/en-us/windows/wsl/tutorials/gui-apps)
- [Tailscale on WSL](https://tailscale.com/kb/1130/wsl/)

### 作者

- **王龙德** - 原始作者
- **WPS 灵犀** - AI 协作

---

## 附录 A：完整参数速查

```bash
# 一键部署（最常用）
./setup-opencode-wsl.sh

# 多 provider
./setup-opencode-wsl.sh -p deepseek,anthropic,openai,google

# 自定义端口
./setup-opencode-wsl.sh -P 8080

# 自定义 LAN
./setup-opencode-wsl.sh -l 10.0.0.0/8

# 纯本地
./setup-opencode-wsl.sh --no-systemd --no-firewall

# 跳过冒烟
./setup-opencode-wsl.sh --no-smoke

# 卸载
./setup-opencode-wsl.sh --uninstall

# 帮助
./setup-opencode-wsl.sh -h

# 详细输出
./setup-opencode-wsl.sh -v
```

## 附录 B：环境变量速查

```bash
# 必需的（至少一个）
export DEEPSEEK_API_KEY="sk-..."
export ANTHROPIC_API_KEY="sk-ant-..."
export OPENAI_API_KEY="sk-..."
export GOOGLE_API_KEY="..."

# 可选
export OPENCODE_SERVER_PASSWORD="..."   # 给 server 加密码
```

## 附录 C：常用命令速查

```bash
# 服务
sudo systemctl status opencode.service
sudo systemctl restart opencode.service
sudo journalctl -u opencode.service -f

# 配置
vim ~/.config/opencode/opencode.json
vim ~/.config/opencode/systemd-env

# 部署
~/bin/setup-opencode-wsl.sh

# 使用
opencode                              # 启动 TUI
opencode run "..."                    # 单次执行
opencode models | grep -i deepseek    # 查模型
opencode session list                 # 历史会话
opencode stats                        # 用量统计
opencode attach http://localhost:4096 # 连接到 server
```

---

<p align="center">
  <sub>Built with ❤️ by 王龙德 & WPS 灵犀 · 2026-06-17</sub>
  <br>
  <sub>Made for WSL · Tested on Ubuntu 24.04 LTS</sub>
</p>
