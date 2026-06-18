# Contributing to OpenCode WSL Deploy

> 🎉 首先，感谢你考虑为本项目做出贡献！
>
> 无论是 1 行 typo 修复、1 个新 provider 支持、还是 1 篇文档改进，每一份贡献都让这个项目变得更好。
>
> 本文档将引导你完成贡献的全过程，预计阅读时间 10 分钟。

[English](#) · [简体中文](#) · [繁體中文](#) · [日本語](#) · [한국어](#)

---

## 目录

- [🌟 致贡献者](#-致贡献者)
- [📜 行为准则](#-行为准则)
- [🤝 我能怎么贡献？](#-我能怎么贡献)
- [🛠️ 开发环境搭建](#️-开发环境搭建)
- [📁 项目结构](#-项目结构)
- [🔄 开发流程](#-开发流程)
- [📐 代码规范](#-代码规范)
- [📝 提交规范 (Conventional Commits)](#-提交规范-conventional-commits)
- [🔀 Pull Request 流程](#-pull-request-流程)
- [📋 PR 提交规范](#-pr-提交规范)
- [🐛 Issue 模板](#-issue-模板)
- [📋 CHANGELOG 规范](#-changelog-规范)
- [✅ 测试要求](#-测试要求)
- [📚 文档要求](#-文档要求)
- [🧰 提交工具脚本 (tools/)](#-提交工具脚本-tools)
- [🚀 发布流程](#-发布流程)
- [💬 社区与帮助](#-社区与帮助)
- [⚖️ 许可证与贡献者协议](#️-许可证与贡献者协议)
- [🙏 致谢](#-致谢)

---

## 🌟 致贡献者

本项目由 [王龙德](https://github.com/wanglongde) 发起并维护，由 [WPS 灵犀](https://github.com/wps-lingxi) 提供 AI 协作支持。

我们欢迎所有形式的贡献，包括但不限于：

- 🐛 **报告 Bug** - 帮助我们发现并修复问题
- 💡 **提 Feature Request** - 建议新功能或改进
- 📝 **改进文档** - 修正 typo、补充示例、翻译
- 🔧 **提 PR** - 直接贡献代码
- 💬 **回答 Issue** - 帮助其他用户解决问题
- ⭐ **Star 本项目** - 让更多人看到这个项目
- 📢 **分享推荐** - 在社区/博客介绍

> 💪 **第一次贡献开源？** 非常欢迎！我们有 [good first issue](https://github.com/your/repo/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22) 标签的 Issue，专为新手准备。任何大小的贡献都受欢迎！

---

## 📜 行为准则

### 我们的承诺

为了营造一个开放、友好的环境，我们承诺：无论年龄、体型、残疾、种族、性别认同与表达、经验水平、国籍、个人形象、种族、宗教或性取向，所有参与者都能获得无骚扰的体验。

### 我们的标准

**积极行为** ✅：
- 使用友好和包容的语言
- 尊重不同的观点和经验
- 优雅地接受建设性批评
- 关注对社区最有利的事
- 对其他社区成员表示同理心

**不可接受行为** ❌：
- 使用性别化语言或图像、性暗示
- 挑衅、侮辱/贬损评论、人身攻击
- 公开或私下骚扰
- 未经许可发布他人私人信息
- 其他在专业场合被认为不当的行为

### 举报

如遇违反行为准则的情况，请联系项目维护者：wanglongde@hotmail.com。所有投诉都会被审查和调查。

---

## 🤝 我能怎么贡献？

### 2.1 🐛 报告 Bug

发现 Bug？请帮我们写一个高质量的 Bug Report：

1. **先搜索**：[GitHub Issues](https://github.com/your/repo/issues) 看看是否已有人报告
2. **确认最新版本**：在最新版本上仍能复现
3. **使用 Bug Report 模板**：见 [§8.1](#81-bug-report)
4. **包含关键信息**：
   - WSL 版本（`wsl.exe --status`）
   - Ubuntu 版本（`lsb_release -a`）
   - OpenCode 版本（`opencode --version`）
   - 复现步骤
   - 期望行为 vs 实际行为
   - 错误日志（`sudo journalctl -u opencode.service -n 50`）

**示例**：

```markdown
## 环境
- WSL: 2.0.9 (Microsoft 2.7.8.0)
- Ubuntu: 24.04.4 LTS
- OpenCode: 1.17.7
- 脚本版本: v1.0.0

## 复现步骤
1. 跑 `~/bin/setup-opencode-wsl.sh -p anthropic`
2. 服务启动失败

## 期望行为
服务正常 active (running)

## 实际行为
status=1/FAILURE，日志显示 "Unrecognized key: editor"

## 错误日志
\`\`\`
Jun 17 07:53:30 Y7000wldcn opencode[944]: Error: Configuration is invalid
Jun 17 07:53:30 Y7000wldcn opencode[944]: ↳ Unrecognized key: editor
\`\`\`
```

### 2.2 💡 提 Feature Request

有好点子？告诉我们：

1. **先搜索**：确保没提过
2. **使用 Feature 模板**：见 [§8.2](#82-feature-request)
3. **说明为什么需要**：
   - 你想解决什么问题？
   - 目标用户是谁？
   - 有什么替代方案？
   - 这个改动会影响哪些现有功能？

**示例**：

```markdown
## 概述
希望在部署时支持自动安装 OpenCode Desktop (.deb)

## 动机
当前用户需要手动下载 .deb 安装，
希望脚本能一键完成

## 方案
新增 `--desktop` 参数
- 0: 不装（默认）
- 1: 装 .deb
- auto: 检测 WSLg 是否启用

## 替代方案
- 提供单独的 install-desktop.sh
- 在 README 中加手动安装步骤
```

### 2.3 📝 改进文档

文档贡献**同样重要**：

- 修正 typo / 语法错误
- 补充缺失的示例
- 翻译成其他语言（i18n 路线图）
- 改进 FAQ（回答社区常见问题）
- 增加示意图 / GIF 演示

直接 PR 修改 `README.md`、`CHANGELOG.md`、`CONTRIBUTING.md` 即可。

### 2.4 🔧 提 PR

直接贡献代码：

1. Fork 仓库
2. 创建 feature 分支（`git checkout -b feature/amazing-feature`）
3. 编码 + 测试
4. 提 PR（见 [§9](#-pull-request-流程)）

### 2.5 💬 回答 Issue

在 Issues 区帮助其他用户：

- 复现别人报告的 Bug
- 提供变通方案（workaround）
- 补充缺失的复现信息

---

## 🛠️ 开发环境搭建

### 3.1 前置要求

| 工具 | 版本 | 用途 |
|---|---|---|
| **WSL 2** | Ubuntu 24.04 LTS | 主要开发与测试环境 |
| **Git** | ≥ 2.30 | 版本控制 |
| **ShellCheck** | 最新 | 静态分析 |
| **shfmt** | 最新（可选） | 代码格式化 |
| **Python 3** | ≥ 3.6 | 仅用于 JSON 合并 |
| **GitHub 账号** | - | Fork / PR |

### 3.2 本地搭建

```bash
# 1) Fork 仓库（在 GitHub 网页操作）

# 2) 克隆你的 fork
git clone https://github.com/<你的用户名>/opencode-wsl-deploy.git
cd opencode-wsl-deploy

# 3) 添加上游 remote
git remote add upstream https://github.com/<原作者>/opencode-wsl-deploy.git

# 4) 装 ShellCheck（Ubuntu/Debian）
sudo apt-get update
sudo apt-get install -y shellcheck

# 5) 装 shfmt（可选）
curl -sS https://webi.sh/shfmt | sh

# 6) 让脚本可执行
chmod +x setup-opencode-wsl.sh

# 7) 验证
bash -n setup-opencode-wsl.sh && echo "✓ 语法 OK"
shellcheck setup-opencode-wsl.sh && echo "✓ ShellCheck OK"
```

### 3.3 跑本地测试

```bash
# 1) 语法检查
bash -n setup-opencode-wsl.sh

# 2) ShellCheck
shellcheck setup-opencode-wsl.sh

# 3) 帮助输出
./setup-opencode-wsl.sh --help

# 4) 在你已部署环境跑（验证幂等性）
./setup-opencode-wsl.sh --no-smoke

# 5) 卸载测试
./setup-opencode-wsl.sh --uninstall

# 6) 完整测试（CI 会跑）
#    - lint: bash -n + shellcheck + secret scan
#    - help: --help 验证
#    - integration: 多 Ubuntu 版本 + 2 种模式
#    - docs: README + CHANGELOG 检查
```

### 3.4 用 Docker 跑测试（无需 WSL）

```bash
# 跑 Ubuntu 24.04 容器, 测脚本兼容性
docker run -it --rm \
  -v "$PWD":/workspace \
  -w /workspace \
  ubuntu:24.04 bash -c "
    apt-get update && \
    apt-get install -y curl python3 sudo git && \
    bash setup-opencode-wsl.sh --no-systemd --no-firewall --no-smoke
  "
```

---

## 📁 项目结构

```
opencode-wsl-deploy/
├── setup-opencode-wsl.sh         # 核心脚本 (755 行)
├── README.md                      # 用户文档 (1,214 行)
├── CHANGELOG.md                   # 变更日志 (Keep a Changelog 1.1.0)
├── CONTRIBUTING.md                # 本文件
├── LICENSE                        # MIT 许可证
└── .github/
    └── workflows/
        ├── ci.yml                 # 主 CI (7 jobs)
        ├── release.yml            # 发布流程 (3 jobs)
        └── wsl-test.yml           # WSL 真实环境测试
```

### 文件职责

| 文件 | 修改频率 | 评审重点 |
|---|---|---|
| `setup-opencode-wsl.sh` | 中 | ShellCheck 0 警告、幂等性、错误处理 |
| `README.md` | 高 | 用户视角、易读性、示例可执行 |
| `CHANGELOG.md` | 每次 PR | 符合 Keep a Changelog 规范 |
| `CONTRIBUTING.md` | 低 | 流程清晰、示例完整 |
| `.github/workflows/*.yml` | 中 | YAML 合法、jobs 命名规范 |

---

## 🔄 开发流程

### 4.1 创建分支

```bash
# 同步上游
git fetch upstream
git checkout main
git merge upstream/main

# 创建 feature 分支（命名规范见下表）
git checkout -b feature/add-anthropic-provider
```

| 分支类型 | 命名 | 示例 |
|---|---|---|
| 新功能 | `feature/<short-desc>` | `feature/add-anthropic-provider` |
| Bug 修复 | `fix/<issue-num>-<short-desc>` | `fix-42-inotify-config` |
| 文档 | `docs/<short-desc>` | `docs/add-docker-section` |
| 重构 | `refactor/<short-desc>` | `refactor-extract-paths` |
| 测试 | `test/<short-desc>` | `test-add-ubuntu-22-matrix` |
| CI | `ci/<short-desc>` | `ci-add-codespell-job` |

### 4.2 编码

参考 [§7 代码规范](#-代码规范)。

### 4.3 测试

修改后**必须**通过：

```bash
✓ bash -n setup-opencode-wsl.sh        # 语法
✓ shellcheck setup-opencode-wsl.sh    # 静态分析
✓ ./setup-opencode-wsl.sh --help      # 帮助
✓ 幂等性: 跑 2 次验证
✓ JSON 验证: python3 -c "import json; json.load(open('$HOME/.config/opencode/opencode.json'))"
```

### 4.4 提交

```bash
git add <files>
git commit -m "feat(provider): add Anthropic Claude provider support"
# 详细格式见 §6
```

---

## 📐 代码规范

### 5.1 Bash 风格

#### 基础设置

脚本**必须**以以下开头：

```bash
#!/usr/bin/env bash
set -euo pipefail
```

| 选项 | 作用 |
|---|---|
| `-e` | 遇错即停（errexit） |
| `-u` | 未定义变量即错（nounset） |
| `-o pipefail` | pipeline 中任一命令失败即整个失败 |
| `-E` | （可选）trap ERR 继承到子 shell |

#### 缩进

**4 空格**，不用 tab。

```bash
# ✓ 好
if [[ -f "$file" ]]; then
    log "File exists"
    process_file "$file"
fi

# ✗ 差
if [ -f "$file" ]; then
  echo "File exists"
fi
```

#### 引号

**双引号**包裹变量，`$()` 而非反引号。

```bash
# ✓ 好
name="world"
echo "Hello, ${name}!"
result=$(command -v opencode)

# ✗ 差
echo 'Hello, $name!'
result=`command -v opencode`
```

#### 条件测试

优先 `[[ ]]`（bash 扩展）而非 `[ ]`（POSIX）。

```bash
# ✓ 好
if [[ -f "$file" && -r "$file" ]]; then
    ...
fi

# ✗ 差
if [ -f "$file" -a -r "$file" ]; then
    ...
fi
```

### 5.2 函数组织

#### 命名

**snake_case**，动词开头。

```bash
# ✓ 好
step_check()           # 步骤函数: step_*
detect_lan_cidr()      # 工具函数: 动词_宾语
merge_json()           # 操作_对象
backup_file()          # 动作_目标

# ✗ 差
stepCheck()            # 驼峰（不一致）
do_check()             # do_ 前缀冗余
check()                # 不够具体
```

#### 顺序

```bash
# 1) 常量（readonly）
# 2) 全局变量
# 3) 工具函数（helper）
# 4) 步骤函数（step_*）
# 5) 主流程

readonly SCRIPT_NAME="$(basename "$0")"
DEFAULT_PORT=4096

# 工具函数
log()  { ... }
ok()   { ... }
warn() { ... }
err()  { ... }
die()  { ... }
command_exists() { ... }

# 步骤函数
step_check() { ... }
step_install() { ... }
# ...

# 主流程
parse_args "$@"
step_check
step_install
```

#### 函数大小

- 每个函数 **< 80 行**
- 单一职责
- 超过 80 行的函数应该拆分

#### 局部变量

函数内变量**必须** `local`：

```bash
step_install() {
    local oc_bin
    local config_dir="$HOME/.config/opencode"

    oc_bin=$(command -v opencode)
    # ...
}
```

### 5.3 命名约定

| 类型 | 约定 | 示例 |
|---|---|---|
| 脚本级常量 | `UPPER_SNAKE_CASE` + `readonly` | `readonly SCRIPT_NAME` |
| 全局变量 | `UPPER_SNAKE_CASE` | `PROVIDERS="deepseek"` |
| 局部变量 | `lower_snake_case` | `local oc_bin` |
| 函数名 | `lower_snake_case` | `step_install` |
| 私有函数（前缀 `_`） | `_lower_snake_case` | `_log_color` |
| 配置文件路径 | `OC_*_PATH` | `OC_CONFIG_DIR` |
| Service 名 | `<name>.service` | `opencode.service` |

### 5.4 注释规范

#### 函数头注释

每个函数**应有**简短说明（可选 verbose 模式）：

```bash
# 备份文件（幂等：同次运行只生成一次）
backup_file() {
    local f="$1"
    [[ -f "$f" ]] || return 0
    local backup="${f}.bak.${BACKUP_TIMESTAMP}"
    if ! ls "${f}".bak.* >/dev/null 2>&1; then
        cp "$f" "$backup"
        log "  备份: ${backup}"
    fi
}
```

#### 行内注释

解释"为什么"而非"是什么"：

```bash
# ✓ 好
# 用 -L 1 限制深度, 避免死循环遍历深层目录
find -L . -maxdepth 1 -type d

# ✗ 差
# 找目录
find . -type d
```

#### TODO/FIXME 标记

```bash
# TODO(username): 实现 Anthropic provider
# FIXME: systemd 启动超时时间太短
# HACK: 临时绕过 WSL bug
```

### 5.5 错误处理

#### die 模式

```bash
# ✓ 好: 明确错误信息 + 退出码
die() {
    err "$*"
    exit 1
}

command_exists node || die "node 未安装，请先装 Node.js"
```

#### 期望失败的命令

```bash
# 期望失败的命令用 || true
rm -f /tmp/maybe-not-exists || true

# 或在前面声明
{ rm -f /tmp/file; } 2>/dev/null || true
```

#### 错误信息

- 用户能看懂的语言（避免内部行号、堆栈）
- 提供解决方案

```bash
# ✓ 好
err "opencode 未在 PATH 中。请先运行 'npm i -g opencode-ai' 或在 --help 中查看安装说明。"

# ✗ 差
err "command not found: 127"
```

### 5.6 颜色与输出

#### 颜色常量

```bash
if [[ -t 1 ]]; then
    C_RED=$'\033[0;31m'
    C_GRN=$'\033[0;32m'
    C_YEL=$'\033[0;33m'
    C_BLU=$'\033[0;34m'
    C_RST=$'\033[0m'
else
    C_RED=""; C_GRN=""; C_YEL=""; C_BLU=""; C_RST=""
fi
```

#### 输出函数

统一使用 4 个日志函数：

```bash
log()  { echo "${C_BLU}[*]${C_RST} $*"; }    # 信息
ok()   { echo "${C_GRN}[✓]${C_RST} $*"; }    # 成功
warn() { echo "${C_YEL}[!]${C_RST} $*" >&2; } # 警告（stderr）
err()  { echo "${C_RED}[✗]${C_RST} $*" >&2; } # 错误（stderr）
```

**规则**：
- `log/ok` → stdout（管道友好）
- `warn/err` → stderr（分离正常输出和错误）

### 5.7 安全

#### 不要硬编码密钥

```bash
# ✗ 差
apiKey="sk-abc123..."

# ✓ 好
apiKey="{env:DEEPSEEK_API_KEY}"
# 实际值从环境变量读
```

#### 危险命令需确认

```bash
# ✓ 好: 限制范围 + 询问
rm -rf "$BACKUP_DIR/old-data/"  # 限定子目录

# ✗ 差: 无限定 + 无确认
rm -rf /
```

#### 路径用引号

```bash
# ✓ 好
rm -f "$HOME/.config/opencode/opencode.json"

# ✗ 差: 路径含空格会错
rm -f $HOME/.config/opencode/opencode.json
```

#### sudo 最小化

```bash
# ✓ 好: 一次性 sudo
sudo_run() {
    if [[ $EUID -eq 0 ]]; then "$@"
    else sudo "$@"
    fi
}

sudo_run systemctl daemon-reload
sudo_run systemctl restart opencode.service

# ✗ 差: 每次都 sudo
sudo systemctl daemon-reload
sudo systemctl restart opencode.service
```

---

## 📝 提交规范 (Conventional Commits)

我们采用 [Conventional Commits 1.0.0](https://www.conventionalcommits.org/) 规范。

### 6.1 格式

```
<type>(<scope>): <subject>

<body>

<footer>
```

### 6.2 Type

| Type | 说明 | 示例 |
|---|---|---|
| `feat` | 新功能 | `feat(provider): add Anthropic Claude` |
| `fix` | Bug 修复 | `fix(systemd): handle env export prefix` |
| `docs` | 仅文档 | `docs(readme): add docker section` |
| `style` | 格式（不影响代码） | `style: shfmt format` |
| `refactor` | 重构（非新功能/非 bug） | `refactor: extract PATH setup` |
| `perf` | 性能优化 | `perf(json): use orjson if available` |
| `test` | 添加/修改测试 | `test: add idempotency check` |
| `chore` | 构建/CI/工具 | `chore(deps): bump opencode to 1.17.7` |
| `revert` | 撤销提交 | `revert: feat(provider): add X` |

### 6.3 Scope

| Scope | 范围 |
|---|---|
| `provider` | LLM provider 相关 |
| `systemd` | systemd service |
| `firewall` / `ufw` | 防火墙 |
| `install` | 安装步骤 |
| `config` | 配置文件 |
| `cli` | 命令行参数 |
| `readme` | README |
| `changelog` | CHANGELOG |
| `ci` | GitHub Actions |
| `deps` | 依赖 |

### 6.4 Subject

- 小写开头
- 不用句末标点
- 祈使语气（"add" 而非 "added"）
- ≤ 50 字符

### 6.5 Body（可选）

- 解释"为什么"而非"是什么"
- 72 字符换行
- 与 subject 间空一行

### 6.6 Footer（可选）

- `BREAKING CHANGE: <说明>`
- `Closes #123`
- `Refs #456`

### 6.7 完整示例

```bash
# 新功能
git commit -m "feat(provider): add Anthropic Claude support

Adds \`anthropic\` provider via \`ANTHROPIC_API_KEY\` env var.
Default model: claude-sonnet-4-5.

Closes #42"

# Bug 修复
git commit -m "fix(systemd): convert shell env format to systemd format

systemd EnvironmentFile does not accept 'export KEY=...' shell
syntax. Now we strip the prefix and use KEY=... format.

Fixes #55"

# 破坏性变更
git commit -m "feat(cli)!: rename --no-firewall to --skip-ufw

BREAKING CHANGE: --no-firewall is replaced by --skip-ufw.
Update your CI scripts accordingly.

Migration:
  ./setup-opencode-wsl.sh --no-firewall
  →
  ./setup-opencode-wsl.sh --skip-ufw"
```

---

## 🔀 Pull Request 流程

### 7.1 提 PR 前 checklist

在提 PR 前，**确保**：

- [ ] 代码通过 `bash -n` 语法检查
- [ ] 代码通过 `shellcheck`（默认 severity）
- [ ] 代码通过 `shellcheck --severity=warning`（严格）
- [ ] 没有硬编码密钥
- [ ] 没有引入新的 shellcheck 警告
- [ ] 幂等性测试通过（跑 2 次）
- [ ] `--help` 输出正常
- [ ] README 中相关章节已更新
- [ ] CHANGELOG.md `[Unreleased]` 区块已追加你的改动
- [ ] 提交信息符合 Conventional Commits
- [ ] 分支已 rebase 到最新的 main

### 7.2 创建 PR

```bash
# 1) 推分支
git push origin feature/amazing-feature

# 2) 在 GitHub 网页提 PR
#    - Title 遵循 Conventional Commits
#    - 描述填写 PR 模板
#    - 关联 Issue (Fixes #123)
```

### 7.3 PR 标题格式

```
<type>(<scope>): <subject>
```

**示例**：

- ✅ `feat(provider): add Anthropic Claude support`
- ✅ `fix(systemd): handle env export prefix`
- ✅ `docs(readme): add Docker sandbox section`
- ❌ `Update README`
- ❌ `Bug fix`
- ❌ `feat: add stuff`

### 7.4 PR 描述模板

```markdown
## 改动类型
<!-- 勾选一项 -->
- [ ] 新功能 (feat)
- [ ] Bug 修复 (fix)
- [ ] 文档改进 (docs)
- [ ] 重构 (refactor)
- [ ] CI / 构建 (ci/chore)

## 改动说明
<!-- 1-3 句话说明这个 PR 做了什么 -->

## 关联 Issue
<!-- 关联的 Issue 编号 -->
Fixes #
Refs #

## 测试
<!-- 描述你是怎么测试的 -->
- [ ] 跑过 `./setup-opencode-wsl.sh --help`
- [ ] 跑过幂等性测试 (2 次)
- [ ] 跑过 ShellCheck
- [ ] 在真实 WSL 环境测试

## 截图 / 日志（如适用）
<!-- 粘贴输出或截图 -->

## Checklist
- [ ] 代码符合代码规范
- [ ] 已更新 README 相关章节
- [ ] 已追加 CHANGELOG `[Unreleased]`
- [ ] 提交信息符合 Conventional Commits
```

### 7.5 Review 流程

1. **自动检查**：CI 跑完所有 job 必须通过
2. **Maintainer Review**：至少 1 位维护者 approve
3. **修改**：根据 review 意见修改
4. **Squash & Merge**：用 "Squash and merge" 合并（保持 main 历史整洁）
5. **删除分支**：合并后删除源分支

### 7.6 Review SLA

- 🟢 **PR 响应**：1-3 个工作日
- 🟡 **Review 完成**：3-7 个工作日
- 🔴 **超过 14 天无响应**：可 ping 维护者

### 7.7 合并标准

| 维度 | 要求 |
|---|---|
| CI | 全部 job 通过 |
| ShellCheck | 0 警告 |
| Bash 语法 | 0 错误 |
| 幂等性 | 2 次跑都成功 |
| 文档 | 同步更新 |
| CHANGELOG | 已追加 |
| Review | 至少 1 个 approve |
| 兼容性 | 不破坏现有用户配置（除非有 BREAKING CHANGE 标记） |

---

## 📋 PR 提交规范

> 本章是 §9 Pull Request 流程的**配套规范**：§9 讲**什么时候做什么**（流程），
> 本章讲**提交时必须遵守的硬性规则**（规范）。两者互补，建议一并阅读。

**配套实操示例**：完整 PR 提交流程见独立文件 [**docs/PR_EXAMPLE.md**](docs/PR_EXAMPLE.md)（原附录 D，已拆分）。
### 8.1 📦 PR 大小控制（Atomic PR）

**一个 PR 只做一件事**，便于 Review、减少冲突、加速合并。

| 维度 | 建议值 | 上限 |
|------|--------|------|
| 改动文件数 | < 10 | 20 |
| 改动行数 | < 200 | 400（不含锁文件 / vendor） |
| 涉及模块 | 1 个 | 2 个 |
| 解决问题数 | 1 | 1（多问题拆多 PR） |

**巨型 PR 处理**：
1. 先在 Issue 中说明需要拆分
2. 用 stacked PR / 依赖 PR 模式拆分（见 §8.9）
3. 每个子 PR 单独 Review & 合并
4. 用 `git log --first-parent` 验证拆分合理性

### 8.2 ✏️ PR 标题规范

PR 标题 = Commit 标题格式（继承 §6.1）：

```
<type>(<scope>): <subject>
```

**Subject 硬性要求**：
- 长度 ≤ **50 字符**（含 type + scope）
- 动词开头，使用祈使语气（Add / Fix / Refactor / Update）
- **首字母小写**（除专有名词外）
- **不加句号**
- 描述「**做了什么**」而非「为什么」

**Type 选择**（与 commit 规范对齐）：

| Type | 适用场景 |
|------|---------|
| `feat` | 新功能 |
| `fix` | Bug 修复 |
| `docs` | 仅文档变更 |
| `refactor` | 重构（无功能变化） |
| `perf` | 性能优化 |
| `test` | 仅测试 |
| `chore` | 杂项（CI / 依赖 / 工具） |
| `style` | 格式（空格 / 引号 / 分号） |
| `build` | 构建系统 / 依赖 |
| `ci` | CI 配置 |
| `revert` | 回滚 |

**示例**：

```markdown
# ✅ 推荐
feat(setup): support custom systemd service name
fix(scripts): handle missing /etc/os-release gracefully
docs(readme): clarify ufw rule priority

# ❌ 反例
Add new feature                # 太宽泛
feat: add some new things.     # 有句号
FEAT(SETUP): SUPPORT X        # 全大写（破坏 grep）
fix(setup) Add X               # 缺冒号
```
**示例**：[`docs/PR_EXAMPLE.md#D.2`](docs/PR_EXAMPLE.md#d2-pr-标题示例) 列出了 7 个推荐标题与 6 个反例。

### 8.3 📝 PR 描述必填项

PR 描述**至少包含 6 个段落**，按以下顺序：

```markdown
**模板**：[`docs/PR_EXAMPLE.md#D.3`](docs/PR_EXAMPLE.md#d3-pr-描述完整模板) 提供可 copy-paste 的完整 markdown 模板。
## 改动类型
<!-- Bug Fix / Feature / Refactor / Docs / Test / Chore / Performance / Style / Breaking -->

## 改动说明
### Why（为什么改）
<1-3 句话说明动机 / 解决什么问题>

### What（改了什么）
<列出关键变更点>

### How（怎么改的）
<关键技术决策 / 架构示意>

## 关联 Issue
- Fixes #123
- Refs #456
- Depends on #789

## 测试
- [ ] 本地 `setup-opencode-wsl.sh` 跑通
- [ ] ShellCheck 通过
- [ ] 加了 / 更新了单元测试
- [ ] 手动验证场景：<具体步骤>

## Checklist
- [ ] 遵循代码规范（§7）
- [ ] 同步更新文档（§14）
- [ ] 追加 CHANGELOG.md [Unreleased]（§10）
- [ ] CI 全部 job 通过
- [ ] 无遗留调试代码（`console.log` / `echo`）
- [ ] 无敏感信息（API Key / 密码 / 内部 URL）
```

**最小可接受版本**（紧急修复用）：至少填写「改动类型 + 改动说明 + 关联 Issue + 测试」4 段。

### 8.4 🔗 关联 Issue 语法

使用 GitHub 关键字（PR 合并时自动触发动作）：

| 关键字 | 行为 | 适用场景 |
|--------|------|---------|
| `Fixes #N` | 合并后**自动关闭** Issue | 修复了某 Bug |
| `Closes #N` | 同 `Fixes` | 同上（语义化偏好） |
| `Resolves #N` | 同 `Fixes` | 同上 |
| `Refs #N` | **不关闭**，仅引用 | 文档改进、相关讨论 |
| `Part of #N` | 引用父 Issue | Stacked PR（§8.9） |
| `Depends on #N` | 表达依赖 | 依赖某 PR 先合并 |
| `Blocked by #N` | 同 `Depends on` | 强调阻塞关系 |
| `See also #N` | 关联参考 | 相关但非阻塞 |

**多 Issue 写法**：

```markdown
Fixes #123, #124
Refs #100, #200
```

**跨仓库引用**：

```markdown
Fixes owner/repo#123
```

### 8.5 🔍 自我 Review（提 PR 前）

提 PR 前**必须自己先 Review 一遍**，避免在 CI 红的状态下浪费 Reviewer 时间。

**diff 走查清单**：

```bash
# 1. 看完整 diff
git diff main...HEAD

# 2. 看统计
git diff --stat main...HEAD

# 3. 找出潜在问题
git diff main...HEAD | grep -E '^\+' | grep -E 'TODO|FIXME|XXX|console.log|echo.*debug'
git diff main...HEAD | grep -E 'API_KEY|SECRET|PASSWORD|TOKEN'

# 4. 检查拼写
git diff main...HEAD | aspell list --lang=en

# 5. 看是否动了无关文件
git diff main...HEAD --name-only
```

**自检项**：
- [ ] 没有遗留调试代码（`set -x`、`echo debug`）
- [ ] 没有 `console.log` / `print` 调试输出
- [ ] 没有硬编码的 API Key / 密码 / 内部 URL
- [ ] 没有意外改动无关文件（空白行 / IDE 配置）
- [ ] 注释解释了**为什么**，不是**是什么**
- [ ] 错误处理覆盖了所有 `set -e` 会触发的路径
- [ ] 至少 1 次本地端到端跑通
**实战**：[`docs/PR_EXAMPLE.md#D.5`](docs/PR_EXAMPLE.md#d5-review-互动流程) 展示了完整的 Review 时间线与好/坏评论对比。

### 8.6 ✅ CI 强制要求

**所有 CI job 必须通过**才能合入 main。

| 失败原因 | 处理方式 |
|----------|---------|
| ShellCheck warning | 修复代码或加 `# shellcheck disable=SC...` 注释（附理由） |
| bash -n 错误 | 修复语法 |
| 测试失败 | 本地重现 → 修复 → force-push |
| 覆盖率下降 | 补充测试 / 申请豁免（需 maintainer 同意） |
| lint 格式 | 跑 `shfmt -w tools/` 自动修复 |

**禁止**：
- 使用 `[skip ci]` 或 `ci-skip` 跳过 CI
- 使用 `--admin` 强制合并 CI 红的状态
- 关闭 GitHub Branch Protection

**CI 红时的 5 步处理**：

1. 看 GitHub Actions 报错详情
2. 在本地复现（`act` 或本地跑相同命令）
3. 修复代码
4. `git add . && git commit --fixup=<原commit>` + `git push --force-with-lease`
5. CI 自动重跑
**实战**：[`docs/PR_EXAMPLE.md#D.6`](docs/PR_EXAMPLE.md#d6-ci-失败--修复--重推) 演示 ShellCheck 警告和测试失败的修复流程。

### 8.7 📝 Draft PR vs Ready for Review

| 状态 | 适用场景 | 何时切换 |
|------|---------|---------|
| **Draft** | WIP、寻求方向反馈、不希望立即合 | 自评完成 + CI 通过 + 描述齐全 |
| **Ready** | 提请 Reviewer 正式 Review | 切换时机：上述 3 项全满足 |

**Draft PR 的标注**：
- GitHub UI：「Convert to draft」按钮
- 标题前缀：`[WIP] ` 或 `draft: `（避免自动通知 Reviewer）

**不要做的事**：
- 长期停留在 Draft（超过 7 天）→ 主动 ping 维护者或关闭
- 在 Draft 状态下 `@` 多个 Reviewer 催促进度
- Draft 描述只写「WIP」无任何上下文

### 8.8 🔀 Rebase / Merge 策略

**提 PR 前 rebase 到最新 main**：

```bash
git fetch origin
git rebase origin/main
git push --force-with-lease
```

**合并策略选择**：

| 策略 | 适用场景 | 本项目默认 |
|------|---------|----------|
| **Squash and merge** | 单功能 PR、commit 历史干净 | ✅ 默认 |
| Merge commit | 保留完整开发历史 | 仅大型 feature |
| Rebase and merge | 保留线性历史 | 备选 |

**保持 linear history**：
- 避免 merge commit（除非跨多人协作）
- 优先 rebase + squash
- main 分支 commit 形如：`feat(scope): subject (#PR)`（squash 自动生成）
**实战**：[`docs/PR_EXAMPLE.md#D.7`](docs/PR_EXAMPLE.md#d7-rebase--force-push) 详解 `--force-with-lease` 的安全做法。

### 8.9 🧱 跨 PR 依赖（Stacked PR）

当一个功能**必须拆成多个 PR**才能审阅时：

**模式 A：独立链（推荐）**

```
PR #1: 基础设施（被依赖）
  ↓
PR #2: 核心功能（依赖 #1）
  ↓
PR #3: 集成测试（依赖 #1 + #2）
```

每个 PR 单独 Review，**前一个合并后才能合下一个**。

**写法**：

```markdown
# PR #2 描述
Part of #100
Depends on #1
**实战**：[`docs/PR_EXAMPLE.md#D.8`](docs/PR_EXAMPLE.md#d8-stacked-pr-实战) 给出完整拆分策略与合并节奏。

## 改动说明
本 PR 依赖 #1 提供的基础 API（`create_fork()`）。
#1 合并后，本 PR 可独立合并。
```

**工具**：
- [`gh stack`](https://github.com/marketplace/gh-stack)
- [`git stack`](https://github.com/ezyang/git-stack)
- 手动：`git checkout -b feature/step2 main && git cherry-pick <commits>`

**避免**：
- 把多个 PR 合成一个巨型 PR
- 在依赖 PR 没合时合后续 PR

### 8.10 ⏰ PR 提交后规则

| 时间点 | 行为 |
|--------|------|
| **提 PR 后立即** | 自检 CI 状态、描述齐全 |
| **24h 内** | 未收到 Review 主动 `@` 维护者或相关 Reviewer |
| **48h 内** | Reviewer 未响应，ping 频道（GitHub Discussions / Discord） |
| **7 天无活动** | 维护者有权关闭 stale PR（关闭前会 @ 作者） |
| **Review 反馈后** | 24h 内首次响应（即使只是「收到，会修」） |
| **Rebase 请求** | 12h 内 rebase 并 force-push |

**PR 重新激活**：
- 关闭后 30 天内：直接 push 即可恢复
- 超过 30 天：rebase 到最新 main，reopen + 重新 Review

**作者可主动关闭 PR 的场景**：
- 发现方向错误
- 决定用另一种方案
- 重复 PR（已被合）

> 💡 **小贴士**：8.1-8.10 全打勾的 PR 平均 24h 内合并，跳过任何一项平均延后 3-7 天。

---
**实战**：[`docs/PR_EXAMPLE.md#D.9`](docs/PR_EXAMPLE.md#d9-合并后的状态) 展示 squash 合并后的 commit 形如与线性历史。
## 🐛 Issue 模板

### 9.1 Bug Report

```markdown
---
name: 🐛 Bug Report
about: 报告 Bug 帮助我们改进
title: '[BUG] '
labels: bug
assignees: ''
---

## 描述
<!-- 简明描述这个 Bug -->

## 复现步骤
1. 
2. 
3. 

## 期望行为
<!-- 期望发生什么 -->

## 实际行为
<!-- 实际发生什么 -->

## 环境信息
<!-- 必填 -->
- WSL 版本: `wsl.exe --status`
- Ubuntu 版本: `lsb_release -a`
- OpenCode 版本: `opencode --version`
- 脚本版本: `setup-opencode-wsl.sh --version` (如有)
- 部署模式: `--no-systemd` / `--no-firewall` / 默认

## 错误日志
<!-- 完整粘贴 -->
\`\`\`
sudo journalctl -u opencode.service -n 50 --no-pager
\`\`\`

## 截图（如适用）

## 额外信息
<!-- 其他可能相关的上下文 -->
```

### 9.2 Feature Request

```markdown
---
name: 💡 Feature Request
about: 建议新功能或改进
title: '[FEATURE] '
labels: enhancement
assignees: ''
---

## 概述
<!-- 一句话描述这个功能 -->

## 动机 / 背景
<!-- 为什么需要？解决什么问题？ -->

## 详细方案
<!-- 如何实现？接口/参数/输出？ -->

## 替代方案
<!-- 考虑过哪些替代方案？各自的优缺点？ -->

## 兼容性影响
<!-- 这个改动会影响哪些现有功能？需要 BREAKING CHANGE 吗？ -->

## 优先级
<!-- 高 / 中 / 低 -->

## 额外信息
<!-- 截图、原型、参考实现等 -->
```

### 9.3 Question

```markdown
---
name: ❓ Question
about: 提问或寻求帮助
title: '[QUESTION] '
labels: question
assignees: ''
---

## 问题
<!-- 你的问题 -->

## 你尝试过什么
<!-- 已经试过哪些方法 -->

## 相关上下文
<!-- 环境、配置、命令输出等 -->
```

### 9.4 Documentation

```markdown
---
name: 📚 Documentation
about: 改进文档
title: '[DOCS] '
labels: documentation
assignees: ''
---

## 文档位置
<!-- 哪个文件 / 哪一节 -->

## 问题
<!-- 缺什么 / 错什么 / 不清楚什么 -->

## 建议
<!-- 怎么改 -->
```

---

## 📋 CHANGELOG 规范

我们遵循 [Keep a Changelog 1.1.0](https://keepachangelog.com/)。

### 10.1 提 PR 时

在 `CHANGELOG.md` 的 `[Unreleased]` 区块追加：

```markdown
## [Unreleased]

### ✨ Added
- (你的新功能)

### 🐛 Fixed
- (你的 bug 修复)
```

### 10.2 发版时

维护者会把 `[Unreleased]` 改写成具体版本：

```markdown
## [1.1.0] - 2026-07-15

### ✨ Added
- (从 Unreleased 移过来)

### 🐛 Fixed
- ...
```

### 10.3 大分类

| 分类 | Emoji | 何时用 |
|---|---|---|
| Added | ✨ | 新功能 |
| Changed | 🔄 | 现有功能变更 |
| Deprecated | ⚠️ | 即将移除 |
| Removed | ❌ | 已移除 |
| Fixed | 🐛 | Bug 修复 |
| Security | 🔒 | 安全相关 |

---

## ✅ 测试要求

### 11.1 必测项

每次改代码后，**必须**手动验证：

```bash
# 1. 语法
bash -n setup-opencode-wsl.sh

# 2. ShellCheck
shellcheck setup-opencode-wsl.sh

# 3. 帮助
./setup-opencode-wsl.sh --help | head -20

# 4. 幂等性（最关键）
./setup-opencode-wsl.sh --no-smoke
./setup-opencode-wsl.sh --no-smoke   # 第二次: 应该识别已部署, 快速完成

# 5. 卸载
./setup-opencode-wsl.sh --uninstall
# 回答 y 删除一切
```

### 11.2 CI 自动测

PR 提了之后，CI 会自动跑：

| Job | 检查 |
|---|---|
| `lint` | bash -n + ShellCheck + 密钥扫描 |
| `help` | --help 输出 |
| `integration-test` | Ubuntu 24.04/22.04 + 2 种模式 + 幂等性 |
| `docs` | README/CHANGELOG 格式 |
| `smoke-test` | 真实 API 调用（需 secrets） |

**全部通过**才会被 merge。

### 11.3 新功能测试

加新功能时，**必须**加测试：

- **CLI 新参数**：在 `ci.yml` 的 `integration-test` 矩阵里加新 case
- **新 Provider**：在 `step_config` 的 Python 代码里加分支 + 文档
- **新 step 函数**：在 `ci.yml` 验证函数存在（`grep -q "^${fn}()"`）
- **新 systemd 配置**：本地 + `wsl-test.yml` 验证

---

## 📚 文档要求

### 12.1 README 同步

任何用户可见的改动，**必须**同步 README：

| 改动类型 | 需更新章节 |
|---|---|
| 新增 CLI 参数 | §5 详细用法 |
| 新增 Provider | §3 前置要求 + §6 典型场景 |
| 修改端口 | §7 配置详解 |
| 修改目录结构 | §8 目录结构 |
| 新增常见问题 | §10 FAQ |
| 修改安全策略 | §13 安全考虑 |
| 破坏性变更 | §16 版本历史（CHANGELOG） |

### 12.2 文档风格

- **简洁**：能用一句说清的不用两句
- **具体**：用代码示例而非抽象描述
- **可执行**：所有命令可复制粘贴
- **友好**：适度 emoji，但不过度

### 12.3 翻译（i18n）

目前支持中英文（README + CHANGELOG）。欢迎翻译其他语言：

- `README.es.md`（西班牙语）
- `README.ja.md`（日语）
- `README.ko.md`（韩语）

---

## 🧰 提交工具脚本 (tools/)

> 本章面向**为本项目 `tools/` 目录贡献新脚本或维护现有脚本**的贡献者。
> `tools/` 是项目内置的**辅助工具子目录**，与根目录的 `setup-opencode-wsl.sh`
> （核心部署脚本）形成互补：根脚本负责「部署 OpenCode」，tools/ 负责
> 「让 OpenCode 项目的协作体验更好」。

### 13.1 🗂️ `tools/` 定位与边界

`tools/` 收录的是**面向项目自身的开发辅助脚本**，不是终端用户直接运行的
业务脚本。

| 类型 | 归位 | 例子 |
|------|------|------|
| 部署 / 初始化 OpenCode | **根目录** | `setup-opencode-wsl.sh` |
| 面向项目自身的开发辅助 | **`tools/`** | `init-git-repo.sh`（一键初始化 git 仓库） |
| 终端用户的日常命令 | 用户 `~/bin/` | `bin/ask`（DeepSeek CLI） |

**禁止在 `tools/` 放入**：
- 业务部署脚本（应放根目录）
- 跟项目无关的个人脚本
- 实验性 / 玩具脚本（先在 Issue 中讨论，再决定是否进 `tools/`）

### 13.2 📁 目录约定

- **每个工具一个独立文件**，文件名 = 工具名（kebab-case）
- **不嵌套子目录**：避免 `tools/sub/foo.sh` 这种深路径
- **每个工具可附独立 README**：
  - 工具名 `foo.sh` → 文档命名为 `tools/foo.README.md`（一对一，**推荐**）
  - 或共用一份 `tools/README.md` 总索引（适合简单工具集合）
- **禁止**在 `tools/` 放非脚本资产（图片、配置样本等），需要时另开子目录
- 工具脚本与 README 必须**同 commit 提交**，禁止先加脚本后补文档

### 13.3 🏷️ 命名与文件头

#### 命名
- 使用 **kebab-case**：单词间用 `-` 连接，全小写
- 动词或动词短语优先：`init-git-repo.sh`、`verify-config.sh`、`sync-fork.sh`
- **禁止**：下划线、驼峰、过度缩写（业界通用缩写如 `linter` / `lsp` 例外）

#### Shebang
- **Bash** 脚本统一使用 `#!/usr/bin/env bash`（避免 macOS 默认 bash 3.x 兼容问题）
- **Python** 脚本使用 `#!/usr/bin/env python3`
- **禁止**使用 `#!/bin/bash` 或 `#!/bin/sh`

#### 可执行权限
- **必须** `chmod +x`，提交时保持 0755
- 验证命令：`test -x tools/your-tool.sh && echo OK`

#### 文件头模板（必填）

每个 `tools/*.sh` **必须**包含以下头部（缺一不可）：

```bash
#!/usr/bin/env bash
# ==============================================================================
# 脚本名: <name>.sh
# 功  能: <一句话描述>
# 版  本: <x.y.z>
# 依  赖: bash >= 4.0 / jq / curl ...
# 协  议: MIT (Copyright (c) 2026 王龙德 / WPS 灵犀 Contributors)
# 用  法: <name>.sh [options] <args>
# 退出码: 0 成功 / 1 通用错误 / 2 参数错误 / 3 依赖缺失 / ...
# ==============================================================================
set -euo pipefail
```

### 13.4 🛡️ 代码规范

工具脚本 **必须**遵循 §7 代码规范的**全部**要求，特别注意：

| 章节 | 重点关注 |
|------|---------|
| §5.1 Bash 风格 | 缩进（2 空格）、变量引用 `{}`、函数定义 `func() {` |
| §5.2 函数组织 | 单一职责、参数校验前置 |
| §5.5 错误处理 | `die()`、`trap` 清理、错误码语义化 |
| §5.7 安全 | 路径白名单、`--dry-run` 支持、敏感参数不进日志 |

**工具脚本特定补充**：
1. **必须支持 `--dry-run`**：除破坏性操作外，所有脚本默认应实现
2. **必须支持 `-h | --help`**：自动生成用法说明
3. **必须支持 `-V | --version`**：打印脚本版本（与文件头 `版本:` 一致）
4. **避免副作用**：默认不写 `/etc/`、不修改 `~/.bashrc`、不安装全局包
5. **幂等性**：重复运行不应破坏现有状态（检测后跳过，而非报错）

### 13.5 🧪 测试与验证

提交前**必须**在本地通过以下检查：

```bash
# 1. ShellCheck（最严格等级）
shellcheck -S warning tools/your-tool.sh

# 2. bash 语法检查
bash -n tools/your-tool.sh

# 3. shfmt 格式检查（可选但推荐）
shfmt -d -i 2 -ci tools/your-tool.sh

# 4. help / version 输出验证
./tools/your-tool.sh --help
./tools/your-tool.sh --version

# 5. dry-run 跑一遍
./tools/your-tool.sh --dry-run

# 6. 实际场景（推荐在临时目录）
cd /tmp && mkdir test-$$ && cd test-$$
~/path/to/project/tools/your-tool.sh
# 检查产出是否如预期
```

**CI 强制项**：ShellCheck + bash -n 由 `.github/workflows/ci.yml` 的 `lint` job 自动跑，
不通过则 PR 不可合并。

### 13.6 📚 文档同步

新增 / 修改工具脚本 **必须**同步更新以下文档：

| 文档 | 更新什么 |
|------|---------|
| **`tools/<name>.README.md`** | 新建或更新（功能、参数、示例、退出码） |
| **`tools/README.md`** | 在工具列表中加入新条目（如果采用总索引形式） |
| **`README.md` §1.2 项目工具** | 加引用链接 |
| **`README.md` §8.2 本项目仓库结构** | 更新仓库结构示意 |
| **`CHANGELOG.md` `[Unreleased]`** | 记录新增 / 变更条目 |
| **本文件 (`CONTRIBUTING.md`)** | 如果引入新的工具类型约定，追加到本章 |

**每个工具的 README 必备内容**：
- 一句话功能描述
- 适用场景 / 不适用场景
- 完整参数列表（含默认值）
- 至少 1 个端到端使用示例
- 退出码表
- 已知限制 / Roadmap
- 依赖列表（含最低版本）

### 13.7 📝 CHANGELOG 与版本

工具脚本**独立遵循 SemVer**，与根 `setup-opencode-wsl.sh` 同步发版：

- **MAJOR**：不兼容的命令行参数变更
- **MINOR**：新增功能 / 新参数
- **PATCH**：Bug 修复 / 文档更新

CHANGELOG 条目**必须**写在 `[Unreleased]` 段的 `### ✨ Added（新增）` 或
`### 🐛 Fixed` 下，并**单独标注**工具名，例如：

```markdown
### ✨ Added（新增）

#### 工具脚本集成（tools/）
- **`tools/init-git-repo.sh`**：通用 Git 仓库一键初始化脚本（v1.0.0）
  - 8 步流程：参数解析 → 目录准备 → ...
  - 完整幂等性支持：检测到已初始化仓库时跳过 `git init`
```

如果工具脚本的变更足够独立（如架构性重构），可单独打 tag
（如 `tools-init-git-repo-v1.1.0`），由维护者酌情决定。

### 13.8 ✅ 工具脚本 PR 清单

提交涉及 `tools/` 的 PR 前，逐项打勾：

- [ ] 脚本通过 `shellcheck -S warning`（无任何 warning / error）
- [ ] 脚本通过 `bash -n` 语法检查
- [ ] 脚本具备 `+x` 可执行权限
- [ ] 头部注释完整（§12.3 文件头模板）
- [ ] 支持 `--help` / `--version` / `--dry-run`
- [ ] 至少有一次成功 dry-run 和一次实际运行的本地测试日志
- [ ] 配套 `tools/<name>.README.md` 已添加 / 更新（含参数表、示例、退出码）
- [ ] `tools/README.md` 工具列表已更新（如采用总索引形式）
- [ ] 根 `README.md` §1.2 / §8.2 已同步
- [ ] `CHANGELOG.md` `[Unreleased]` 已记录

> 💡 **小贴士**：10 项全打勾后，PR 通过率 100%。维护者保留对未达标 PR 直接
> 请求修改或关闭的权利。

---

## 🚀 发布流程

发布由**项目维护者**执行。

### 14.1 发版前

1. 合并所有待发版的 PR
2. 更新 `CHANGELOG.md`：把 `[Unreleased]` 改写成新版本
3. 在 `setup-opencode-wsl.sh` 顶部更新 `SCRIPT_VERSION="x.y.z"`
4. 跑一遍完整测试

### 14.2 发版步骤

```bash
# 1) 提交版本变更
git add .
git commit -m "chore(release): v1.1.0"

# 2) 打 tag
git tag -a v1.1.0 -m "Release v1.1.0"

# 3) 推 tag (触发 release.yml)
git push origin main
git push origin v1.1.0
```

### 14.3 自动流程

`release.yml` 会自动：

1. ✅ 解析并验证 SemVer tag
2. ✅ 跑完整 CI
3. ✅ 验证 CHANGELOG 包含该版本
4. ✅ 打包 tarball + 生成 SHA256SUMS
5. ✅ 提取 CHANGELOG 该版本内容作为 Release notes
6. ✅ 创建 GitHub Release
7. ✅ 上传 tarball 和 SHA256SUMS

### 14.4 发布后

- 在 Discord 公告
- 更新项目主页（如有）
- 通知主要 issue 提交者

### 14.5 SemVer 决策

| 改动 | 版本号 | 示例 |
|---|---|---|
| 破坏性变更（不向后兼容） | MAJOR | 1.x.x → 2.0.0 |
| 新功能（向后兼容） | MINOR | 1.0.x → 1.1.0 |
| Bug 修复 | PATCH | 1.0.0 → 1.0.1 |

详细规则见 [semver.org](https://semver.org/)。

---

## 💬 社区与帮助

### 15.1 沟通渠道

| 渠道 | 适合 | 链接 |
|---|---|---|
| 🐛 **GitHub Issues** | Bug 报告、功能请求 | [Issues](#) |
| 💬 **GitHub Discussions** | 一般问题、想法、show & tell | [Discussions](#) |
| 🐦 **Twitter/X** | 公告、发布 | [@opencode](#) |
| 💬 **Discord** | 实时聊天 | [加入](https://opencode.ai/discord) |
| 📧 **Email** | 安全问题、私事 | wanglongde@hotmail.com |

### 15.2 响应时间

- 🟢 **Bug Report**：1-3 天
- 🟢 **Feature Request**：3-7 天
- 🟡 **PR Review**：1-7 天
- 🟡 **Question**：1-3 天
- 🔴 **Security Issue**：24 小时内

### 15.3 寻求帮助前

先搜：
1. README 的 FAQ 章节
2. 已关闭/开放的 Issues
3. Discussions
4. 搜索引擎

这样能最快找到答案，也减少维护者负担。

---

## ⚖️ 许可证与贡献者协议

### 16.1 项目许可证

本项目采用 [MIT License](LICENSE)。

### 16.2 你的贡献

提交 PR 即表示你同意：

1. 你的贡献以 **MIT License** 发布
2. 你有权利贡献这些代码
3. 你理解并同意 [Developer Certificate of Origin (DCO)](https://developercertificate.org/)

### 16.3 DCO 签属

**简单做法**：每个 commit 末尾加 `Signed-off-by:` 行：

```bash
git commit -s -m "feat(provider): add Anthropic Claude

Adds anthropic provider via ANTHROPIC_API_KEY env var.

Signed-off-by: Your Name <your.email@example.com>"
```

Git 会自动加 `Signed-off-by:` 行（前提是你配了 `user.name` 和 `user.email`）。

### 16.4 第三方代码

- 不要提交**没有兼容许可证**的第三方代码
- 引用开源代码时，在 `README.md` 或代码头注明
- 大段复制需要原作者书面同意

---

## 🙏 致谢

### 17.1 贡献者

感谢所有为本项目做出贡献的人！完整列表见 [GitHub Contributors](#)。

### 17.2 主要贡献者

- **王龙德** (wanglongde@hotmail.com) - 原始作者、维护者
- **WPS 灵犀** - AI 协作（文档、CI、代码审查）

### 17.3 灵感来源

- [OpenCode](https://opencode.ai) - 优秀的开源 AI 编程代理
- [Keep a Changelog](https://keepachangelog.com/) - 变更日志规范
- [Semantic Versioning](https://semver.org/) - 版本号规范
- [Conventional Commits](https://www.conventionalcommits.org/) - 提交信息规范
- [Ansible](https://www.ansible.com/) - 幂等性设计灵感
- [Bash Strict Mode](http://redsymbol.net/articles/unofficial-bash-strict-mode/) - `set -euo pipefail` 来源

---

## 📎 附录

### 附录 A：完整 commit 流程示例

```bash
# 1) 同步上游
git fetch upstream
git checkout main
git merge upstream/main

# 2) 创建分支
git checkout -b feature/add-azure-provider

# 3) 编码
vim setup-opencode-wsl.sh
# ... 改完了 ...

# 4) 本地验证
bash -n setup-opencode-wsl.sh
shellcheck setup-opencode-wsl.sh
./setup-opencode-wsl.sh --help
./setup-opencode-wsl.sh --no-smoke
./setup-opencode-wsl.sh --no-smoke   # 幂等性

# 5) 改 README, CHANGELOG
vim README.md
vim CHANGELOG.md

# 6) 提交
git add setup-opencode-wsl.sh README.md CHANGELOG.md
git commit -s -m "feat(provider): add Azure OpenAI provider

Adds \`azure\` provider via \`AZURE_OPENAI_API_KEY\`.
Supports custom baseURL and deployment name.

Closes #42

Signed-off-by: Your Name <your.email@example.com>"

# 7) 推
git push origin feature/add-azure-provider

# 8) 在 GitHub 提 PR，填写 PR 模板

# 9) 等 CI 通过 + Review

# 10) 合并 + 删除分支
```

### 附录 B：项目维护者速查

- 配置文件: `setup-opencode-wsl.sh` (顶部 SCRIPT_VERSION)
- 发版流程: §16
- 紧急修复: 直接走 hotfix 分支 → main → tag
- 安全问题: 私下联系，不公开 Issue

### 附录 C：相关链接

- 📦 [OpenCode 官网](https://opencode.ai)
- 📚 [OpenCode 文档](https://opencode.ai/docs)
- 🐙 [GitHub 仓库](#)
- 🐛 [Issue Tracker](#)
- 💬 [Discussions](#)
- 📖 [README](README.md)
- 📋 [CHANGELOG](CHANGELOG.md)
- ⚖️ [LICENSE](LICENSE)

### 附录 D：完整 PR 提交示例

> 完整内容已拆分到独立文件 [**`docs/PR_EXAMPLE.md`**](docs/PR_EXAMPLE.md)，
> 共 538 行 / 10 个子节（D.1-D.10），可直接复制整文件作为 PR 模板。

**子节速查**（点击跳转到独立文件对应位置）：

| 子节 | 主题 | 关键内容 |
|------|------|---------|
| [D.1](docs/PR_EXAMPLE.md#d1-场景背景) | 场景背景 | Issue 触发 + 分支创建命令 |
| [D.2](docs/PR_EXAMPLE.md#d2-pr-标题示例) | PR 标题示例 | 7 个 ✅ 推荐 + 6 个 ❌ 反例对照 |
| [D.3](docs/PR_EXAMPLE.md#d3-pr-描述完整模板) | PR 描述完整模板 | 可 copy-paste 的 6 段式 markdown |
| [D.4](docs/PR_EXAMPLE.md#d4-commit-列表组织) | Commit 列表组织 | 3 个原子 commit + 拆分原则 |
| [D.5](docs/PR_EXAMPLE.md#d5-review-互动流程) | Review 互动流程 | 时间线 + 评论样例 + 分歧处理 |
| [D.6](docs/PR_EXAMPLE.md#d6-ci-失败--修复--重推) | CI 失败 → 修复 → 重推 | ShellCheck + 测试失败 2 个实战 |
| [D.7](docs/PR_EXAMPLE.md#d7-rebase--force-push) | Rebase + Force-push | `--force-with-lease` 安全做法 |
| [D.8](docs/PR_EXAMPLE.md#d8-stacked-pr-实战) | Stacked PR 实战 | 拆分策略 + 合并节奏（Day 1-4） |
| [D.9](docs/PR_EXAMPLE.md#d9-合并后的状态) | 合并后的状态 | squash commit + 线性历史 |
| [D.10](docs/PR_EXAMPLE.md#d10-pr-提交速查表) | PR 提交速查表 | 6 阶段必做 / 严禁对照 |

**对应规范**：[§10 PR 提交规范](#-pr-提交规范) — 本附录的所有操作均遵循 §10 定义的硬性规则。

> 💡 **设计原因**：把示例从 CONTRIBUTING.md 拆出独立文件，是因为：
> 1. **降低阅读负担**：CONTRIBUTING.md 从 2344 行缩到 ~1820 行，TOC 加载更快
> 2. **便于复用**：贡献者可直接打开 `docs/PR_EXAMPLE.md` 复制 D.3 模板
> 3. **独立演进**：示例更新不污染规范章节，反之亦然
> 4. **支持跳转**：GitHub 跨文件 anchor 链接可精准定位子节

---

---

<p align="center">
  <sub>📝 Last updated: 2026-06-17</sub>
  <br>
  <sub>Made with ❤️ for the open source community</sub>
  <br><br>
  <sub>
    <a href="README.md">README</a> ·
    <a href="CHANGELOG.md">CHANGELOG</a> ·
    <a href="CONTRIBUTING.md">CONTRIBUTING</a> ·
    <a href="LICENSE">LICENSE</a>
  </sub>
</p>
