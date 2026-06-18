# 🔍 Reviewer 评审指南

> 本文档面向**项目 Reviewer**（维护者、核心贡献者）。
> 配套阅读：[CONTRIBUTING.md §10 PR 提交规范](../CONTRIBUTING.md#-pr-提交规范) （作者视角）
> 和 [PR_EXAMPLE.md](PR_EXAMPLE.md) （完整 PR 示例）。
>
> **核心目标**：让 Review 既**快**（不浪费 Reviewer 时间）又**专业**（建设性反馈）。

## 快速跳转

| 主题 | 跳转 |
|------|------|
| [1. 心态与原则](#1-心态与原则) | 黄金法则 + 4 重角色 |
| [2. Review 流程](#2-review-流程) | 4 阶段时间分配 |
| [3. 评审维度清单](#3-评审维度清单) | 8 维度 50+ 检查点 |
| [4. 评论风格指南](#4-评论风格指南) | 前缀约定 + 三明治反馈法 |
| [5. 工具与快捷键](#5-工具与快捷键) | GitHub + gh CLI |
| [6. 决策矩阵](#6-决策矩阵) | 何时 Approve / Request Changes / Close |
| [7. 常见问题](#7-常见问题) | PR 作者失联 / 跨时区 / 紧急修复 |
| [8. 自我提升](#8-自我提升) | Reviewer 自评清单 |

---

## 1. 心态与原则

### 1.1 Reviewer 的 4 重角色

```
┌─────────────────────────────────────────────────┐
│  Reviewer 不是「代码警察」，而是 4 重角色的统一：  │
├─────────────────────────────────────────────────┤
│  🚪 门卫 (Gatekeeper)                            │
│     阻止破坏性变更进入 main                       │
│     → 关注：CI、合并冲突、版本兼容                 │
│                                                   │
│  🎓 教练 (Coach)                                 │
│     帮助贡献者成长                                │
│     → 关注：编码规范、命名、可读性                 │
│                                                   │
│  💡 顾问 (Advisor)                               │
│     提供设计思路与替代方案                        │
│     → 关注：架构、可扩展性、性能                   │
│                                                   │
│  🤝 协作者 (Collaborator)                         │
│     与作者共同打造更好的代码                      │
│     → 关注：意图理解、共识达成                     │
└─────────────────────────────────────────────────┘
```

### 1.2 黄金法则

| 法则 | 含义 | 反例 |
|------|------|------|
| **批评代码，不批评人** | "这段逻辑有问题" 而不是 "你怎么写的" | ❌ "你怎么这么写" / ✅ "这段逻辑需要再考虑下" |
| **假设善意** | 默认作者已尽力且无恶意 | ❌ "你是不是没测" / ✅ "这个边界情况我们一起看看" |
| **就事论事** | 评论具体到行、文件、变量名 | ❌ "整体设计不好" / ✅ "L42 的 `tmp_var` 命名不够清晰" |
| **及时响应** | 24h 内首次响应 | ❌ 1 周后才看 / ✅ "收到，预计 24h 内详细 review" |
| **解释 Why** | 不只说 "改"，要说 "为什么改" | ❌ "用 const" / ✅ "用 const 防止意外重赋值" |
| **提供选项** | 给出替代方案而非唯一答案 | ❌ "必须改" / ✅ "可以 A 也可以 B，看你倾向" |

### 1.3 时间投入建议

| PR 大小 | 改动行数 | 推荐 Review 时长 |
|--------|---------|---------------|
| XS | < 20 行 | 5 分钟 |
| S | 20-100 行 | 10-15 分钟 |
| M | 100-300 行 | 30-45 分钟 |
| L | 300-800 行 | 1-2 小时（建议拆分） |
| XL | > 800 行 | **拒绝**，要求拆分 |

---

## 2. Review 流程

### 2.1 四阶段时间分配

```
总时长：30-60 分钟（中型 PR）
┌────────────────────────────────────────┐
│  阶段 1: 扫读 (5 min, 8%)              │
│  → 看 PR 标题、描述、文件清单           │
│  → 决定是否值得深入 review              │
├────────────────────────────────────────┤
│  阶段 2: 深度评审 (20 min, 33%)        │
│  → 按 [3. 评审维度清单] 逐项检查        │
│  → 边读边写评论草稿                     │
├────────────────────────────────────────┤
│  阶段 3: 测试验证 (10 min, 17%)         │
│  → 拉分支到本地复现                     │
│  → 跑 CI 同等命令                       │
│  → 验证关键场景                         │
├────────────────────────────────────────┤
│  阶段 4: 撰写评论 (15 min, 25%)         │
│  → 用 [4. 评论风格指南] 整理评论         │
│  → 决定 [6. 决策矩阵] 中的一种          │
│  → 提交 review                          │
└────────────────────────────────────────┘
```

### 2.2 第一遍扫读：5 个红灯信号

如果看到以下任一信号，**立即暂停**，要求作者先解决：

1. 🚨 **PR 描述为空**（"WIP"、"TODO"、"asdf"）
2. 🚨 **CI 红**且作者没主动说明原因
3. 🚨 **改动文件 > 30**（强烈建议拆分）
4. 🚨 **包含 merge commit**（违反 §10.8 squash 约定）
5. 🚨 **包含敏感信息**（API Key / 密码 / 内部 URL）

### 2.3 本地复现 SOP

```bash
# 1) 拉取 PR 分支
gh pr checkout <PR_NUMBER>

# 2) 跑 CI 同等检查
bash -n setup-opencode-wsl.sh
shellcheck -S warning setup-opencode-wsl.sh

# 3) 在隔离环境跑一次（推荐 Docker）
docker run --rm -it -v $(pwd):/app ubuntu:24.04 /app/setup-opencode-wsl.sh --dry-run

# 4) 验证关键场景
./setup-opencode-wsl.sh --no-smoke  # 干跑
./setup-opencode-wsl.sh            # 完整跑（如果环境允许）
```

---

## 3. 评审维度清单

### 3.1 正确性 ✅

| 检查项 | 权重 |
|--------|------|
| 代码逻辑是否正确（边界条件、空值、并发） | ⭐⭐⭐ |
| 错误处理是否完善（退出码、cleanup） | ⭐⭐⭐ |
| 是否引入了回归（破坏现有功能） | ⭐⭐⭐ |
| 引用的命令、路径、变量是否存在 | ⭐⭐ |

### 3.2 可读性 📖

| 检查项 | 权重 |
|--------|------|
| 变量 / 函数命名是否清晰 | ⭐⭐⭐ |
| 注释是否解释 **Why** 而非 **What** | ⭐⭐ |
| 缩进、格式是否符合 §5 规范 | ⭐ |
| 复杂逻辑是否有足够上下文 | ⭐⭐ |

### 3.3 可维护性 🔧

| 检查项 | 权重 |
|--------|------|
| 函数是否单一职责（< 50 行） | ⭐⭐⭐ |
| 是否有重复代码（DRY 原则） | ⭐⭐ |
| 配置与代码是否分离 | ⭐⭐ |
| 是否考虑了未来扩展 | ⭐ |

### 3.4 性能 ⚡

| 检查项 | 权重 |
|--------|------|
| 是否有 O(n²) 或更差的算法 | ⭐⭐⭐ |
| 是否有不必要的子 shell / fork | ⭐⭐ |
| 是否会频繁读大文件 | ⭐ |
| systemd resource limits 是否合理 | ⭐⭐ |

### 3.5 安全性 🔒

| 检查项 | 权重 |
|--------|------|
| 是否有命令注入风险（未引用的变量） | ⭐⭐⭐ |
| 文件权限是否正确（chmod 600 / 644） | ⭐⭐⭐ |
| 是否暴露了敏感信息 | ⭐⭐⭐ |
| systemd hardening 是否到位 | ⭐⭐ |

### 3.6 测试覆盖 🧪

| 检查项 | 权重 |
|--------|------|
| 新功能是否有测试 | ⭐⭐⭐ |
| Bug 修复是否有回归测试 | ⭐⭐⭐ |
| 测试是否覆盖边界条件 | ⭐⭐ |
| CI 是否全绿 | ⭐⭐⭐ |

### 3.7 文档同步 📚

| 检查项 | 权重 |
|--------|------|
| CHANGELOG [Unreleased] 是否有新条目 | ⭐⭐⭐ |
| README / CONTRIBUTING 是否需要更新 | ⭐⭐ |
| 新增 env 变量是否在 SECURITY.md 记录 | ⭐⭐ |
| 新增 CLI 参数是否在 README §5 记录 | ⭐⭐ |

### 3.8 兼容性 🔄

| 检查项 | 权重 |
|--------|------|
| 是否兼容 Ubuntu 22.04+ / Debian 12+ | ⭐⭐⭐ |
| 是否依赖某个新 bash / node 版本 | ⭐⭐ |
| 是否破坏了 systemd 旧版本 | ⭐⭐ |
| 是否需要 migration guide | ⭐⭐ |

---

## 4. 评论风格指南

### 4.1 5 种评论前缀

| 前缀 | 含义 | 作者必须响应 | 示例 |
|------|------|------------|------|
| **`[blocking]`** | 必须修复才能合并 | ✅ 必须 | `[blocking] L42 的边界条件未处理` |
| **`[question]`** | 真诚提问，理解意图 | ✅ 必须回答 | `[question] 这里的 timeout 是怎么选的？` |
| **`[suggestion]`** | 建议改进，但可讨论 | ❌ 可选 | `[suggestion] 可以用 jq 简化这段` |
| **`[nit]`** | 吹毛求疵，不阻塞 | ❌ 可选 | `[nit] 多了个空行` |
| **`[praise]`** | 表达认可（重要！） | — | `[praise] 这里的命名很清晰 👍` |

**关键**：`[praise]` 跟批评同样重要！它让作者知道"哪些做对了"，鼓励继续保持。

### 4.2 三明治反馈法

```
第一层：肯定（praise）
  ↓
第二层：建议（suggestion/blocking）
  ↓
第三层：鼓励（praise/forward-looking）
```

**示例**：

> [praise] 整体设计很清晰，把 provider 抽到独立函数让主流程清爽多了。
>
> [blocking] L87 的 `grep` 没引用变量，建议用 `[[ ]]`：
>
> ```bash
> # 当前
> if grep $pattern $file; then
>
> # 建议
> if grep -q -- "$pattern" "$file"; then
> ```
>
> [suggestion] 顺便可以考虑加 set -u 防止未定义变量。
>
> [praise] 测试覆盖很全面，特别是边界条件的 case 👍

### 4.3 评论反例

| ❌ 反例 | 问题 | ✅ 改写 |
|--------|------|------|
| "这不对" | 没说哪里不对 | "L42 的逻辑在 input 为空时会怎样？" |
| "改下" | 没说要改什么 | "L42 建议用 `[[ ]]` 替代 `[ ]`，避免 word splitting" |
| "你没测吧" | 攻击性 | "我本地复现了下，发现 L87 在 macOS 上有问题" |
| "随便" | 没建设性 | "可以 A 也可以 B，A 的优势是..." |
| "+1" | 没信息量 | "LGTM ✓，测试和文档都齐了" |
| "LGTM" | 没说为什么 | "✓ approve — 设计清晰，测试覆盖全，CHANGELOG 已更新" |

### 4.4 提问而非断言

**断言（容易引发对抗）**：

> 这里写错了，应该是 `if [[ -f ]]`

**提问（鼓励讨论）**：

> 这里用 `if [ -f ]` 是有特殊原因吗？我看到 §5.1 推荐用 `[[ ]]` 避免 word splitting。

**承认不确定性**：

> 我不确定 L87 的 `grep -q` 在 busybox 环境是否可用，你测试过吗？

---

## 5. 工具与快捷键

### 5.1 GitHub Review 界面快捷键

| 操作 | Windows/Linux | Mac |
|------|--------------|-----|
| 提交 review | `Ctrl+Enter` / `Cmd+Enter` | |
| 切换文件 | `j` / `k` 或 `j` / `k` | |
| 跳转下一个评论 | `n` / `p` | |
| 折叠 / 展开文件 | `f` | |
| 打开 PR 概览 | `o` | |
| 搜索文件 | `Ctrl+F` / `Cmd+F` | |

### 5.2 推荐的浏览器扩展

- **[Refined GitHub](https://github.com/refined-github/refined-github)** — 增强 GitHub UI
- **[GitHub File Tree](https://chromewebstore.google.com/detail/github-file-tree)** — 侧边文件树
- **[Octotree](https://www.octotree.io/)** — IDE 风格的代码浏览

### 5.3 `gh` CLI 高级用法

```bash
# 列出待 review 的 PR
gh pr list --search "review-requested:@me"

# 拉取 PR 到本地
gh pr checkout 145

# 在浏览器中打开 PR
gh pr view 145 --web

# 查看 PR 的 diff
gh pr diff 145

# 批准 PR
gh pr review 145 --approve

# 请求修改
gh pr review 145 --request-changes --body "见评论"

# 批量查询 PR 状态
gh pr list --json number,title,reviewDecision,statusCheckRollup

# 订阅 PR 通知
gh pr subscribe 145
```

---

## 6. 决策矩阵

### 6.1 何时使用哪种 review 状态

| 场景 | 决策 | 行动 |
|------|------|------|
| 完美 PR | ✅ **Approve** | 提交，等待 CI 通过后合并 |
| 有可优化点但非阻塞 | 💬 **Comment** | 提交评论，建议但不阻塞 |
| 必须修复才能合并 | 🔴 **Request Changes** | 必须等作者修改 |
| 完全不符合要求 | ❌ 直接 Close | 给作者建设性反馈 |
| 仅是问题提问 | 💬 **Comment** | 不阻塞，等待作者解释 |

### 6.2 Approve 的 5 个先决条件

勾选以下 5 项后，**才**能 Approve：

- [ ] CI 全绿
- [ ] 作者已 self-review 过
- [ ] PR 描述完整（含 Why/What/关联 Issue）
- [ ] CHANGELOG 已更新
- [ ] 你本地复现过（或已确认风险可控）

### 6.3 Request Changes 的红线

**必须 Request Changes**（不能 Approve）：

- 🚨 CI 失败且无合理解释
- 🚨 引入安全漏洞
- 🚨 破坏性变更无 major 版本说明
- 🚨 包含 merge commit 污染历史
- 🚨 包含敏感信息泄漏

### 6.4 合并 SOP

```bash
# 1) 确认所有 review 状态都是 approved
gh pr view 145 --json reviews,latestReviews

# 2) 确认 CI 全绿
gh pr checks 145

# 3) 合并（推荐 squash）
gh pr merge 145 --squash --delete-branch

# 4) 验证 main 状态
git checkout main && git pull
git log --oneline -5
```

---

## 7. 常见问题

### 7.1 PR 作者失联

**场景**：作者 7+ 天无活动，PR 阻塞。

**处理**：

1. **48h 内**未响应：在 PR 评论 `@<author>` 提醒
2. **7 天**未响应：在 PR 加 `stale` 标签
3. **14 天**未响应：考虑 Close（带"可在 rebase 后 reopen"说明）

**不要**：

- ❌ 替作者修改（除非是 typo / format 这种小事）
- ❌ 直接合并未完成 PR

### 7.2 与作者分歧

**场景**：作者坚持不采纳你的建议。

**处理**：

1. 先用 §1.2 黄金法则的"假设善意"
2. 引用具体规范 / 文档支撑你的观点
3. 邀请第三方 Reviewer 仲裁
4. 维护者有最终决定权（但要解释原因）

**模板**：

> 我理解你的考量，但 §5.1 明确建议用 `[[ ]]`。如果这个 case 有特殊原因，我们一起开个 Discussion 讨论下？在此之前我先 Request Changes 以确保规范一致。

### 7.3 跨时区协作

**应对**：

- 24h 内响应即可，不必立即
- 用异步工具（GitHub 评论、Slack、邮件）
- 紧急事项用 `[urgent]` 前缀
- 尊重对方工作时间，不强求立即

### 7.4 紧急修复绕过 Review？

**答**：⚠️ **不推荐**，但极端情况下可以。

**流程**：

1. 先口头 / 群里告知维护者
2. 直接 hotfix 分支 → main
3. 事后立即补 PR + Review 流程
4. 在 CHANGELOG 加 `[hotfix]` 标签

**前置条件**：

- 安全漏洞
- 严重功能故障
- 数据丢失风险

---

## 8. 自我提升

### 8.1 Reviewer 自评清单（每月回顾）

- [ ] 本月 review 了多少 PR？（目标：> 10）
- [ ] 平均 review 时长？（目标：< 30 分钟/中 PR）
- [ ] review 评论是否包含 `[praise]`？（目标：> 20%）
- [ ] 是否有 author 因我的 review 而来感谢？（目标：> 0）
- [ ] 是否学到了新的最佳实践？（目标：> 1）
- [ ] 是否纠正了其他 Reviewer 的误判？（目标：适度）

### 8.2 学习资源

| 资源 | 链接 |
|------|------|
| **Google Engineering Practices — Code Review** | [eng-practices.review](https://google.github.io/eng-practices/review/) |
| **GitLab — Code Review Guidelines** | [docs.gitlab.com/ee/development](https://docs.gitlab.com/ee/development/code_review.html) |
| **Conventional Comments** | [conventionalcomments.org](https://conventionalcomments.org/) |
| **How to Do Code Reviews Like a Human** | [mtlynch.io/human-code-reviews](https://mtlynch.io/human-code-reviews-1/) |
| **The Art of Code Review** | [youtube.com/watch?v=...](https://www.youtube.com/results?search_query=code+review+best+practices) |

### 8.3 晋升路径

```
L1: Bug Reviewer        → 只能 review 1-2 个简单 issue
        ↓ 30+ PR
L2: Feature Reviewer    → review 中等复杂度 PR
        ↓ 50+ PR
L3: Senior Reviewer     → 主导讨论、仲裁分歧
        ↓ 100+ PR
L4: Architecture Reviewer → review 跨模块 / 跨项目 PR
        ↓ 200+ PR
L5: Maintainer          → 合并权限 + 发布权限
```

---

## 相关链接

- 📝 [PR_EXAMPLE.md](PR_EXAMPLE.md) — 完整 PR 示例（作者视角）
- 🤝 [CONTRIBUTING.md §10 PR 提交规范](../CONTRIBUTING.md#-pr-提交规范)
- 📋 [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) — 发版清单
- 🏗️ [ARCHITECTURE.md](ARCHITECTURE.md) — 系统架构
- 📚 [docs/README.md](README.md) — 文档中心索引

---

**反馈**：本指南有什么遗漏或不当之处？欢迎提 PR 改进！
