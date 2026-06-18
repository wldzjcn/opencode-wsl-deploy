# 🏗️ 系统架构

> 本文档从**鸟瞰视角**解释 `setup-opencode-wsl.sh` 部署方案的整体架构。
> 阅读时间：15-20 分钟。
>
> 目标读者：新加入者、维护者、想理解"为什么这样设计"的人
> 配套阅读：[README.md](../README.md)（使用文档）、[FAQ.md](FAQ.md)（常见问题）

## 快速跳转

| 主题 | 跳转 |
|------|------|
| [1. 鸟瞰图](#1-鸟瞰图) | 4 层架构 ASCII 图 |
| [2. 组件清单](#2-组件清单) | 12 个核心组件 |
| [3. 部署流程](#3-部署流程) | 8 步状态机 |
| [4. 数据流](#4-数据流) | 3 种数据流 |
| [5. 安全模型](#5-安全模型) | 5 层防护 + systemd 加固 |
| [6. 故障域](#6-故障域) | 备份与恢复 |
| [7. 性能特征](#7-性能特征) | 资源占用基准 |
| [8. 演进历史](#8-演进历史) | v0.x → v1.0.0 关键决策 |

---

## 1. 鸟瞰图

### 1.1 4 层架构总览

```
┌─────────────────────────────────────────────────────────────┐
│  Layer 4: 用户层                                              │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐    │
│  │ 浏览器   │  │  TUI     │  │  Mobile  │  │  CI/CD   │    │
│  │ :4096    │  │ (Ctrl+M) │  │ App      │  │ Pipeline │    │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘    │
│       │             │             │             │           │
│       └─────────────┴─────────────┴─────────────┘           │
│                          │ HTTP/WS                          │
└──────────────────────────┼──────────────────────────────────┘
                           ▼
┌─────────────────────────────────────────────────────────────┐
│  Layer 3: 应用层（OpenCode 服务）                            │
│  ┌───────────────────────────────────────────────────────┐  │
│  │ opencode serve (TUI/Server 模式)                       │  │
│  │ - HTTP API :4096                                       │  │
│  │ - 多个 Provider (deepseek / anthropic / openai / ...)  │  │
│  │ - Session 管理 (本地存储)                              │  │
│  │ - MCP 协议支持                                         │  │
│  └───────────────────────────────────────────────────────┘  │
│       ▲                              ▲                     │
│       │ env: API Keys                │ 配置                 │
└───────┼──────────────────────────────┼─────────────────────┘
        │                              │
        │                              │
┌───────┼──────────────────────────────┼─────────────────────┐
│       │  Layer 2: 服务层 (systemd)    │                     │
│  ┌────┴────────────────────────────────────────────────┐   │
│  │  opencode.service                                    │   │
│  │  - User=wanglongde (非 root)                         │   │
│  │  - Restart=on-failure                                │   │
│  │  - ProtectSystem=strict (加固)                       │   │
│  │  - EnvironmentFile=systemd-env (chmod 600)           │   │
│  │  - ExecStart=opencode serve --hostname 0.0.0.0 ...   │   │
│  └──────────────────────────────────────────────────────┘   │
│       ▲                                                     │
│       │ 控制 (systemctl start / status / logs)              │
└───────┼─────────────────────────────────────────────────────┘
        │
┌───────┼─────────────────────────────────────────────────────┐
│  Layer 1: 系统层                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │  WSL Kernel  │  │  systemd     │  │  ufw         │       │
│  │  (Microsoft) │  │  PID 1       │  │  iptables    │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
│       ▲                                                     │
│       │  部署 (setup-opencode-wsl.sh)                       │
└───────┼─────────────────────────────────────────────────────┘
        │
        ▼
   setup-opencode-wsl.sh
   (8 步部署 + 5 个 helper)
```

### 1.2 关键边界

| 边界 | 描述 | 防护 |
|------|------|------|
| **用户 ↔ 应用** | 浏览器 / TUI / Mobile App | LAN 防火墙 + 端口 |
| **应用 ↔ Provider** | OpenCode → 外部 LLM API | API Key (env) + TLS |
| **脚本 ↔ 系统** | 部署脚本 → 系统配置 | sudo + 幂等性 + 备份 |
| **服务 ↔ OS** | opencode.service → Linux 资源 | systemd hardening |

---

## 2. 组件清单

### 2.1 部署层（1 个组件）

#### `setup-opencode-wsl.sh`（756 行 / 25.4 KB）

- **职责**：8 步完整部署，幂等可重跑
- **依赖**：bash ≥ 4.0, sudo, curl, jq
- **特点**：
  - ✅ 幂等（重复运行不破坏现有配置）
  - ✅ 备份关键文件（带时间戳）
  - ✅ 自动检测环境（WSL 版本、发行版、API Key）
  - ✅ 支持 5 种模式（默认 / 自定义 provider / 纯本地 / 跳过冒烟 / 卸载）

**子函数清单**：

| 函数 | 行号 | 职责 |
|------|------|------|
| `usage()` | 109 | 打印帮助 |
| `parse_args()` | 146 | 解析 CLI 参数 |
| `command_exists()` | 167 | 检查命令是否存在 |
| `detect_lan_cidr()` | 169 | 自动检测 LAN 网段 |
| `sudo_run()` | 185 | 智能 sudo |
| `backup_file()` | 194 | 备份文件带时间戳 |
| `merge_json()` | 205 | Python 合并 JSON |
| `step_check()` | 235 | 步骤 1: 环境检查 |
| `step_install()` | 287 | 步骤 2: 安装 OpenCode |
| `step_config()` | 321 | 步骤 3: 写 opencode.json |
| `step_envfile()` | 448 | 步骤 4: 生成 systemd env |
| `step_systemd()` | 490 | 步骤 5: 配置 systemd |
| `step_firewall()` | 552 | 步骤 6: 配置 ufw |
| `step_smoke()` | 583 | 步骤 7: 冒烟测试 |
| `step_summary()` | 614 | 步骤 8: 状态汇总 |
| `do_uninstall()` | 662 | 卸载模式 |

### 2.2 服务层（2 个组件）

#### `/etc/systemd/system/opencode.service`

- **职责**：以非 root 用户身份运行 opencode serve
- **关键配置**：
  - `User=wanglongde` (非 root)
  - `Restart=on-failure` (崩溃自动重启)
  - `EnvironmentFile=...` (chmod 600)
  - `ProtectSystem=strict` (只读系统目录)
  - `ProtectHome=read-only` (只读家目录)
  - `NoNewPrivileges=true` (禁止提权)

#### `~/.config/opencode/systemd-env`

- **职责**：存储 API Key（systemd 格式）
- **权限**：chmod 600（仅当前用户可读）
- **格式**：`KEY=VALUE`（不用 `export`，systemd 不识别）

### 2.3 应用层（1 个组件 + N 个 provider）

#### `opencode` 二进制（~/.npm-global/bin/opencode）

- **职责**：核心服务（HTTP API + TUI + Provider 路由）
- **数据存储**：`~/.local/share/opencode/`（session、缓存）
- **监听端口**：4096（可配置）
- **支持协议**：HTTP / WebSocket / LSP / ACP / MCP

#### Provider 插件

- `deepseek` (默认)
- `anthropic` (Claude 系列)
- `openai` (GPT 系列)
- `google` (Gemini 系列)
- 其他可扩展（用户自定义）

### 2.4 系统层（3 个组件）

| 组件 | 作用 | 必需 |
|------|------|------|
| **WSL Kernel** | Microsoft 提供的 Linux 内核 | ✅ |
| **systemd** | PID 1 进程管理器 | ✅ |
| **ufw** | iptables 前端防火墙 | ⚠️ 可选 |

---

## 3. 部署流程

### 3.1 8 步状态机

```
[开始]
   │
   ▼
┌──────────────────┐
│ Step 1: 环境检查   │ → WSL? systemd? 网络? API Key?
└────────┬─────────┘
         │ ✓
         ▼
┌──────────────────┐
│ Step 2: 安装       │ → npm i -g / curl install
└────────┬─────────┘
         │ ✓
         ▼
┌──────────────────┐
│ Step 3: 写配置     │ → ~/.config/opencode/opencode.json
└────────┬─────────┘
         │ ✓
         ▼
┌──────────────────┐
│ Step 4: env 转换   │ → ~/.env.secrets → systemd-env
└────────┬─────────┘
         │ ✓
         ▼
┌──────────────────┐
│ Step 5: systemd    │ → /etc/systemd/system/opencode.service
└────────┬─────────┘
         │ ✓
         ▼
┌──────────────────┐
│ Step 6: ufw        │ → allow from LAN to 4096
└────────┬─────────┘
         │ ✓
         ▼
┌──────────────────┐
│ Step 7: 冒烟测试   │ → ping API / 检查端口
└────────┬─────────┘
         │ ✓
         ▼
┌──────────────────┐
│ Step 8: 状态汇总   │ → 打印访问 URL / 状态
└────────┬─────────┘
         │
         ▼
[完成] 🎉
```

### 3.2 关键决策点

| 决策点 | 选项 | 默认 | 影响 |
|--------|------|------|------|
| Provider 启用 | deepseek/anthropic/openai/google | 全部尝试 | opencode.json 包含哪些 provider |
| LAN 访问 | auto/具体网段/禁用 | auto | ufw 规则范围 |
| systemd 服务 | 启用/禁用 | 启用 | 服务是否开机自启 |
| ufw 防火墙 | 启用/禁用 | 启用 | 网络访问限制 |
| 冒烟测试 | 跑/跳过 | 跑 | 部署完成度验证 |

### 3.3 失败回滚

每个步骤都设计为**幂等**：

- 失败时不会回滚已成功的步骤
- 重跑会自动跳过已完成的部分
- 关键文件自动备份（`opencode.json.bak.${TIMESTAMP}`）

---

## 4. 数据流

### 4.1 配置流

```
用户编辑                  systemd 读取
   │                         │
   ▼                         ▼
~/.env.secrets  ────→  systemd-env
(chmod 600,           (chmod 600,
 export KEY=val)        KEY=val)
                              │
                              ▼
                        opencode.service
                              │
                              ▼
                        opencode 二进制
                              │
                              ▼
                     opencode.json
                     (provider 配置)
```

**关键点**：
- `~/.env.secrets` 保留 shell 格式（用户友好）
- `systemd-env` 是 systemd 格式（去掉 export）
- 两份文件权限都是 600

### 4.2 请求流

```
浏览器/Mobile App                Provider API
       │                            ▲
       │ HTTP                       │ HTTPS
       │ :4096                      │
       ▼                            │
┌──────────────────┐         ┌─────┴──────┐
│ opencode serve   │ ──────→ │ DeepSeek   │
│ (Provider 路由)  │         │ Anthropic  │
└──────────────────┘         │ OpenAI     │
       ▲                     └────────────┘
       │
       │ systemd 控制
       ▼
┌──────────────────┐
│ opencode.service │
└──────────────────┘
```

### 4.3 日志流

```
应用 stdout/stderr
        │
        ▼
journald (systemd 日志)
        │
        ├─→ 实时查看: journalctl -u opencode.service -f
        ├─→ 文件持久化: /var/log/journal/...
        └─→ 远程: rsyslog / Loki / ...
```

**保留策略**：journald.conf 设置 `SystemMaxUse=200M`、`MaxRetentionSec=30day`

---

## 5. 安全模型

### 5.1 5 层防护

```
┌─────────────────────────────────────────────────┐
│ Layer 5: API Key 管理                              │
│   - env 文件 (chmod 600)                          │
│   - 不进 git                                       │
│   - 不在 opencode.json                             │
├─────────────────────────────────────────────────┤
│ Layer 4: systemd 加固                              │
│   - ProtectSystem=strict                           │
│   - ProtectHome=read-only                          │
│   - NoNewPrivileges=true                           │
│   - PrivateTmp=true                                │
├─────────────────────────────────────────────────┤
│ Layer 3: 网络隔离                                  │
│   - ufw 仅放行 LAN                                 │
│   - opencode 仅监听 0.0.0.0:4096                   │
│   - 可选 Tailscale                                  │
├─────────────────────────────────────────────────┤
│ Layer 2: 文件权限                                  │
│   - systemd-env: 600                               │
│   - .env.secrets: 600                              │
│   - opencode.json: 644                             │
├─────────────────────────────────────────────────┤
│ Layer 1: 部署脚本                                  │
│   - 智能 sudo（非 root 也能跑）                    │
│   - 幂等性防误操作                                 │
│   - 关键文件自动备份                                │
└─────────────────────────────────────────────────┘
```

### 5.2 信任边界

| 边界 | 可信 | 不可信 | 防护 |
|------|------|--------|------|
| 部署脚本 ↔ 系统 | 用户手动触发 | 任何远程代码 | 用户授权 |
| 应用 ↔ Provider | opencode | 公网 LLM API | TLS + API Key |
| 浏览器 ↔ 应用 | 仅 LAN 用户 | 公网 | ufw + 可选 auth |
| 应用 ↔ 文件系统 | systemd-env | 其他 | systemd 沙箱 |

### 5.3 systemd 关键安全选项

```ini
[Service]
User=wanglongde
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=read-only
ReadWritePaths=/home/wanglongde/.config/opencode /home/wanglongde/.local/share/opencode
ProtectKernelTunables=true
ProtectKernelModules=true
ProtectControlGroups=true
```

详细解释见 [SECURITY.md §systemd 加固](../SECURITY.md)。

---

## 6. 故障域

### 6.1 单点故障（SPOF）

| 组件 | SPOF 风险 | 影响 | 缓解 |
|------|---------|------|------|
| **WSL 实例** | 高 | 整个服务不可用 | 备份 / 迁移到其他机器 |
| **systemd** | 低 | 服务无法启动 | WSL 2 自带 systemd |
| **ufw** | 中 | 规则丢失 | 脚本幂等可重跑 |
| **opencode 二进制** | 低 | 服务崩溃但 systemd 自动重启 | Restart=on-failure |
| **API Key** | 低 | Provider 不可用 | 备份 Key / 多 provider 切换 |

### 6.2 备份策略

**推荐备份频率**：

| 资产 | 频率 | 工具 |
|------|------|------|
| `~/.config/opencode/` | 每周 | tar + crontab |
| `~/.env.secrets` | 每月 | tar + 加密 |
| `setup-opencode-wsl.sh` | 每次更新 | git |
| systemd service 文件 | 每次修改 | git |

**3-2-1 备份原则**：
- 3 份副本
- 2 种介质（如本地 + 云端）
- 1 份离线（如 USB 盘）

### 6.3 恢复方案

| 故障 | 恢复步骤 | RTO |
|------|---------|-----|
| opencode 崩溃 | `systemctl restart opencode.service` | 5 秒 |
| 配置错误 | `cp opencode.json.bak.* opencode.json` | 30 秒 |
| 服务无法启动 | `journalctl -xe` → 修复 → restart | 5 分钟 |
| WSL 损坏 | 全新部署 + 恢复备份 | 30 分钟 |
| API Key 泄漏 | revoke + 生成新 Key | 5 分钟 |

---

## 7. 性能特征

### 7.1 资源占用基准（v1.0.0，idle 状态）

| 资源 | 占用 |
|------|------|
| **CPU** | < 1% |
| **内存** | 80-150 MB |
| **磁盘** | ~500 MB（含 OpenCode + 缓存） |
| **网络（idle）** | < 1 KB/s |
| **网络（active）** | 10-100 KB/s（取决于 LLM 响应） |

### 7.2 启动时间

| 阶段 | 时间 |
|------|------|
| WSL 2 启动 | 1-3 秒 |
| systemd 启动 | 2-5 秒 |
| opencode.service 启动 | 3-8 秒 |
| OpenCode 内部初始化 | 2-5 秒 |
| **总计冷启动** | **8-21 秒** |
| **热启动（service restart）** | 5-10 秒 |

### 7.3 systemd 资源限制建议

```ini
[Service]
MemoryMax=512M        # 硬上限
MemoryHigh=400M       # 软上限（触发 throttle）
CPUQuota=200%         # 最多 2 核
TasksMax=100          # 进程数
LimitNOFILE=65536     # 文件描述符
```

---

## 8. 演进历史

### 8.1 v0.x → v1.0.0 关键决策

| 决策 | 原因 |
|------|------|
| **从 Python 改写为 Bash** | 减少依赖（用户已有 bash），部署更快 |
| **从 docker-compose 改为原生 systemd** | 更轻量，资源占用 < 100MB vs Docker 500MB+ |
| **从单 provider 改为多 provider 路由** | 适配中国 LLM 生态（DeepSeek、Kimi 等） |
| **从全局配置改为 per-user 配置** | 避免 sudo，支持多用户 |
| **从手写 JSON 改为 Python 合并** | 避免覆盖用户已有配置 |
| **从 fail-fast 改为幂等重试** | 支持"重跑修复"模式 |

### 8.2 未来方向

**短期（v1.1-v1.3）**：
- [ ] 支持 `act` 本地跑 GitHub Actions
- [ ] 增加 Prometheus 指标导出
- [ ] 支持 systemd 通知 socket

**中期（v2.0）**：
- [ ] 多实例支持（多个 WSL 并行）
- [ ] 远程管理 API（REST）
- [ ] 自动 OpenCode 升级

**长期（v3.0+）**：
- [ ] 跨平台（macOS、裸 Linux）
- [ ] 集群部署模式
- [ ] Web UI 管理面板

### 8.3 不做什么

- ❌ 不做 OpenCode 本身的功能（上游负责）
- ❌ 不做 Provider 集成（社区已有）
- ❌ 不做 IDE 插件（OpenCode 自带 LSP 支持）
- ❌ 不做 Web UI（OpenCode 已有 web 模式）

---

## 相关链接

- 🏠 [README.md](../README.md) — 使用文档
- ❓ [FAQ.md](FAQ.md) — 常见问题
- 📝 [PR_EXAMPLE.md](PR_EXAMPLE.md) — PR 示例
- 🔍 [REVIEW_GUIDE.md](REVIEW_GUIDE.md) — Reviewer 指南
- 📋 [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) — 发版清单
- 🔒 [SECURITY.md](../SECURITY.md) — 安全政策
- 🤝 [CONTRIBUTING.md](../CONTRIBUTING.md) — 贡献指南
- 📚 [docs/README.md](README.md) — 文档中心索引

---

**架构是演进的，不是设计的。** 任何"完美架构"在 6 个月后都会过时。保持简单、保持可演进。
