# OpenCode 使用说明

> OpenCode v1.17.7 WSL 环境使用指南

---

## 目录

- [1. 简介](#1-简介)
- [2. 快速开始](#2-快速开始)
- [3. 命令行参考](#3-命令行参考)
- [4. TUI 交互模式](#4-tui-交互模式)
- [5. 无头服务器模式 (serve)](#5-无头服务器模式-serve)
- [6. Web 界面模式 (web)](#6-web-界面模式-web)
- [7. 远程连接 (attach)](#7-远程连接-attach)
- [8. 非交互执行 (run)](#8-非交互执行-run)
- [9. 模型管理](#9-模型管理)
- [10. Provider 管理](#10-provider-管理)
- [11. 会话管理](#11-会话管理)
- [12. MCP 服务器管理](#12-mcp-服务器管理)
- [13. Agent 管理](#13-agent-管理)
- [14. 插件管理](#14-插件管理)
- [15. GitHub 集成](#15-github-集成)
- [16. 数据导入导出](#16-数据导入导出)
- [17. 数据库工具](#17-数据库工具)
- [18. 调试工具](#18-调试工具)
- [19. 配置详解](#19-配置详解)
- [20. Systemd 服务管理](#20-systemd-服务管理)
- [21. WSL2 注意事项](#21-wsl2-注意事项)
- [22. 常见问题](#22-常见问题)

---

## 1. 简介

[OpenCode](https://opencode.ai) 是一个基于终端的 AI 编程助手，支持多模型、多 Provider，提供 TUI 交互界面、无头服务器模式和 Web 界面。

### 核心特性

- **TUI 终端界面**：内置全功能终端 UI，支持多行编辑、会话管理
- **无头服务器模式**：作为后台服务运行，支持远程连接
- **多模型支持**：DeepSeek、OpenAI、Anthropic 等主流 Provider
- **MCP 协议**：原生支持 Model Context Protocol 扩展工具
- **Session 持久化**：所有对话自动保存，可随时恢复
- **权限控制**：细粒度的工具调用权限配置
- **Compaction**：自动上下文压缩，控制 token 用量

### 环境信息

| 项目 | 值 |
|------|-----|
| 版本 | 1.17.7 |
| 安装路径 | `~/.npm-global/bin/opencode` (npm 全局安装) |
| 配置目录 | `~/.config/opencode/` |
| 数据目录 | `~/.local/share/opencode/` |
| 缓存目录 | `~/.cache/opencode/` |
| 状态目录 | `~/.local/state/opencode/` |
| 数据库 | `~/.local/share/opencode/opencode.db` (SQLite) |
| 日志文件 | `~/.local/share/opencode/log/opencode.log` |

---

## 2. 快速开始

### 2.1 启动 TUI

```bash
# 在当前目录启动
opencode

# 在指定项目目录启动
opencode /path/to/project

# 指定模型启动
opencode -m deepseek/deepseek-chat

# 继续上次的会话
opencode -c

# 指定会话 ID 继续
opencode -s <session-id>
```

### 2.2 启动无头服务器

```bash
opencode serve --port 4096 --hostname 0.0.0.0
```

### 2.3 一句话执行

```bash
# 直接执行一条指令
opencode run "帮我写一个 Python 快速排序"

# 指定模型
opencode run -m deepseek/deepseek-reasoner "分析这段代码的时间复杂度"
```

---

## 3. 命令行参考

OpenCode v1.17.7 提供 21 个子命令：

### 3.1 全局选项

| 选项 | 说明 |
|------|------|
| `-v, --version` | 显示版本号 |
| `-h, --help` | 显示帮助信息 |
| `--print-logs` | 将日志输出到 stderr |
| `--log-level <LEVEL>` | 日志级别：DEBUG / INFO / WARN / ERROR |
| `--pure` | 不加载外部插件 |
| `--port <PORT>` | 监听端口（默认 0，即随机） |
| `--hostname <HOST>` | 监听主机名（默认 127.0.0.1） |
| `--mdns` | 启用 mDNS 服务发现（自动将 hostname 设为 0.0.0.0） |
| `--mdns-domain <DOMAIN>` | mDNS 域名（默认 opencode.local） |
| `--cors <DOMAINS>` | 额外的 CORS 允许域名（数组） |
| `-m, --model <MODEL>` | 使用的模型，格式：provider/model |
| `-c, --continue` | 继续上一次的会话 |
| `-s, --session <ID>` | 继续指定会话 |
| `--fork` | 分叉会话后继续（需配合 -c 或 -s） |
| `--prompt <PROMPT>` | 使用的 prompt |
| `--agent <AGENT>` | 使用的 agent |

### 3.2 命令列表

| 命令 | 说明 |
|------|------|
| `opencode [project]` | 启动 TUI 交互界面（默认命令） |
| `opencode serve` | 启动无头服务器 |
| `opencode web` | 启动服务器并打开 Web 界面 |
| `opencode attach <url>` | 连接到运行中的服务器 |
| `opencode run [message..]` | 非交互执行一条指令 |
| `opencode models [provider]` | 列出可用模型 |
| `opencode providers` | 管理 AI Provider 和凭证 |
| `opencode session` | 管理会话 |
| `opencode stats` | 显示 token 用量和费用统计 |
| `opencode export [sessionID]` | 导出会话数据为 JSON |
| `opencode import <file>` | 从 JSON 文件或 URL 导入会话 |
| `opencode acp` | 启动 ACP (Agent Client Protocol) 服务器 |
| `opencode mcp` | 管理 MCP 服务器 |
| `opencode agent` | 管理 agent |
| `opencode plugin <module>` | 安装插件并更新配置（别名：plug） |
| `opencode github` | 管理 GitHub agent |
| `opencode pr <number>` | 获取 GitHub PR 分支并运行 opencode |
| `opencode debug` | 调试和排障工具 |
| `opencode db` | 数据库工具 |
| `opencode upgrade [target]` | 升级到最新或指定版本 |
| `opencode uninstall` | 卸载 opencode 并清除所有相关文件 |
| `opencode completion` | 生成 shell 补全脚本 |

---

## 4. TUI 交互模式

TUI（Terminal User Interface）是 OpenCode 的默认模式，提供丰富的终端交互体验。

### 4.1 启动

```bash
opencode                          # 在当前目录启动
opencode ~/projects/my-app        # 在指定目录启动
opencode -m deepseek/deepseek-chat   # 指定模型
opencode --agent my-agent          # 指定 agent
opencode -c                        # 继续上次会话
opencode -s abc123 --fork          # 分叉指定会话
```

### 4.2 TUI 常用操作

- 输入消息后按 **Enter** 发送
- **Shift+Enter** 换行（多行输入）
- 使用 `/` 开头输入斜杠命令
- 使用 **Ctrl+C** 中断当前生成
- 使用 **Ctrl+D** 或输入 `/exit` 退出

### 4.3 上下文压缩 (Compaction)

OpenCode 支持自动上下文压缩，防止长对话超出 token 限制：

```json
// opencode.json
{
  "compaction": {
    "auto": true,    // 自动压缩
    "prune": true    // 裁剪旧消息
  }
}
```

---

## 5. 无头服务器模式 (serve)

以无头（headless）方式运行，适合后台服务化部署。

### 5.1 启动

```bash
# 基本启动（随机端口）
opencode serve

# 指定端口和主机
opencode serve --port 4096 --hostname 0.0.0.0

# 启用 mDNS 发现
opencode serve --mdns --port 4096

# 指定 CORS 域名
opencode serve --cors "https://example.com" --cors "https://app.example.com"
```

### 5.2 服务端点

启动后可通过以下 HTTP 端点访问：

| 端点 | 说明 |
|------|------|
| `GET /` | 服务状态首页 |
| `GET /config` | 获取当前配置 |
| `GET /api/session` | 获取会话数据 |
| `GET /config/providers` | 获取 Provider 列表 |
| `GET /event` | SSE 事件流 |

### 5.3 作为 systemd 服务运行

参考 [§20. Systemd 服务管理](#20-systemd-服务管理) 了解如何配置 systemd 服务实现开机自启和自动重启。

---

## 6. Web 界面模式 (web)

启动服务器并自动打开 Web 界面，提供浏览器访问体验。

```bash
# 启动 Web 界面
opencode web

# 指定端口
opencode web --port 8080

# 对外监听
opencode web --hostname 0.0.0.0 --port 4096
```

---

## 7. 远程连接 (attach)

连接到已运行的 opencode 服务器，共享会话上下文。

### 7.1 基本用法

```bash
# 连接到本地服务器
opencode attach http://localhost:4096

# 连接并继续上次会话
opencode attach http://localhost:4096 -c

# 连接并指定工作目录
opencode attach http://localhost:4096 --dir /path/to/project
```

### 7.2 认证

当服务器启用 Basic Auth 时，需提供凭证：

```bash
# 通过环境变量（推荐）
export OPENCODE_SERVER_PASSWORD="your-password"
opencode attach http://localhost:4096

# 通过命令行参数
opencode attach http://localhost:4096 -p "your-password" -u opencode
```

> **注意**：OpenCode 的 Basic Auth 固定用户名为 `opencode`（可通过 `OPENCODE_SERVER_USERNAME` 环境变量修改）。

### 7.3 attach 选项

| 选项 | 说明 |
|------|------|
| `url` | 服务器地址（必需） |
| `-u, --username` | Basic Auth 用户名（默认 opencode） |
| `-p, --password` | Basic Auth 密码（默认读取 OPENCODE_SERVER_PASSWORD） |
| `-c, --continue` | 继续上次会话 |
| `-s, --session <ID>` | 继续指定会话 |
| `--fork` | 分叉会话后继续 |
| `--dir <DIR>` | 工作目录 |

---

## 8. 非交互执行 (run)

非交互式执行单条指令，适合脚本集成和 CI/CD 场景。

### 8.1 基本用法

```bash
# 简单指令
opencode run "解释这段代码的功能"

# 指定模型
opencode run -m deepseek/deepseek-reasoner "分析算法复杂度"

# 附加文件
opencode run -f src/main.py "审查这个文件"

# 附加多个文件
opencode run -f src/main.py -f src/utils.py "对比这两个文件"

# 远程执行（连接到已有服务器）
opencode run --attach http://localhost:4096 "查看当前项目状态"
```

### 8.2 完整选项

| 选项 | 说明 |
|------|------|
| `message` | 要发送的消息 |
| `--command <CMD>` | 要执行的命令（消息作为参数） |
| `-m, --model <MODEL>` | 使用的模型 |
| `--agent <AGENT>` | 使用的 agent |
| `-c, --continue` | 继续上次会话 |
| `-s, --session <ID>` | 继续指定会话 |
| `--fork` | 分叉会话后继续 |
| `--share` | 共享会话 |
| `-f, --file <FILES>` | 附加文件（数组） |
| `--title <TITLE>` | 会话标题（默认使用截断的 prompt） |
| `--attach <URL>` | 连接到远程服务器 |
| `-p, --password` | Basic Auth 密码 |
| `-u, --username` | Basic Auth 用户名 |
| `--dir <DIR>` | 工作目录 |
| `--port <PORT>` | 本地服务器端口 |
| `--variant <VARIANT>` | 模型变体（推理强度：high/max/minimal） |
| `--thinking` | 显示思考过程 |
| `--replay` | 恢复时重放交互历史（默认启用） |
| `--replay-limit <N>` | 重放可见消息数量上限 |
| `-i, --interactive` | 直接交互式 split-footer 模式 |
| `--dangerously-skip-permissions` | 自动批准未明确拒绝的权限（危险） |
| `--demo` | 启用交互式演示斜杠命令 |
| `--format <FORMAT>` | 输出格式：default（格式化）或 json（原始 JSON） |

### 8.3 输出格式

```bash
# 默认格式化输出
opencode run "你好"

# JSON 格式（适合程序解析）
opencode run --format json "你好"
```

---

## 9. 模型管理

### 9.1 列出所有可用模型

```bash
opencode models                     # 列出所有模型
opencode models deepseek            # 列出 deepseek 下的模型
```

### 9.2 当前可用模型

当前环境配置了以下模型：

| 模型 | Provider | 说明 |
|------|----------|------|
| `deepseek/deepseek-chat` | DeepSeek | 通用对话模型（推荐） |
| `deepseek/deepseek-reasoner` | DeepSeek | 推理增强模型 |
| `deepseek/deepseek-v4-flash` | DeepSeek | V4 快速模型 |
| `deepseek/deepseek-v4-pro` | DeepSeek | V4 专业模型 |
| `opencode/big-pickle` | OpenCode 内置 | 内置免费模型 |
| `opencode/deepseek-v4-flash-free` | OpenCode 内置 | DeepSeek V4 Flash 免费版 |
| `opencode/mimo-v2.5-free` | OpenCode 内置 | MIMO v2.5 免费版 |
| `opencode/nemotron-3-ultra-free` | OpenCode 内置 | Nemotron 3 Ultra 免费版 |
| `opencode/north-mini-code-free` | OpenCode 内置 | North Mini Code 免费版 |

### 9.3 切换模型

```bash
# 临时切换（TUI 启动时）
opencode -m deepseek/deepseek-reasoner

# 临时切换（run 模式）
opencode run -m deepseek/deepseek-reasoner "你的问题"

# 永久切换（修改配置文件）
# 编辑 ~/.config/opencode/opencode.json 中的 "model" 字段
```

---

## 10. Provider 管理

管理 AI 模型提供商的配置和凭证。

### 10.1 子命令

```bash
opencode providers list             # 列出所有 Provider 和凭证（别名：ls）
opencode providers login [url]       # 登录到 Provider
opencode providers logout [provider] # 从 Provider 登出
```

### 10.2 当前 Provider 配置

当前环境配置了 DeepSeek Provider：

```json
{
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

> API Key 通过环境变量 `DEEPSEEK_API_KEY` 注入，不直接写在配置文件中。

---

## 11. 会话管理

### 11.1 查看会话列表

```bash
opencode session list               # 列出所有会话
```

### 11.2 删除会话

```bash
opencode session delete <sessionID> # 删除指定会话
```

### 11.3 恢复会话

```bash
opencode -c                         # 继续上一次会话
opencode -s <session-id>            # 继续指定会话
opencode -s <session-id> --fork     # 分叉指定会话（保留原会话）
```

---

## 12. MCP 服务器管理

OpenCode 原生支持 MCP（Model Context Protocol），可扩展 AI 的工具能力。

### 12.1 子命令

```bash
opencode mcp add [name]      # 添加 MCP 服务器
opencode mcp list            # 列出 MCP 服务器及状态（别名：ls）
opencode mcp auth [name]     # 对 OAuth MCP 服务器进行认证
opencode mcp logout [name]   # 移除 MCP 服务器的 OAuth 凭证
opencode mcp debug [name]     # 调试 MCP 服务器的 OAuth 连接
```

### 12.2 添加 MCP 服务器示例

```bash
# 添加文件系统 MCP 服务器
opencode mcp add my-server
```

---

## 13. Agent 管理

### 13.1 子命令

```bash
opencode agent list            # 列出所有可用 agent
opencode agent create          # 创建新 agent
```

### 13.2 使用 Agent

```bash
# TUI 中使用指定 agent
opencode --agent my-agent

# run 中使用指定 agent
opencode run --agent my-agent "你的任务"
```

---

## 14. 插件管理

通过 npm 模块扩展 OpenCode 功能。

### 14.1 安装插件

```bash
# 安装到当前项目
opencode plugin @scope/plugin-name

# 安装到全局配置
opencode plugin @scope/plugin-name -g

# 强制替换已有版本
opencode plugin @scope/plugin-name -f
```

### 14.2 选项

| 选项 | 说明 |
|------|------|
| `module` | npm 模块名（必需） |
| `-g, --global` | 安装到全局配置 |
| `-f, --force` | 替换已存在的插件版本 |

---

## 15. GitHub 集成

### 15.1 GitHub Agent

```bash
opencode github install          # 安装 GitHub agent
opencode github run              # 运行 GitHub agent
```

### 15.2 PR 工作流

```bash
# 获取 PR 分支并启动 opencode 进行代码审查
opencode pr 123
```

---

## 16. 数据导入导出

### 16.1 导出会话

```bash
# 导出指定会话
opencode export <sessionID>

# 导出时脱敏（移除敏感的 transcript 和文件数据）
opencode export <sessionID> --sanitize
```

### 16.2 导入会话

```bash
# 从本地 JSON 文件导入
opencode import session-data.json

# 从 URL 导入
opencode import https://example.com/session.json
```

---

## 17. 数据库工具

OpenCode 使用 SQLite 存储所有数据，可以直接查询。

### 17.1 交互式查询

```bash
# 进入 SQLite 交互 shell
opencode db

# 执行单条 SQL 查询
opencode db "SELECT * FROM sessions LIMIT 10"
```

### 17.2 数据库路径

```bash
opencode db path                  # 打印数据库文件路径
```

### 17.3 输出格式

```bash
# JSON 格式输出
opencode db --format json "SELECT * FROM sessions"

# TSV 格式输出（默认）
opencode db --format tsv "SELECT * FROM sessions"
```

---

## 18. 调试工具

### 18.1 子命令

```bash
opencode debug config             # 显示解析后的完整配置
opencode debug lsp                # LSP 调试工具
opencode debug rg                 # ripgrep 调试工具
opencode debug file               # 文件系统调试工具
opencode debug scrap              # 列出所有已知项目
opencode debug skill              # 列出所有可用 skill
opencode debug snapshot           # 快照调试工具
opencode debug startup            # 打印启动计时信息
opencode debug agent <name>       # 显示 agent 配置详情
opencode debug v2                 # 调试 v2 catalog 和内置插件
opencode debug info               # 显示调试信息
opencode debug paths              # 显示全局路径（data/config/cache/state）
opencode debug wait               # 无限等待（用于调试）
```

### 18.2 常用调试命令

```bash
# 查看当前生效的完整配置（包含所有默认值）
opencode debug config

# 查看文件路径信息
opencode debug paths

# 查看启动耗时
opencode debug startup

# 查看 agent 详情
opencode debug agent code-reviewer
```

---

## 19. 配置详解

### 19.1 配置文件位置

```
~/.config/opencode/opencode.json
```

### 19.2 完整配置示例

```json
{
  "$schema": "https://opencode.ai/config.json",
  "model": "deepseek/deepseek-chat",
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
  "compaction": {
    "auto": true,
    "prune": true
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
  },
  "watcher": {
    "ignore": [
      "**/.git/**",
      "**/node_modules/**",
      "**/build/**",
      "**/dist/**",
      "**/__pycache__/**",
      "**/.venv/**",
      "**/.cache/**"
    ]
  }
}
```

### 19.3 配置项说明

| 配置项 | 类型 | 说明 |
|--------|------|------|
| `$schema` | string | JSON Schema 引用，提供编辑器自动补全 |
| `model` | string | 默认模型，格式：provider/model |
| `autoupdate` | string | 自动更新策略：notify / off |
| `permission.*` | string | 工具权限：allow（自动允许）/ ask（每次询问）/ deny（拒绝） |
| `compaction.auto` | boolean | 自动上下文压缩 |
| `compaction.prune` | boolean | 压缩时裁剪旧消息 |
| `provider.<name>` | object | Provider 配置块 |
| `provider.<name>.npm` | string | 使用的 npm SDK 包名 |
| `provider.<name>.options.baseURL` | string | API 基础 URL |
| `provider.<name>.options.apiKey` | string | API Key（支持 `{env:VAR_NAME}` 语法引用环境变量） |
| `provider.<name>.options.setCacheKey` | boolean | 启用缓存键 |
| `watcher.ignore` | string[] | 文件监听忽略模式列表 |

### 19.4 环境变量

| 环境变量 | 说明 |
|----------|------|
| `DEEPSEEK_API_KEY` | DeepSeek API 密钥 |
| `OPENCODE_SERVER_PASSWORD` | 服务器 Basic Auth 密码 |
| `OPENCODE_SERVER_USERNAME` | 服务器 Basic Auth 用户名（默认 opencode） |
| `OPENCLAW_GATEWAY_TOKEN` | OpenClaw Gateway Token |

> 敏感凭证建议存放在 `~/.config/opencode/systemd-env` 文件中（权限 600），由 systemd 服务加载。

---

## 20. Systemd 服务管理

通过本项目的 `setup-opencode-wsl.sh` 部署时，OpenCode 会自动配置为 systemd 用户服务。

### 20.1 服务管理命令

```bash
# 启动服务
systemctl --user start opencode.service

# 停止服务
systemctl --user stop opencode.service

# 重启服务
systemctl --user restart opencode.service

# 查看状态
systemctl --user status opencode.service

# 查看日志
journalctl --user -u opencode.service -f

# 开机自启
systemctl --user enable opencode.service

# 禁用自启
systemctl --user disable opencode.service
```

### 20.2 环境变量文件

敏感环境变量存放在 `~/.config/opencode/systemd-env`（权限 600）：

```
DEEPSEEK_API_KEY=sk-xxxxxxxxxxxxxxxxxxxxxxxx
OPENCLAW_GATEWAY_TOKEN=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
OPENCODE_SERVER_PASSWORD=xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

### 20.3 验证服务运行

```bash
# 检查服务状态
systemctl --user status opencode.service

# 检查监听端口
ss -tlnp | grep 4096

# 测试 HTTP 端点（需使用 WSL2 loopback IP）
curl -s -o /dev/null -w "%{http_code}" \
  -u opencode:$OPENCODE_SERVER_PASSWORD \
  http://10.255.255.254:4096/
```

---

## 21. WSL2 注意事项

### 21.1 Loopback 地址

在 WSL2 Mirrored 网络模式下，`127.0.0.1` 的 TCP 连接可能因虚拟化层路由异常而超时。**推荐使用 WSL2 的真实 loopback IP**：

```bash
# 查看真实 loopback IP
ip -br addr show lo
# 输出示例：lo UNKNOWN 10.255.255.254/32

# 使用真实 loopback IP 连接
curl -u opencode:$OPENCODE_SERVER_PASSWORD http://10.255.255.254:4096/
```

也可以使用 WSL2 在 Mirrored 模式下与宿主机共享的局域网 IP（如 `192.168.1.7`）。

### 21.2 从 Windows 访问

在 WSL2 Mirrored 模式下，Windows 可直接通过 localhost 访问 WSL 服务：

```powershell
# PowerShell
curl.exe -u opencode <password> http://localhost:4096/
```

### 21.3 文件权限

配置文件和凭证文件的权限必须正确：

```bash
chmod 600 ~/.config/opencode/opencode.json
chmod 600 ~/.config/opencode/systemd-env
```

---

## 22. 常见问题

### Q: 启动服务后无法连接？

检查以下几点：
1. 确认服务正在运行：`systemctl --user status opencode.service`
2. 确认使用正确的 IP 地址（WSL2 下避免使用 127.0.0.1，改用 10.255.255.254）
3. 确认端口未被占用：`ss -tlnp | grep 4096`
4. 确认凭证正确（用户名默认为 `opencode`）

### Q: 如何查看 token 用量和费用？

```bash
opencode stats
```

会显示会话数、消息数、总费用、平均费用、token 用量分布和工具使用统计。

### Q: 如何升级 OpenCode？

```bash
opencode upgrade              # 升级到最新版本
opencode upgrade 1.18.0       # 升级到指定版本
```

如果是 npm 安装的，也可以直接：

```bash
npm i -g opencode-ai@latest
```

### Q: 如何卸载 OpenCode？

```bash
opencode uninstall            # 自动卸载并清理所有相关文件
```

或手动清理：

```bash
npm uninstall -g opencode-ai
rm -rf ~/.config/opencode
rm -rf ~/.local/share/opencode
rm -rf ~/.cache/opencode
rm -rf ~/.local/state/opencode
```

### Q: 如何启用 Shell 补全？

```bash
# Bash
eval "$(opencode completion bash)"

# Zsh
eval "$(opencode completion zsh)"

# 持久化（添加到 .zshrc）
echo 'eval "$(opencode completion zsh)"' >> ~/.zshrc
```

---

> 本文档基于 OpenCode v1.17.7 生成，配置适用于通过 `opencode-wsl-deploy` 项目部署的 WSL 环境。
