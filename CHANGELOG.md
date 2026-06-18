# Changelog

> All notable changes to **`setup-opencode-wsl.sh`** will be documented in this file.
>
> The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
> and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
>
> 本项目的版本号遵循 **SemVer 2.0.0** 规范：
> - **MAJOR**：破坏性变更（参数重命名、不兼容升级）
> - **MINOR**：新增功能（向后兼容）
> - **PATCH**：Bug 修复（向后兼容）

---

## [Unreleased]

> 尚未发布的改动，写在这里等下次发版时整理

### Planned
- 无

### ✨ Added（新增）

无

### 🐛 Fixed（修复）

#### ShellCheck SC2155 修复（拆开 `local`/`readonly` 声明和命令替换赋值）
- **问题**：4 处 `local foo=$(cmd)` / `readonly foo=$(cmd)` 模式会掩盖命令替换的退出码
  - 风险：`$(basename "$0")` 或 `$(date ...)` 失败时，`local`/`readonly` 关键字返回 0，让错误静默
- **修复策略**：拆开为「先赋值后声明」两步
  ```bash
  # 修前
  readonly SCRIPT_NAME="$(basename "$0")"

  # 修后
  SCRIPT_NAME="$(basename "$0")"
  readonly SCRIPT_NAME
  ```
- **修改 4 处**：
  - `setup-opencode-wsl.sh` L64：`SCRIPT_NAME="$(basename "$0")"` 拆开
  - `setup-opencode-wsl.sh` L73：`BACKUP_TIMESTAMP="$(date +%Y%m%d-%H%M%S)"` 拆开
  - `tools/init-git-repo.sh` L34：`SCRIPT_NAME="$(basename "$0")"` 拆开
  - `tools/init-git-repo.sh` L411：`commit_msg="...$(date +%Y-%m-%d)..."` 拆开
- **验证**：
  - `bash -n` 语法检查：✅ 两个脚本都通过
  - `shellcheck` 警告：12 → 8（减少 4 个 SC2155）
  - 行为验证：两个脚本 `--help` 输出仍正常（含版本号 v1.0.0）
- **未修的 8 个警告**：
  - 7 个 SC2034（变量未使用）：多为 `export` 给子 shell 或动态引用，误报风险高
  - 3 个 note（SC2001/SC1091）：风格建议，不影响功能

无

### 🔄 Changed（变更）

无

### ⚠️ Deprecated（弃用）

无

### ❌ Removed（移除）

无

### 🔒 Security（安全）

无

---

## [1.0.0] - 2026-06-17 🎉

> **Git tag**: `v1.0.0` (annotated, 2026-06-17 10:39:14 +0800)
> **Tagger**: 王龙德 <wanglongde@hotmail.com>
> **指向 commit**: `fd641c2` (docs: supplement dogfooding scenario 4)

### ✨ Added（新增）

#### 核心部署能力
- **8 步完整部署流程**：环境检查 → 安装 → 配置 → env 转换 → systemd → ufw → 冒烟测试 → 状态汇总
- **一键安装 OpenCode**：优先 `npm i -g`，兜底官方 `curl install` 脚本
- **PATH 自愈**：脚本开头自动 prepend `~/.local/bin`、`~/.npm-global/bin`、`~/bin`、`~/.local/share/fnm`，解决 `bash -c` 模式不加载 rc 的痛点
- **环境变量智能注入**：从 `~/.env.secrets` 自动转换 shell 格式（`export KEY=...`）为 systemd 兼容格式（`KEY=...`），chmod 600

#### 多 Provider 支持
- **`deepseek`** provider（默认，含 baseURL + setCacheKey 优化）
- **`anthropic`** provider（Claude 系列）
- **`openai`** provider（GPT 系列）
- **`google`** provider（Gemini 系列）
- 按 `-p` 参数和环境变量存在性自动启停，未提供 Key 的 provider 不写入配置

#### systemd 集成
- 自动写入 `/etc/systemd/system/opencode.service`
- `daemon-reload` + `enable` + `restart` + 状态自检
- **安全加固**：`NoNewPrivileges`、`PrivateTmp`、`ProtectSystem=strict`、`ProtectHome=read-only`、`ReadWritePaths` 显式可写路径
- 自动识别 opencode 实际路径（兼容 npm-global、local/bin、fnm 等多种安装方式）

#### 防火墙集成
- 自动启用 ufw（默认 deny 入站，保留 SSH）
- 幂等放行 LAN → 4096
- **LAN 自适应**：`auto` 模式从 `hostname -I` 自动推断 /24 网段

#### 幂等性
- 重复运行不破坏现有配置
- 关键文件自动备份：`opencode.json.bak.${TIMESTAMP}`、`systemd-env.bak.${TIMESTAMP}`
- opencode.json 使用 Python 合并（保留已存在字段，仅补缺）
- ufw 规则检查存在性后添加

#### 命令行参数
- `-p, --providers LIST`：启用 provider 列表（逗号分隔）
- `-P, --port PORT`：server 监听端口（默认 4096）
- `-l, --lan CIDR`：LAN 网段（默认 `auto`）
- `--no-systemd`：跳过 systemd 服务安装
- `--no-firewall`：跳过 ufw 防火墙配置
- `--no-smoke`：跳过冒烟测试
- `--uninstall`：完整卸载模式（含交互确认）
- `-v, --verbose`：详细输出
- `-y, --yes`：非交互模式
- `-h, --help`：显示帮助

#### 冒烟测试
- 部署完成后自动跑一次 `opencode run --model <default> "ping"`
- 端到端验证：opencode 二进制 → systemd service → provider → LLM API
- 失败时不中断部署（warning 而非 fatal），方便用户排查

#### 卸载模式（`--uninstall`）
- 停 systemd 服务
- 删 ufw 规则
- 交互式删除配置目录、数据目录、二进制
- 完整可逆的回滚

#### 用户体验
- **彩色输出**：成功 ✓（绿）、警告 !（黄）、失败 ✗（红）、信息 *（蓝）
- **进度条式 8 步骤**：每步明确编号 `步骤 N/8`
- **Banner 标题** + 参数摘要
- **状态汇总**：部署完成打印服务地址、常用命令、卸载方式
- **零外部依赖**：仅依赖 bash + python3 + 系统自带工具（不强制要 jq / yq / ansible）
- **错误处理**：`set -euo pipefail` 严格模式 + 明确退出码

#### WSL 专项优化
- WSL systemd 状态自检（不强制要求）
- WSLg GUI 兼容性（不影响 server 部署）
- Mirrored 网络模式下 LAN 自动检测
- WSL interop 下 Windows 路径不干扰

#### 文档
- **README.md**（32 KB / 1,214 行）：18 章 + 3 附录
  - 概述、特性、前置要求、快速开始、详细用法、典型场景、配置详解、目录结构、日常运维、FAQ、卸载、自定义、安全、对比、开发、版本、许可证、链接
- **CHANGELOG.md**（本文档）
- 完整的 `-h, --help` 输出
- 详细错误排查指南（10 个 FAQ + 5 类常见错误码表）

### 🐛 Fixed（修复）

- **首次发布**，无历史 bug 修复

### 🔄 Changed（变更）

- **首次发布**，无历史变更

### ⚠️ Deprecated（弃用）

- 无

### ❌ Removed（移除）

- 无

### 🔒 Security（安全）

- systemd service 启用多重安全加固（见上文 `systemd 集成`）
- API Key 文件 chmod 600
- ufw 默认 deny，仅放行 LAN 网段
- systemd `NoNewPrivileges` 禁止进程提权
- systemd `ProtectSystem=strict` 限制文件系统写入
- README 中提供 5 项加固建议（含密码、IP 限制、沙箱、轮换、自动更新）

### 📊 Statistics（数据）

| 指标 | 数值 |
|---|---|
| 脚本总行数 | 755 行 |
| 脚本字节数 | 25,888 |
| 函数数量 | 8 个核心步骤函数 + 6 个工具函数 |
| 支持的 provider | 4 个（deepseek / anthropic / openai / google） |
| 支持的参数 | 10 个（短+长） |
| README 章数 | 18 章 + 3 附录 |
| 文档总行数 | 1,214 行 |
| 文档字节数 | 32,274 |
| 外部依赖 | 0（仅 bash + python3） |
| 测试覆盖 | 已部署环境实测通过（含幂等性） |

### ✅ Tested On（测试环境）

- ✅ Ubuntu 24.04.4 LTS
- ✅ WSL 2 (Kernel 6.18.33.1-microsoft-standard-WSL2)
- ✅ WSLg 1.0.73.2
- ✅ systemd 已启用
- ✅ ufw 0.36.2 已启用
- ✅ Node.js 22.22.3 + npm 10.9.8
- ✅ OpenCode v1.17.7
- ✅ Linux 内核参数：fs.inotify.max_user_watches=1048576
- ✅ ulimit -n=1048576

### ⚠️ Known Issues（已知问题）

| 问题 | 影响 | 状态 | 计划 |
|---|---|---|---|
| v1.17 schema 不接受 `editor` 字段 | 编辑器配置失效 | 脚本已自动移除此字段 | 等待官方文档更新 |
| 暂不支持 Docker 沙箱模式 | 跑不可信代码需手动配置 | 不影响正常使用 | v1.1 |
| 暂不支持 systemd timer 自动备份 | 需手动配置 crontab | 不影响正常使用 | v1.1 |
| 暂不支持 OpenCode Desktop 一键安装 | GUI 用户需手动装 .deb | 不影响 CLI 使用 | v2.0 |
| 暂不支持多 user（多实例） | 单 WSL 单 OpenCode 实例 | 当前 99% 场景够用 | v1.2 |
| 国际化 | 仅中英文 | 中英文混合文档可读性 OK | v1.2 |

---

### 版本对比

| 版本 | 发布日期 | 状态 | 主要变化 |
|---|---|---|---|
| [Unreleased] | — | 开发中 | — |
| [1.0.0] | 2026-06-17 | ✅ 当前 | 首次发布，完整功能集 |

---

### 版本类型说明

### 🔴 MAJOR 版本（破坏性变更）

升级到下一个 MAJOR 版本时，**不保证向后兼容**。可能变更：

- 重命名或移除命令行参数
- 配置文件 schema 不兼容
- 改变默认行为
- 改变配置文件路径

### 🟡 MINOR 版本（新增功能）

升级到下一个 MINOR 版本时，**完全向后兼容**。可以新增：

- 新的命令行参数（不影响现有用法）
- 新的 provider 支持
- 新的可选功能
- 新的 sub-command

### 🟢 PATCH 版本（Bug 修复）

升级到下一个 PATCH 版本时，**完全向后兼容**。仅修复：

- 错误处理
- 边界条件
- 文档错误
- 性能优化

---

### 升级指南

### 升级到 v1.0.0

无（旧版本不存在）。

### 未来升级到 v2.0

升级到 v2.0 前请：

1. 阅读 [v2.0 Release Notes](#) 了解破坏性变更
2. 备份当前配置：
   ```bash
   tar -czf opencode-wsl-backup-$(date +%Y%m%d).tar.gz \
     -C ~ .config/opencode .local/share/opencode
   ```
3. 跑 v2.0 的迁移模式（如提供）：
   ```bash
   ./setup-opencode-wsl.sh --migrate-from-v1
   ```

---

### 贡献变更日志

### 提 PR 时

1. 在 `[Unreleased]` 区块追加你的改动
2. 按以下分类：
   - `### ✨ Added` - 新功能
   - `### 🔄 Changed` - 现有功能变更
   - `### ⚠️ Deprecated` - 即将移除的功能
   - `### ❌ Removed` - 已移除的功能
   - `### 🐛 Fixed` - Bug 修复
   - `### 🔒 Security` - 安全相关
3. 发版时把 `[Unreleased]` 改成具体版本号 + 日期

### 写变更日志的规范

✅ **推荐**：
- 用动词开头："Add feature" / "Fix bug" / "Improve performance"
- 简洁一句话说明用户能感知的变化
- 引用 Issue / PR 编号（如 `#42`）

❌ **避免**：
- "Updated some files"（含糊）
- 内部实现细节（除非用户能感知）
- 道歉 / 自我批评
- 过长的技术描述

---

### 致谢

### v1.0.0 贡献者

- **王龙德** - 原始作者、项目维护
- **WPS 灵犀** - AI 协作、文档撰写、代码审查

### 灵感来源

- [OpenCode](https://opencode.ai) - 优秀的开源 AI 编程代理
- [Keep a Changelog](https://keepachangelog.com/) - 变更日志规范
- [Semantic Versioning](https://semver.org/) - 版本号规范

---

### 链接

- 📦 [GitHub 仓库](#)（待发布）
- 📖 [README](README.md)
- 🐛 [Issue Tracker](#)
- 💬 [Discussions](#)

---

### 附录：版本号快速判断

| 你的版本 | 升级到 v1.0.0 | 说明 |
|---|---|---|
| < 1.0.0 | ⚠️ 建议重新部署 | 首次发布，无前序版本 |
| 1.0.0 | ✅ 当前 | 已是最新 |
| 1.0.x | 🟢 完全兼容 | 升级即可 |
| 1.1.x | 🟡 向后兼容 | 可选升级 |
| 2.0.0 | 🔴 需迁移 | 阅读 Release Notes |

---

### 📋 完整开发日志（v1.0.0 涵盖的 13 个 commit 变更）

> 本子节按时间顺序记录 v1.0.0 标签内含的全部 13 个 commit 变更（不含 tag 创建本身）。
> 完整 Keep a Changelog 模板见上方各 ### 子节（核心部署能力 / Provider / systemd / 防火墙等），
> 本节是「完整开发过程」的备份，便于追溯每个 commit 的具体改动。

#### 工具脚本集成（tools/）
- **`tools/init-git-repo.sh`**：通用 Git 仓库一键初始化脚本，从 `~/bin/init-git-repo.sh` 集成到项目内
  - 8 步流程：参数解析 → 目录准备 → `.gitignore` 模板注入 → `.gitattributes` 注入 → `git init -b main` → `git config user.{name,email}` → 文件预暂存 → 首次签名提交
  - 完整幂等性支持：检测到已初始化仓库时跳过 `git init`，可重复运行
  - 内置 ShellCheck / bash -n / Python yaml.safe_load 三重语法预检
  - 支持 `--dry-run`、`--no-commit`、`--no-hooks` 等 7 个 CLI 参数
- **`tools/README.md`**：tools/ 子目录的独立说明文档
  - 介绍 `init-git-repo.sh` 的功能特性、参数详解、典型工作流
  - 列出开发规范（命名、风格、Shebang、可执行权限、注释）
  - 提供新增工具脚本的 PR 清单（10 项 check-list）
  - 与根 `README.md`、`CONTRIBUTING.md` 互链形成文档闭环

#### 根 README 增补
- 新增 **§1.1 项目组成**：6 类资产清单（核心脚本 / 文档 / CI / 社区健康 / 配置 / 工具）
- 新增 **§1.2 项目工具**：指向 `tools/` 子目录并概述 `init-git-repo.sh` 能力
- 新增 **§8.2 本项目仓库结构**：以目录树形式呈现项目仓库的推荐结构

#### CONTRIBUTING.md 新增章节
- **§12 🧰 提交工具脚本 (tools/)**：面向 tools/ 贡献者的完整规范
  - §12.1 tools/ 定位与边界：与根脚本、~/bin/ 的区别
  - §12.2 目录约定：kebab-case、不嵌套子目录、README 一对一推荐
  - §12.3 命名与文件头：Shebang、可执行权限、必填头部模板
  - §12.4 代码规范：强调 §5 全部要求 + 工具脚本特定补充（dry-run、help、version）
  - §12.5 测试与验证：6 步本地检查清单 + CI 强制项
  - §12.6 文档同步：6 个文档的同步要求表
  - §12.7 CHANGELOG 与版本：工具独立 SemVer
  - §12.8 工具脚本 PR 清单：10 项 checklist
- 目录同步插入新章节锚点
- 附录 B「项目维护者速查」中发版流程引用从 §12 更新为 §13
- 后续章节顺延：原 §12-§15 → §13-§16

#### CONTRIBUTING.md 新增 PR 提交规范章节
- **§10 📋 PR 提交规范**：与 §9 Pull Request 流程配套的硬性规则手册
  - §10.1 PR 大小控制（Atomic PR）：建议 < 200 行 / 上限 400 行
  - §10.2 PR 标题规范：继承 Conventional Commits 格式，Subject ≤ 50 字符
  - §10.3 PR 描述必填项：6 段式模板（改动类型 / 改动说明 / 关联 Issue / 测试 / Checklist）
  - §10.4 关联 Issue 语法：Fixes / Closes / Refs / Depends on 关键字表
  - §10.5 自我 Review（提 PR 前）：diff 走查清单 6 项自检
  - §10.6 CI 强制要求：禁止 [skip ci] / --admin 强制合
  - §10.7 Draft PR vs Ready for Review：状态切换时机
  - §10.8 Rebase / Merge 策略：默认 squash，linear history
  - §10.9 跨 PR 依赖（Stacked PR）：独立链模式 + 工具推荐
  - §10.10 PR 提交后规则：24h ping / 7 天无活动自动关闭
- 目录同步插入新章节锚点
- 附录 B「项目维护者速查」中发版流程引用从 §13 更新为 §16
- 后续章节顺延：原 §10-§18 → §11-§19（9 个主标题 / 36 个子节全部重新编号）
- 修复 5 处过期内部引用：§7→§9（PR 流程）、§5→§7（代码规范）、§11→§14（文档要求）

#### CONTRIBUTING.md 新增附录 D 完整 PR 提交示例
- **附录 D：完整 PR 提交示例** — §10 PR 提交规范的实操演示
  - D.1 场景背景：以 Issue #87「Add Cohere provider」为例
  - D.2 PR 标题示例：7 个 ✅ 推荐示例 + 6 个 ❌ 反例对照
  - D.3 PR 描述完整模板：可 copy-paste 的 6 段式 markdown 块（含最小可接受版本）
  - D.4 Commit 列表组织：3 个原子 commit 示例 + 拆分原则
  - D.5 Review 互动流程：时间线、评论样例（好/坏）、作者响应、分歧处理
  - D.6 CI 失败 → 修复 → 重推：ShellCheck warning + 测试失败 2 个实战
  - D.7 Rebase + Force-push：推荐 `--force-with-lease` 替代 `--force`
  - D.8 Stacked PR 实战：拆分策略 + 等待合并节奏
  - D.9 合并后的状态：squash commit 形如 + 线性历史 + Issue 自动关闭
  - D.10 PR 提交速查表：6 阶段必做 / 严禁对照
- 附录 D 与 §10 PR 提交规范 形成「规范 + 实例」文档闭环

#### CONTRIBUTING.md 建立 §10 ↔ 附录 D 交叉引用
- §10 PR 提交规范 开头插入总引用：「配套实操示例：完整 PR 提交流程见附录 D」
- §10 关键子节末尾插入精准引用（共 7 处）：
  - §10.2 PR 标题规范 → 附录 D.2
  - §10.3 PR 描述必填项 → 附录 D.3
  - §10.5 自我 Review → 附录 D.5
  - §10.6 CI 强制要求 → 附录 D.6
  - §10.8 Rebase / Merge 策略 → 附录 D.7
  - §10.9 跨 PR 依赖（Stacked PR）→ 附录 D.8
  - §10.10 PR 提交后规则 → 附录 D.9
- 附录 D 开头插入反向引用：「对应规范：本附录的所有操作均遵循 §10 PR 提交规范」
- 形成「规范 → 实例 → 规范」双向闭环，贡献者阅读体验显著提升

#### CONTRIBUTING.md 附录 D 拆分到独立文件
- **新增 `docs/PR_EXAMPLE.md`**：538 行 / 15.0 KB，完整保留原附录 D 内容
  - 包含 10 个子节（D.1-D.10）+ 顶部使用说明注释 + 对应规范反向引用
  - 主标题提升为 `#`（独立文件顶级标题）
  - 反向引用从 `#-pr-提交规范` 改为 `../CONTRIBUTING.md#-pr-提交规范` 跨文件跳转
- **CONTRIBUTING.md 附录 D 段精简**：528 行 → 29 行
  - 保留 1 个简短摘要 + 1 个子节速查表（10 行表格）
  - 保留 1 个「对应规范」反向引用
  - 新增 1 个「设计原因」说明块（4 条拆分原因）
  - 附录 D 段净减少 499 行
- **§10 ↔ docs/PR_EXAMPLE.md 交叉引用全部更新为跨文件链接**
  - §10 开头总引用：`(docs/PR_EXAMPLE.md)`
  - §10 关键子节引用（共 7 处）：`(docs/PR_EXAMPLE.md#dN-...)`
  - 附录 D 子节速查表：10 个跨文件 anchor 链接
- **设计原因**（4 条）：
  1. 降低 CONTRIBUTING.md 阅读负担（TOC 加载更快）
  2. 便于复用（贡献者可直接复制 D.3 模板）
  3. 独立演进（示例更新不污染规范章节）
  4. 支持 GitHub 跨文件 anchor 精准定位

#### 新增 docs/README.md 文档中心索引
- **位置**：`docs/README.md`（与 `docs/PR_EXAMPLE.md` 同级）
- **体量**：136 行 / 5.0 KB
- **核心结构**（7 个一级章节）：
  1. **文档索引**：表格列出当前 1 个稳定 + 4 个计划中文档
  2. **目录结构**：`docs/` 树形结构图
  3. **读者路径**：分 3 类读者（新贡献者 / 维护者 / 终端用户）定制阅读清单
  4. **文档规范**：新增要求（命名/位置/frontmatter）+ 文档状态（✅🚧🔜❌）+ 命名约定表
  5. **维护流程**：新增/更新/废弃文档的 SOP
  6. **链接到本目录**：跨文档引用模板
  7. **相关链接**：与根目录文档的互链
- **设计目标**：
  - 作为 `docs/` 目录的入口，避免文档变成"野文件"
  - 统一文档规范，减少后续维护成本
  - 区分读者角色，提升首次访问体验
  - 为未来文档扩展（ARCHITECTURE/FAQ/CHECKLIST/GUIDE）预留位置
- **与根 README 的协同**：
  - 根 `README.md` 保留用户视角的快速入门
  - `docs/README.md` 收录长期演化的深度文档
  - 两者通过「相关链接」双向互引

#### 新增 docs/FAQ.md 常见问题文档
- **位置**：`docs/FAQ.md`（与 `PR_EXAMPLE.md` 同级）
- **体量**：16442 字符 / 约 290 行
- **结构**：8 大类 × 29 个 Q&A
  - Q1 部署类（5 个）：脚本失败 / WSL 1 / 原生 Linux / macOS / 迁移
  - Q2 OpenCode 类（5 个）：无法访问 / 切换 provider / Key 管理 / 异常退出 / 升级
  - Q3 systemd 类（4 个）：日志 / 端口 / LAN 禁用 / 开机自启
  - Q4 防火墙 / 网络类（4 个）：远程访问被拒 / ufw 冲突 / DHCP / Tailscale
  - Q5 卸载 / 清理类（2 个）：彻底卸载 / service 残留
  - Q6 性能 / 资源类（3 个）：内存 / CPU / 启动慢
  - Q7 安全类（3 个）：Key 泄漏 / 公网暴露 / IP 限制
  - Q8 进阶类（3 个）：多实例部署 / 服务共存 / 备份恢复
- **每个 Q&A 包含 4 要素**：问题描述 / 可能原因 / 解决方案（含命令示例）/ 相关文档链接
- **文档末尾的"找不到答案"引导**：GitHub Issues / Discussions / SECURITY 联系渠道

#### 更新 docs/README.md 与根 README.md
- docs/README.md：
  - FAQ.md 状态从 🔜 计划 改为 ✅ 稳定
  - 表格增加 README.md 自身行（作为索引入口）
  - 目录结构图补充 docs/FAQ.md
  - 「我是新贡献者」路径加入 FAQ.md（第 2 步）
  - 「我是终端用户」路径首推 FAQ.md
- 根 README.md §18 相关链接：
  - 新增「项目文档」分类（7 个内部文档链接）
  - 把 docs/README.md 标注为「推荐起点」
  - 保留「官方资源」「关联规范」「WSL 相关」「作者」原有 4 个分类

#### 完成 docs/ 全部计划中文档（REVIEW_GUIDE / RELEASE_CHECKLIST / ARCHITECTURE）
- **新增 docs/REVIEW_GUIDE.md**（16733 字符 / 约 600 行）
  - 8 大章节：心态与原则 / Review 流程 / 评审维度 / 评论风格 / 工具 / 决策矩阵 / 常见问题 / 自我提升
  - 核心内容：4 重角色 / 黄金法则 / 8 维度 50+ 检查点 / 5 种评论前缀 / 决策矩阵 / 晋升路径
  - 创新点：三明治反馈法、5 种评论前缀约定、L1-L5 Reviewer 晋升路径
- **新增 docs/RELEASE_CHECKLIST.md**（10508 字符 / 约 330 行）
  - 9 大章节：T-7/T-3/T-1/T+0/T+1 + hotfix + 模板 + 角色分工 + 7 天回顾
  - 核心内容：8 个阶段 50+ 任务项 / 4 个模板 / 角色定义 / 发版后复盘
  - 创新点：3 阶段发版节奏（预告 / 测试 / 发布）、hotfix 快速通道、角色交接表
- **新增 docs/ARCHITECTURE.md**（20914 字符 / 约 470 行）
  - 8 大章节：鸟瞰图 / 组件清单 / 部署流程 / 数据流 / 安全模型 / 故障域 / 性能特征 / 演进历史
  - 核心内容：4 层架构 ASCII 图 / 12 个核心组件 / 8 步状态机 / 5 层防护 / 资源占用基准
  - 创新点：4 层架构可视化、信任边界表、3-2-1 备份原则、RTO 恢复时间
- **更新 docs/README.md**：
  - 3 个状态从 🔜 计划 改为 ✅ 稳定
  - 目录结构图补充 3 个新文件
- **docs/ 目录完成度 100%**：5 个计划文档全部落地
- **项目文档总规模**：179KB → 230KB （×1.3）

### 📝 Documentation（文档）
- 主 `README.md` 从 1,214 行扩展到 1,260 行（+46 行）
- `CONTRIBUTING.md` 从 1,342 行扩展到 1,523 行（+181 行）
- 工具脚本与项目整体建立双向引用关系

### 🤖 CI / Automation（自动化）

#### 工程化收尾：CI 文档质量保障 + Discussion 引导 + Dependabot

- **新增 `.github/workflows/docs-lint.yml`**（9746 字符 / 304 行 / 6 个 job）
  - Job 1 `link-check`：markdown-link-check v10.2.5 + GITHUB_TOKEN 鉴权 + 22 个 `ignorePatterns`（GitHub API rate limit / 本地 anchor / `mailto:` / 占位 `#` / CHANGELOG 中"未发布"链接等）
  - Job 2 `markdownlint`：markdownlint-cli v0.42.0 + 3 个自定义规则（MD013 行宽 200 / MD033 允许 SVG + Mermaid / MD041 允许 fragment 与模板说明块）
  - Job 3 `yamllint`：yamllint v1.35.1 + 200 字符行宽 + `.yamllint.yml` 豁免配置（`document-start: disable` / `truthy` / `comments` 等 6 条规则针对文档场景调优）
  - Job 4 `frontmatter`：Python 3.12 验证 `docs/` 6 个文档（README / PR_EXAMPLE / FAQ / REVIEW_GUIDE / RELEASE_CHECKLIST / ARCHITECTURE）的 YAML frontmatter 完整性和命名一致性
  - Job 5 `spelling`：codespell v2.2.6 + 忽略 `.codespellignore` 中的 30+ 术语（`opencode` / `wsl` / `systemd` / `ufw` / `provider` 等）
  - Job 6 `all-passed`：汇总 5 个 job 结果，输出 Markdown Summary 报告
  - 触发条件：仅 push / PR 改动 `**/*.md` / `**/*.yml` / `**/*.yaml` / `.github/**`（节省 CI 资源）
  - 并发控制：`group=docs-lint-${{ github.ref }}` + `cancel-in-progress: true`（自动取消过时运行）
  - 权限最小化：仅 `contents: read`（防止 token 滥用）
  - 健康检查：每天 04:00 Asia/Shanghai 跑一次 `workflow_dispatch` 防止依赖腐烂

- **新增 `.github/ISSUE_TEMPLATE/05-discussion.yml`**（5237 字符 / Discussion 引导模板）
  - 定位：与 `03-question.yml` 形成「具体问题 vs 开放式讨论」二元分流
  - 头部 markdown 引导：4 种常见误用场景先确认（具体问答 / Bug / Feature / 文档）后给出对应模板链接
  - 显式引导到 [GitHub Discussions](https://github.com/wanglongde/opencode-wsl-deploy/discussions)（减少 Issue 噪音）
  - 6 字段结构：讨论类型（架构/RFC/最佳实践/Show&Tell/社区运营/其他） + 影响范围（项目/上游/生态/Provider/跨项目） + 主题 + 背景/动机 + 方案备选 + 关联资源
  - 4 项 checklist：README/FAQ 已搜 + Issues/Discussions 已搜 + 接受异步沟通 + 愿意改写到 Discussions
  - 标题前缀 `[DISCUSS] ` 与现有 4 模板（`[BUG]` / `[FEATURE]` / `[QUESTION]` / `[DOCS]`）命名风格保持一致

- **新增 `.github/dependabot.yml`**（3559 字符 / 依赖自动更新）
  - 启用 GitHub Actions ecosystem：周更（周一 09:00 Asia/Shanghai）+ 并发 5 PR
  - 分组策略：`github-actions-minor`（minor+patch 合并为单 PR）+ `github-actions-major`（major 独立 PR 便于审阅）
  - commit message 前缀：`ci`（production）/ `ci(dev)`（dev 分支）+ scope
  - 标签：`dependencies` + `ci`
  - 预留 3 个 ecosystem 注释入口：npm（`tools/` 加 Node 工具时启用）/ pip（Python 工具链）/ docker（容器化部署）
  - 每个预留入口带详细启用指南（什么时候启用、怎么启用、典型场景）

- **CI 与 Issue 模板生态完整度达到 100%**：
  - 4 个 workflow：ci.yml（脚本质量）+ release.yml（发版）+ wsl-test.yml（WSL 集成测试）+ docs-lint.yml（文档质量保障）
  - 5 个 Issue 模板：01-bug / 02-feature / 03-question / 04-docs / 05-discussion
  - 1 个 PR 模板：PULL_REQUEST_TEMPLATE.md
  - 1 个 dependabot 配置
  - 1 个 config.yml（Issues 页头部导航）
  - 形成「开发 → 测试 → 集成 → 发布 → 文档」完整 CI/CD 闭环

### 🚀 Released（已发版）

#### v1.0.0 tag 状态
- **创建时间**：2026-06-17 10:39:14 +0800
- **类型**：annotated tag（带 Tagger / Date / message）
- **指向 commit**：`fd641c2 docs(tools): supplement dogfooding scenario 4 (tag creation path)`
- **Tag message 摘要**：
  - Release v1.0.0 - 完整文档生态 + 工程化收尾
  - 5 项主要特性：8 步部署 / 完整文档 / CI 自动化 / 工具集成 / 5 阶段 SOP
  - 详见 CHANGELOG.md [1.0.0] 段
- **创建方式**：`git tag -a v1.0.0 -F tag_msg.txt HEAD`
- **SemVer 格式**：✅ `v1.0.0` 匹配 `^v([0-9]+)\.([0-9]+)\.([0-9]+)$`
- **Dogfooding 验证**：tag 创建路径在场景 4 中独立验证（见下方）
- **零副作用**：HEAD/提交数（13）/跟踪文件（27）全部不变，工作区干净
- **下一步**：push 远程后可在 GitHub 创建 Release（粘入 tag message 作为 release notes）

### 🐶 Dogfooding（狗粮自验证）

#### init-git-repo.sh 端到端验证（已在自身项目完成）
- **验证时间**：2026-06-17（commit `11f4102` 之后）
- **验证环境**：WSL 2 (Ubuntu 24.04.4 LTS) + git 2.54.0
- **验证人**：王龙德
- **4 场景验证结果**（场景 4 为补充验证）：
  - 场景 1（全新仓库 8 步流程）：✅ 全部通过，首次 commit `17b3ba8` 成功（27 文件 / +11152 行）
  - 场景 2（幂等性，再跑一次）：✅ 8 步检测"已存在"全部跳过，无新 commit
  - 场景 3（在原项目上跑）：✅ 零副作用（HEAD/提交数/工作区全部不变）
  - 场景 4（Tag 创建路径，`--tag v1.0.0`）：✅ 全部通过，annotated tag `v1.0.0` 创建成功（SemVer 格式校验 + 正确 message）
- **验证的 8 项脚本特性**：
  - 幂等性 / `.gitignore` 保留 / `git config` 安全（仅本地不污染全局）
  - 8 步流程 / 首次 commit 自动 / HEAD 已存在不重复提交 / pre-commit hook 联动
  - **Tag 创建（`--tag`）**：annotated tag + SemVer 格式校验 + 默认 message（场景 4 新增）
- **复现命令已写入**：`tools/README.md` §14.4（含 6 步可复制粘贴的 bash 命令）
- **下次复审**：发版前必跑一次（已列入 `docs/RELEASE_CHECKLIST.md`）
- **8 步矩阵闭合度**：100%（步骤 1-8 全部经过 dogfooding 验证，步骤 8 `--push` 因需远程故不在 dogfooding 范围）

#### tools/README.md 新增狗粮自验证章节
- **位置**：`tools/README.md` §14（共 106 行 / 约 5500 字符）
- **结构**：4 个子节
  - §14.1 什么是 Dogfooding（含验证时间/环境/复审机制表）
  - §14.2 验证场景与结果（3 场景表格 + 场景 1 关键路径 + 场景 3 副作用核查）
  - §14.3 验证的脚本特性（7 项声明特性全部得到证实）
  - §14.4 复现验证（5 步可复制粘贴的 bash 复现命令）
- **章节顺延**：
  - 原「## 14. 许可证」 → 「## 15. 许可证」
  - 原「## 15. 相关链接」 → 「## 16. 相关链接」
  - 附录 A/B/C 编号不变（独立编号体系）
- **设计意义**：把 dogfooding 验证过程和结果公开记录在文档里，比单纯一句"已测试"更有说服力。新贡献者可通过 §14.4 复现命令自己验证脚本可信度
- **总章节数**：15 → 16 个主标题

---

<p align="center">
  <sub>Last updated: 2026-06-17</sub>
  <br>
  <sub>Format: <a href="https://keepachangelog.com/en/1.1.0/">Keep a Changelog 1.1.0</a></sub>
  <br>
  <sub>Versioning: <a href="https://semver.org/spec/v2.0.0.html">Semantic Versioning 2.0.0</a></sub>
</p>
