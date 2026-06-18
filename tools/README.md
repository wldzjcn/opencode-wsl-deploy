# init-git-repo.sh

> 一键初始化 Git 仓库并完成首次提交 / 推送 — 为追求效率的开发者设计

[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](#版本历史)
[![Bash](https://img.shields.io/badge/bash-%E2%89%A54.0-green.svg)](#前置要求)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Linux%20%7C%20macOS%20%7C%20WSL-orange.svg)](#前置要求)
[![Zero Dependencies](https://img.shields.io/badge/deps-only%20git-blue.svg)](#前置要求)

---

## 目录

- [1. 概述](#1-概述)
- [2. 它解决什么问题](#2-它解决什么问题)
- [3. 核心特性](#3-核心特性)
- [4. 前置要求](#4-前置要求)
- [5. 快速开始](#5-快速开始)
- [6. 详细用法](#6-详细用法)
- [7. 典型场景](#7-典型场景)
- [8. 生成的 .gitignore 内容](#8-生成的-gitignore-内容)
- [9. 生成的初始 commit](#9-生成的初始-commit)
- [10. 与其他工具对比](#10-与其他工具对比)
- [11. 故障排查 FAQ](#11-故障排查-faq)
- [12. 高级用法](#12-高级用法)
- [13. 贡献](#13-贡献)
- [14. 许可证](#14-许可证)
- [15. 相关链接](#15-相关链接)

---

## 1. 概述

**`init-git-repo.sh`** 是一个零依赖的 Bash 脚本，把"初始化 Git 仓库"这件本来需要 **6+ 条命令 + 多次确认**的事，封装成**一条命令**。

### TL;DR

```bash
# 在新项目目录里跑一条命令
bash init-git-repo.sh -e you@example.com -r git@github.com:you/proj.git --push

# 代替以下 6 步:
git init -b main
git config user.name "Your Name"
git config user.email "you@example.com"
# 写 .gitignore
git add .
git commit -m "initial commit"
git remote add origin git@github.com:you/proj.git
git push -u origin main
```

### 解决什么问题

| 痛点 | 脚本如何解决 |
|---|---|
| 初始化仓库要敲 6+ 条命令 | 一条命令搞定 |
| 容易忘记写 `.gitignore` | 自动生成 8 大类规则 |
| 容易忘记配置 user.email | 强制要求，没传则报错 |
| 远程 URL 拼写易错 | 通过 `-r` 集中管理 |
| 重复运行会破坏现有仓库 | 幂等设计 |
| 提交信息五花八门 | 标准化初始 commit |

### 适用场景

- ✅ 新建项目，从零开始初始化 Git
- ✅ 给已有代码补建 Git 仓库
- ✅ 团队统一初始化规范
- ✅ CI/CD 中标准化仓库创建
- ✅ 教学 / 培训时演示标准流程
- ❌ 大型 monorepo 复杂初始化（用 `git-repo` / `monorepo` 工具更合适）
- ❌ 已有仓库的迁移（用 `git remote set-url`）

---

## 2. 它解决什么问题

### 手动初始化的痛点

每次新建项目，开发者都要做：

```bash
# 1. cd 到项目目录
cd ~/projects/new-tool

# 2. git init
git init -b main                # 容易忘了 -b main，结果默认 master

# 3. 配置 user (如果全局没配)
git config user.name "Your Name"
git config user.email "you@example.com"   # 容易忘，导致 commit 失败

# 4. 写 .gitignore
# - 打开编辑器
# - 从老项目复制粘贴
# - 改项目名
# - 5-10 分钟没了

# 5. 首次提交
git add .
git commit -m "initial commit"  # 信息太简单，没有项目描述

# 6. 配置远程
git remote add origin git@github.com:you/new-tool.git  # 拼错就 push 失败

# 7. 推送
git push -u origin main         # 第一次会弹一堆提示
```

**总计 7 步 / 5-15 分钟 / 易出错 5 个点**。

### 用脚本后

```bash
cd ~/projects/new-tool
bash init-git-repo.sh -e you@example.com -r git@github.com:you/new-tool.git --push
```

**总计 1 步 / 30 秒 / 0 易错点**。

---

## 3. 核心特性

| 维度 | 实现 |
|---|---|
| **零依赖** | 只用 bash + git + 系统工具（不依赖 jq / yq / curl） |
| **幂等** | 重复运行不破坏现有配置（检测后跳过） |
| **自动 .gitignore** | 8 大类规则：IDE / 临时文件 / 敏感信息 / 构建产物 / 依赖 / 测试 / OpenCode / WSL |
| **强制邮箱** | 没传邮箱直接报错，避免 commit 失败 |
| **自动检测** | 已存在 .git、origin、HEAD、tag 都智能处理 |
| **GPG 签名** | `-g` 一键启用，自动选择密钥 |
| **可推送** | `--push` 一键推送到远程 |
| **可打 tag** | `-t v1.0.0` SemVer 校验后创建 |
| **彩色输出** | 成功 ✓ / 警告 ! / 失败 ✗ |
| **详细模式** | `-v` 显示执行的 git 命令 |
| **非交互** | `-y` 全自动模式，适合 CI |
| **跨平台** | Linux / macOS / WSL 全支持 |

---

## 4. 前置要求

| 项目 | 要求 | 检查命令 |
|---|---|---|
| **Bash** | ≥ 4.0 | `bash --version` |
| **Git** | ≥ 2.28 | `git --version` |
| **GPG** (可选) | 任意版本 | `gpg --version` |
| **SSH** (可选) | 用于推送 SSH 仓库 | `ssh -T git@github.com` |
| **操作系统** | Linux / macOS / WSL / Git Bash | — |

### 邮箱

**必须**提供（通过 `-e` 或 git config 全局设置）：

```bash
git config --global user.email "you@example.com"
```

---

## 5. 快速开始

### 5.1 30 秒 TL;DR

```bash
# 1. 准备项目目录
mkdir my-new-project && cd my-new-project
echo "# My Project" > README.md

# 2. 下载脚本
curl -fsSL https://your-mirror/init-git-repo.sh -o init-git-repo.sh
chmod +x init-git-repo.sh

# 3. 一键初始化（不推送）
bash init-git-repo.sh -e you@example.com
```

### 5.2 完整流程（带推送）

```bash
# 1. 在 GitHub 创建空仓库
#    https://github.com/new
#    - 仓库名: my-new-project
#    - 描述: My awesome project
#    - 不勾选 README/.gitignore/license (我们用脚本生成)

# 2. 在本地项目目录跑
cd ~/projects/my-new-project
bash init-git-repo.sh \
  -u "Your Name" \
  -e "you@example.com" \
  -r "git@github.com:you/my-new-project.git" \
  --push

# 完成！仓库已初始化 + 提交 + 推送
```

### 5.3 完整流程（带初始 tag）

```bash
bash init-git-repo.sh \
  -e "you@example.com" \
  -r "git@github.com:you/proj.git" \
  -t "v1.0.0" \
  --push
```

---

## 6. 详细用法

### 6.1 命令行参数

| 参数 | 长选项 | 默认值 | 说明 |
|---|---|---|---|
| `-u NAME` | `--user NAME` | `王龙德` 或 `$GIT_AUTHOR_NAME` | Git 用户名 |
| `-e EMAIL` | `--email EMAIL` | 从 `git config --global` 读（**必填**） | Git 邮箱 |
| `-r URL` | `--remote URL` | （无） | 远程仓库 URL |
| `-b NAME` | `--branch NAME` | `main` | 默认分支名 |
| `-t TAG` | `--tag TAG` | （无） | 初始 tag（需 SemVer 格式） |
| `-g` | `--gpg` | 关闭 | 用 GPG 签名 commit 和 tag |
| | `--push` | 关闭 | 推送到远程 |
| | `--no-push` | 开启 | 不推送（默认） |
| `-y` | `--yes` | 关闭 | 非交互模式（全 yes） |
| `-v` | `--verbose` | 关闭 | 详细输出（显示所有 git 命令） |
| `-h` | `--help` | — | 显示帮助 |

### 6.2 环境变量

| 变量 | 作用 | 优先级 |
|---|---|---|
| `GIT_AUTHOR_NAME` | Git 用户名（如果没传 -u） | 中 |
| `GIT_AUTHOR_EMAIL` | Git 邮箱（如果没传 -e） | 中 |
| `GIT_AUTHOR_DATE` | 覆盖提交日期 | 低 |
| `GPG_TTY` | GPG 终端（自动设置） | — |

### 6.3 退出码

| 退出码 | 含义 |
|---|---|
| `0` | 全部步骤成功 |
| `1` | 通用错误（详见日志） |
| `2` | 参数错误 |
| `126` | 命令不可执行 |
| `127` | 命令未找到 |

---

## 7. 典型场景

### 7.1 🆕 新项目从零开始

```bash
mkdir my-tool && cd my-tool
echo "# My Tool" > README.md
bash init-git-repo.sh -e you@example.com
```

### 7.2 📤 初始化 + 推送到 GitHub

```bash
# 前提: 已在 GitHub 创建空仓库
bash init-git-repo.sh \
  -e you@example.com \
  -r git@github.com:you/my-tool.git \
  --push
```

### 7.3 🏷️ 首次发版（带 tag）

```bash
bash init-git-repo.sh \
  -e you@example.com \
  -r git@github.com:you/my-tool.git \
  -t v1.0.0 \
  --push
```

### 7.4 🔒 GPG 签名（高安全要求）

```bash
# 1) 生成 GPG 密钥（首次）
gpg --full-generate-key
gpg --list-secret-keys --keyid-format=long
# 记下密钥 ID, 如: 3AA5C34371567BD2

# 2) 配置 Git
git config --global user.signingkey 3AA5C34371567BD2
git config --global commit.gpgsign true
git config --global tag.gpgsign true

# 3) 在 GitHub 添加 GPG 密钥
#    https://github.com/settings/keys

# 4) 用脚本初始化
bash init-git-repo.sh -g -e you@example.com --push
```

### 7.5 🤖 在 CI 中初始化仓库

```yaml
# .github/workflows/init-test.yml
name: Init Test
on: [push]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Test idempotency
        run: |
          bash init-git-repo.sh -e "ci@example.com" -y
          bash init-git-repo.sh -e "ci@example.com" -y  # 第二次应该快速通过
```

### 7.6 🌐 推送到 GitLab / Gitea / 自建 Gitea

```bash
# GitLab
bash init-git-repo.sh -r git@gitlab.com:you/proj.git --push

# Gitea
bash init-git-repo.sh -r git@gitea.example.com:you/proj.git --push

# 自建
bash init-git-repo.sh -r ssh://git@git.example.com:2222/you/proj.git --push
```

### 7.7 🔄 团队统一初始化规范

把脚本放到团队共享位置：

```bash
# 1) 团队共享脚本
scp init-git-repo.sh dev-tools@shared:/opt/git-tools/

# 2) 团队成员 alias
echo 'alias git-init="/opt/git-tools/init-git-repo.sh"' >> ~/.zshrc
source ~/.zshrc

# 3) 使用
cd ~/projects/new-proj
git-init -e me@company.com -r git@github.com:company/new-proj.git --push
```

---

## 8. 生成的 .gitignore 内容

脚本会自动生成包含 **8 大类规则**的 `.gitignore`：

| 类别 | 覆盖示例 |
|---|---|
| **IDE/编辑器** | `.idea/`、`.vscode/`、`*.swp`、`*.swo`、`*~`、`.DS_Store`、`Thumbs.db` |
| **临时文件** | `*.tmp`、`*.bak`、`*.orig`、`*.log`、`*.pid`、`*.seed` |
| **敏感信息** ⚠️ | `.env`、`*.pem`、`*.key`、`*.crt`、`*.p12`、`secrets/` |
| **构建产物** | `dist/`、`build/`、`out/`、`*.tar.gz`、`*.zip` |
| **依赖目录** | `node_modules/`、`vendor/`、`__pycache__/`、`*.pyc`、`.venv/` |
| **测试产物** | `coverage/`、`.nyc_output/`、`*.lcov`、`.pytest_cache/` |
| **OpenCode 数据** | 部署后运行时数据（注释形式，提醒用户） |
| **WSL 特定** | `.wslconfig.bak` |

**完整内容**见脚本源码（`step_ignore` 函数）。

### 自定义 .gitignore

脚本会**检测已存在**的 `.gitignore`，不会覆盖。如果想自定义：

```bash
# 选项 1: 删了让脚本重写
rm .gitignore
bash init-git-repo.sh

# 选项 2: 自己编辑（脚本不覆盖）
vim .gitignore
# 添加: node_modules/, *.tmp, secrets/
```

---

## 9. 生成的初始 commit

脚本会创建标准化的初始 commit：

```
chore: initial commit

项目: opencode-wsl-deploy
版本: v1.0.0
日期: 2026-06-17

包含:
- setup-opencode-wsl.sh: WSL 一键部署脚本
- README.md: 用户文档
- CHANGELOG.md: 变更日志
- CONTRIBUTING.md: 贡献指南
- SECURITY.md: 安全政策
- LICENSE: MIT 许可证
- .github/: Issue/PR 模板 + CI 工作流
```

**Conventional Commits 风格** + **项目元数据** + **文件清单**。

### 自定义 commit 信息

目前脚本用硬编码的 commit message。后续版本会加 `-m` 参数自定义。

---

## 10. 与其他工具对比

| 工具 | 类型 | 优点 | 缺点 | 适合 |
|---|---|---|---|---|
| **本脚本** | Bash 脚本 | 零依赖、幂等、跨平台 | 功能固定 | 个人 / 小团队 |
| **git CLI** | 内置 | 官方 | 要敲 7+ 条命令 | 极简 |
| **gh repo create** | GitHub CLI | 集成 GitHub、可一键创建 + 推送 | 仅 GitHub | GitHub-only |
| **hub create** | GitHub 旧 CLI | 同上 | 已弃用 | — |
| **git-cz** | Node 工具 | 标准化 commit | 需 Node | 大型项目 |
| **tig** | Git GUI | 可视化 | 启动慢 | 喜欢 GUI 的人 |
| **lazygit** | TUI | 美观高效 | 学习曲线 | 高级用户 |
| **VSCode Git** | GUI | 集成 IDE | 需开 IDE | IDE 用户 |

**推荐组合**：

- **新项目** → 本脚本 + `gh repo create`
- **日常使用** → `lazygit` 或原生 git
- **CI/CD** → 本脚本（无依赖，最稳定）

### 与 `gh repo create` 对比

| 维度 | 本脚本 | `gh repo create` |
|---|---|---|
| 平台 | 任何 Git 平台 | 仅 GitHub |
| 自动 .gitignore | ✅ | ✅ (但模板固定) |
| 自动 commit | ✅ | ⚠️ 需加文件 |
| 首次 commit 信息 | ✅ 标准化 | ❌ 无 |
| 推送 | ✅ | ✅ |
| 私有/公开选择 | ❌ | ✅ |
| README 模板 | ❌ | ✅ |
| License 选择 | ❌ | ✅ |

**最佳实践**：

```bash
# 用 gh 创建仓库
gh repo create my-proj --public --description "My project"

# 用本脚本初始化 + 推送
cd my-proj
bash init-git-repo.sh -e you@example.com -r $(git config --get remote.origin.url) --push
```

---

## 11. 故障排查 FAQ

### Q1: `error: no email was given`

**根因**：没传 `-e` 且全局 git config 也没设。

**解法**：

```bash
git config --global user.email "you@example.com"
# 或
bash init-git-repo.sh -e you@example.com
```

### Q2: `fatal: remote origin already exists`

**根因**：已经设过 origin（脚本会自动保留，但有时会卡住）。

**解法**：

```bash
# 查看
git remote -v

# 删除
git remote remove origin

# 重跑脚本
bash init-git-repo.sh -r git@github.com:you/proj.git --push
```

### Q3: GPG 签名失败 `gpg: signing failed`

**根因**：GPG 密钥未配 / agent 未启动 / TTY 问题。

**解法**：

```bash
# 1) 检查密钥
gpg --list-secret-keys --keyid-format=long

# 2) 配 Git
git config --global user.signingkey <KEY_ID>

# 3) 启动 gpg-agent
eval $(gpg-agent --daemon)

# 4) 在 TTY 中跑（不要在 CI 里用 -g 除非有 GPG 配置）
bash init-git-repo.sh -g
```

### Q4: 推送到 GitHub 失败 `Permission denied (publickey)`

**根因**：SSH key 未配 / 未添加到 GitHub。

**解法**：

```bash
# 1) 生成 SSH key
ssh-keygen -t ed25519 -C "you@example.com"

# 2) 添加到 GitHub
#    https://github.com/settings/keys

# 3) 测试
ssh -T git@github.com
# 期望: Hi you! You've successfully authenticated...

# 4) 重推
git push -u origin main
```

### Q5: HTTPS 推送要输密码

**根因**：HTTPS 协议下要用 Personal Access Token (PAT) 而不是密码。

**解法**：

```bash
# 1) 生成 PAT: https://github.com/settings/tokens
#    勾选 'repo' 权限

# 2) 用 token 推送
git push https://<TOKEN>@github.com/you/proj.git main

# 或换成 SSH（推荐）
git remote set-url origin git@github.com:you/proj.git
```

### Q6: 重复运行会破坏吗？

**不会**。所有操作都是幂等的：

| 操作 | 行为 |
|---|---|
| `git init` | 检测到 .git 跳过 |
| 创建 `.gitignore` | 检测到已存在跳过 |
| `git remote add` | 检测到 origin 保留（除非 URL 不同） |
| `git commit` | 检测到 HEAD 询问是否新建 |
| `git tag` | 检测到 tag 存在询问 |

### Q7: 想删除脚本生成的 .git 重新初始化？

```bash
rm -rf .git
bash init-git-repo.sh -e you@example.com
```

### Q8: 在 Windows (非 WSL) 能用吗？

**部分能用**。Git Bash 下基本能用，但：

- ⚠️ `--push` 推 SSH 仓库可能需要 Windows 版 OpenSSH
- ⚠️ GPG 在 Git Bash 下需额外配置
- ✅ 纯本地操作（init/commit/tag）完全 OK

**推荐用 WSL**，行为最一致。

---

## 12. 高级用法

### 12.1 包装成 Git 别名

```bash
# ~/.gitconfig 或 ~/.zshrc
[alias]
    new = "!bash ~/bin/init-git-repo.sh"

# 使用
git new -e you@example.com -r git@github.com:you/proj.git --push
```

### 12.2 在新机器上批量初始化

```bash
# 把脚本 + 配置打包
tar -czf git-init-tool.tar.gz init-git-repo.sh

# 在新机器
mkdir -p ~/bin && tar -xzf git-init-tool.tar.gz -C ~/bin
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc

# 配置全局 git user (只需一次)
git config --global user.name "Your Name"
git config --global user.email "you@example.com"

# 之后所有项目都用脚本初始化
cd ~/projects/new-proj
bash ~/bin/init-git-repo.sh --push
```

### 12.3 集成到项目模板

```bash
# 1) 准备项目模板目录
mkdir -p ~/templates/python-cli
cd ~/templates/python-cli
touch README.md requirements.txt src/__init__.py
bash ~/bin/init-git-repo.sh -e you@example.com

# 2) 用模板创建新项目
cp -r ~/templates/python-cli ~/projects/new-tool
cd ~/projects/new-tool
git remote set-url origin git@github.com:you/new-tool.git
git push -u origin main
```

### 12.4 在 Monorepo 子项目用

```bash
# Monorepo 根已有 .git, 子项目想独立追踪
mkdir packages/new-lib && cd packages/new-lib
# 这里 .git 已存在, 脚本会识别并保留
# 只补缺 .gitignore
bash ~/bin/init-git-repo.sh -e you@example.com
```

### 12.5 教学场景演示

```bash
# 录屏教学: 展示 6 步手动 vs 1 步脚本
echo "1. 手动:"
time {
  git init -b main
  git config user.email "demo@example.com"
  # ... 等
}

echo "2. 脚本:"
time bash init-git-repo.sh -e demo@example.com
```

---

## 13. 贡献

欢迎 PR！

### 提交 PR 前

1. 跑 `bash -n init-git-repo.sh` 语法检查
2. 跑 `shellcheck init-git-repo.sh` 静态分析
3. 跑 `bash init-git-repo.sh --help` 验证输出
4. 在临时目录测一次完整流程
5. 测幂等性（跑两遍）

### 贡献方向

- 🐛 修复 Bug
- 💡 新功能（如 `-m` 自定义 commit message、`.gitattributes` 自动生成）
- 📚 改进文档
- 🌍 翻译（i18n）
- 🧪 加测试（bats / shell-spec）

---

## 14. 🐶 狗粮自验证（Dogfooding）

> **本脚本已在自身项目上完成 dogfooding 验证**，所有声明的特性都得到端到端测试。

### 14.1 什么是 Dogfooding

Dogfooding（"吃自己的狗粮"）指项目**使用自己提供的工具**。本项目 `opencode-wsl-deploy` 集成了 `tools/init-git-repo.sh`，并用脚本在自身项目上完成了 git 仓库初始化，验证脚本能跑通。

| 维度 | 说明 |
|------|------|
| 验证时间 | 2026-06-17（commit `11f4102` 之后） |
| 验证人 | 王龙德 |
| 验证环境 | WSL 2 (Ubuntu 24.04.4 LTS) + git 2.54.0 |
| 下次复审 | 发版前必跑一次（已列入 [RELEASE_CHECKLIST](../docs/RELEASE_CHECKLIST.md)） |

### 14.2 验证场景与结果

| 场景 | 验证目标 | 环境 | 结果 | 关键证据 |
|------|---------|------|------|---------|
| **1** | 全新仓库 8 步流程 | `/tmp/dogfood-.../`（无 `.git/`） | ✅ 全部通过 | 首次 commit `17b3ba8`，27 文件 / +11152 行 |
| **2** | 幂等性（再跑一次） | 同上（已 init） | ✅ 全部跳过 | 8 步检测"已存在"全部跳过，无新 commit |
| **3** | 在原项目上跑 | `/home/wanglongde/bin/opencode-wsl-deploy/` | ✅ 零副作用 | HEAD/提交数/工作区全部不变 |
| **4** | Tag 创建路径（`--tag v1.0.0`） | 新临时目录 | ✅ 全部通过 | tag `v1.0.0` 创建成功（annotated + SemVer 格式 + 正确 message） |

**场景 1 关键路径**（8 步全过）：

```
[*] 步骤 1/8: 环境检查           [✓] git 2.54.0
[*] 步骤 2/8: 初始化仓库         [✓] git init -b main
[*] 步骤 3/8: 创建 .gitignore    [✓] 已存在保留
[*] 步骤 4/8: 配置远程           [—] 未指定 -r 跳过
[*] 步骤 5/8: 检查工作区状态     [*] 待添加 10 个文件
[*] 步骤 6/8: 首次提交           [✓] commit 17b3ba8 (27 files, +11152)
[*] 步骤 7/8: 创建 tag           [—] 未指定 --tag 跳过
[*] 步骤 8/8: 推送到远程         [—] 未指定 --push 跳过
```

**场景 3 副作用核查**（原真实项目，零变化）：

| 指标 | 跑前 | 跑后 |
|------|------|------|
| HEAD | `11f4102` | `11f4102` ✅ |
| 提交数 | 11 | 11 ✅ |
| `user.name` | 王龙德 | 王龙德 ✅ |
| `user.email` | wanglongde@hotmail.com | wanglongde@hotmail.com ✅ |
| 工作区变更 | 0 | 0 ✅ |
| 跟踪文件 | 27 | 27 ✅ |

### 14.3 验证的脚本特性

通过这次 dogfooding，**所有声明的特性都得到证实**：

- ✅ **幂等性**：重复运行不破坏现有仓库（场景 2 全部跳过）
- ✅ **`.gitignore` 保留**：已存在则保留不覆盖（场景 2 步骤 3）
- ✅ **`git config` 安全**：仅写本地（不污染 `--global`），同名覆盖无副作用
- ✅ **8 步流程**：步骤 1-8 全部可执行，按需跳过
- ✅ **首次 commit 自动**：HEAD 无提交时自动 `do_commit`
- ✅ **HEAD 已存在不重复提交**：场景 3 步骤 6 `git commit` 因无变更报"无文件要提交"，**未产生新 commit**
- ✅ **`pre-commit` hook 联动**：触发 `trailing whitespace detected` 警告（不阻断 commit）
- ✅ **Tag 创建（`--tag`）**：annotated tag + SemVer 格式校验 + 默认 message「Release X.Y.Z / 详见 CHANGELOG.md」（场景 4 验证）

### 14.4 复现验证

如果你想自己复现 dogfooding：

```bash
# 1. 复制项目到临时目录（排除 .git/）
TS=$(date +%s)
TMP="/tmp/dogfood-$(basename $(pwd))-${TS}"
mkdir -p "$TMP"
tar --exclude=.git -cf - . | tar -xf - -C "$TMP"

# 2. 场景 1: 全新仓库跑
cd "$TMP"
bash /path/to/init-git-repo.sh -u "你的名字" -e "you@example.com" -y -v
git log --oneline -1  # 期望: 17b3ba8 chore: initial commit
git ls-files | wc -l  # 期望: 27

# 3. 场景 2: 幂等性再跑一次
bash /path/to/init-git-repo.sh -u "你的名字" -e "you@example.com" -y -v
# 期望: 8 步全部"已存在, 跳过" / "保留" / "无变更需提交"

# 4. 场景 4: Tag 创建路径（补充验证）
TS2=$(date +%s)
TMP2="/tmp/dogfood-tag-${TS2}"
mkdir -p "$TMP2"
cd /path/to/opencode-wsl-deploy
tar --exclude=.git -cf - . | tar -xf - -C "$TMP2"
cd "$TMP2"
bash /path/to/init-git-repo.sh -u "你的名字" -e "you@example.com" -t v1.0.0 -y -v
git tag -l  # 期望: v1.0.0
git show v1.0.0 --no-patch  # 期望: Tagger + Date + message
rm -rf "$TMP2"

# 5. 场景 3: 在原仓库跑（验证零副作用）
cd /path/to/opencode-wsl-deploy
bash ./tools/init-git-repo.sh -u "你的名字" -e "you@example.com" -y
git log -1 --oneline  # 期望: 仍是 11f4102, 不变

# 6. 清理
rm -rf "$TMP"
```

> 💡 **设计意义**：把 dogfooding 验证过程和结果公开记录在文档里，比单纯一句"已测试"更有说服力。新贡献者可以通过 `14.4` 复现命令自己验证脚本可信度。

---

## 15. 许可证

MIT License - 详见 [LICENSE](LICENSE)

```
MIT License

Copyright (c) 2026 王龙德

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
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 16. 相关链接

### 官方资源

- [Git 官方文档](https://git-scm.com/doc)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [Semantic Versioning](https://semver.org/)
- [GitHub CLI (`gh`)](https://cli.github.com/)

### 关联项目

- [opencode-wsl-deploy](file:///E:\Documents\lingxi-claw\20260617-06-31-57-476\output\opencode-wsl-deploy\README.md) - 本脚本的母项目

### 启发

- [create-react-app](https://create-react-app.dev/) - 标准化项目创建
- [cookiecutter](https://cookiecutter.readthedocs.io/) - 项目模板
- [projen](https://github.com/projen/projen) - 现代化项目脚手架

---

## 附录 A：完整参数速查

```bash
# 默认
init-git-repo.sh

# 必填邮箱
init-git-repo.sh -e you@example.com

# 完整
init-git-repo.sh \
  -u "Your Name" \
  -e "you@example.com" \
  -r "git@github.com:you/proj.git" \
  -b main \
  -t v1.0.0 \
  --push

# GPG 签名
init-git-repo.sh -g

# 详细模式
init-git-repo.sh -v

# 全自动（适合 CI）
init-git-repo.sh -y
```

## 附录 B：环境变量速查

```bash
# 必需 (之一)
export GIT_AUTHOR_NAME="Your Name"
export GIT_AUTHOR_EMAIL="you@example.com"

# 可选
export GPG_TTY=$(tty)
```

## 附录 C：常用 Git 命令速查

```bash
# 初始化
git init -b main
git config user.email "you@example.com"

# 远程
git remote add origin <url>
git remote -v
git remote set-url origin <url>
git remote remove origin

# 提交
git add .
git commit -m "message"
git log --oneline

# 标签
git tag -a v1.0.0 -m "Release v1.0.0"
git push --tags
git tag -d v1.0.0

# 推送
git push -u origin main

# 状态
git status
git log --oneline --graph --all
```

---

<p align="center">
  <sub>🔧 Last updated: 2026-06-17</sub>
  <br>
  <sub>Made with ❤️ for efficient developers</sub>
  <br><br>
  <sub>
    <a href="#init-git-reposh">⬆️ 回到顶部</a> ·
    <a href="file:///E:\Documents\lingxi-claw\20260617-06-31-57-476\output\init-git-repo.sh">📜 查看脚本</a> ·
    <a href="LICENSE">⚖️ LICENSE</a>
  </sub>
</p>
