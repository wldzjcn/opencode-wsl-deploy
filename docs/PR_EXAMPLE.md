<!--
本文件是从 CONTRIBUTING.md 拆分出来的「附录 D：完整 PR 提交示例」。

使用方法：
1. 阅读本文件了解 PR 提交的全流程实操
2. 对应规范参见 CONTRIBUTING.md §10 PR 提交规范
3. 提 PR 时可直接复制本文件 D.3 节的模板到 PR 描述框
4. 贡献者 review 入门可重点看 D.5（Review 互动流程）
-->

# 附录 D：完整 PR 提交示例（原 CONTRIBUTING.md §附录 D，已拆分到独立文件）

**对应规范**：本附录的所有操作均遵循 [§10 PR 提交规范](../CONTRIBUTING.md#-pr-提交规范) 定义的硬性规则。
> 本附录是 §10 PR 提交规范的**实操演示**：通过一个虚构的 feature
> "feat(provider): add Cohere provider" 走完从提 PR 到合并的完整流程。
> 所有内容（commit、PR 描述、Review 互动、CI 输出）均为**示意**，
> 复制后请按实际情况修改。

#### D.1 场景背景

**Issue 触发**：

```markdown
# #87 Add Cohere provider to setup-opencode-wsl.sh

## 概述
希望像 deepseek / anthropic / openai / google 一样，
在 setup-opencode-wsl.sh 中原生支持 Cohere provider。

## 动机
- 个人有 Cohere API Key，希望 OpenCode 能用
- 团队在评估 Cohere 的 RAG 能力
- Cohere 与 OpenAI 兼容接口（baseURL 不同），可复用代码

## 方案
新增 `cohere` provider，使用环境变量 `COHERE_API_KEY`，
baseURL 指向 `https://api.cohere.ai/compatibility/v1`（OpenAI 兼容层）。

## 替代方案
- 让用户用 `openai` provider + 自定义 baseURL（不友好）
- 在外部 wrapper 处理（违背一键部署原则）
```

**分支创建**：

```bash
# 1) 同步最新 main
git fetch origin
git checkout main
git pull --rebase origin main

# 2) 创建功能分支（命名遵循 §5.3 + Conventional Commits scope）
git checkout -b feat/provider-cohere
```

#### D.2 PR 标题示例

> 标题 = commit 标题格式（继承 §6.1），Subject ≤ 50 字符。

**✅ 推荐示例**：

```markdown
feat(provider): add Cohere provider with OpenAI-compatible API
fix(setup): handle missing COHERE_API_KEY in systemd-env conversion
docs(readme): add Cohere to supported providers list
refactor(setup): extract provider list to associative array
test(setup): add cohere provider to smoke test matrix
chore(deps): bump opencode to v1.17.7 in CI
ci(workflows): add cohere integration to smoke test job
```

**❌ 反例对照**：

| 反例 | 问题 |
|------|------|
| `Add Cohere provider` | 无 type / scope |
| `feat: add some new things.` | 太宽泛、有句号 |
| `FEAT(PROVIDER): ADD COHERE` | 全大写破坏 grep |
| `feat(provider) Add Cohere` | 缺冒号 |
| `feat(provider): 修复 cohore 拼写错误` | 中英混杂、typo 未自检 |
| `feat(provider): add Cohere provider with OpenAI-compatible API support and documentation` | 56 字符，超限 |

#### D.3 PR 描述完整模板

> 提交 PR 时**直接复制下面 markdown 块**到 GitHub PR 描述框，按需填写。

````markdown
## 改动类型
<!-- 请勾选一项 -->
- [x] Feature（新功能）
- [ ] Bug Fix
- [ ] Refactor（无功能变化）
- [ ] Docs（仅文档）
- [ ] Test（仅测试）
- [ ] Chore（CI / 依赖 / 工具）
- [ ] Performance
- [ ] Style（格式）
- [ ] Breaking Change（破坏性变更，需 major 版本）

## 改动说明

### Why（为什么改）
- 个人 / 团队有 Cohere API Key，希望 OpenCode 能用
- 复用了 OpenAI 兼容接口层，**新增成本低**（< 30 行）
- 补齐了 4 大主流 provider（deepseek / anthropic / openai / google / cohere）之一

### What（改了什么）
- `setup-opencode-wsl.sh` 新增 `cohere` provider 配置块（约 25 行）
- 接受 `COHERE_API_KEY` 环境变量，自动写入 systemd-env
- baseURL 指向 `https://api.cohere.ai/compatibility/v1`
- README.md 在「Provider 支持矩阵」表格中新增 Cohere 行
- CHANGELOG.md [Unreleased] 段记录本次新增
- 冒烟测试矩阵新增 `cohere` provider 的 ping 测试

### How（怎么改的）
```bash
# 关键 diff 片段（setup-opencode-wsl.sh）
case "$cur" in
  cohere)
    cat >> "$opencode_config_tmp" <<EOF
"cohere": {
  "npm": "@ai-sdk/cohere",
  "name": "Cohere",
  "models": { ... },
  "options": {
    "baseURL": "https://api.cohere.ai/compatibility/v1",
    "apiKey": "{env:COHERE_API_KEY}"
  }
}
EOF
    ;;
esac
```

## 关联 Issue
- Fixes #87
- Refs #42（早期 OpenAI provider 的设计讨论）

## 测试

### 本地验证
- [x] `bash -n setup-opencode-wsl.sh` 0 错误
- [x] `shellcheck -S warning setup-opencode-wsl.sh` 0 警告
- [x] `COHERE_API_KEY=demo ./setup-opencode-wsl.sh --providers cohere --no-smoke` 成功
- [x] 跑 2 次验证幂等性（无 diff 累积）
- [x] `opencode serve --provider cohere` 启动正常

### CI 自动测
- [x] ShellCheck job 通过
- [x] Lint job 通过
- [x] WSL Integration job 通过（含 cohere ping 测试）

### 手动验证场景
1. 在干净 WSL 环境跑 `./setup-opencode-wsl.sh --providers cohere`
2. 确认 `~/.config/opencode/opencode.json` 含 `cohere` provider 块
3. 启动 `opencode serve`，curl `http://localhost:4096/provider/cohere/models`
4. 确认返回 Cohere 模型列表

## 截图 / 日志

```
[INFO] 步骤 3/8: 配置 opencode.json...
[INFO]   ✓ cohere provider 已配置
[INFO]   ✓ baseURL: https://api.cohere.ai/compatibility/v1
[INFO] 步骤 4/8: 转换 systemd env 文件...
[INFO]   ✓ COHERE_API_KEY 已写入 systemd-env
[INFO] 步骤 8/8: 冒烟测试...
[INFO]   ✓ cohere provider: ping 成功 (latency 142ms)
[INFO] 🎉 部署完成
```

## Checklist

### 通用项
- [x] 遵循代码规范（§7）
- [x] 同步更新文档（§14）
- [x] 追加 CHANGELOG.md [Unreleased]（§12）
- [x] CI 全部 job 通过
- [x] 无遗留调试代码（`set -x` / `echo debug`）
- [x] 无敏感信息（API Key 已用 `demo` 占位，未提交真 Key）

### Provider 特定项
- [x] 新增 provider 已加入 README 支持矩阵
- [x] 新增 provider 已在冒烟测试矩阵中
- [x] 相关 env 变量已在 SECURITY.md「环境变量」清单中记录
- [x] 至少 1 个 reviewer 已 @

/cc @wanglongde @cohere-team-member
````

**最小可接受版本**（紧急修复场景）：

````markdown
## 改动类型
- [x] Feature

## 改动说明
新增 cohere provider，使用 COHERE_API_KEY 环境变量。
完整说明见 #87，diff 已在本地 + CI 双重验证。

## 关联 Issue
Fixes #87

## 测试
- [x] bash -n 通过
- [x] shellcheck 通过
- [x] 完整部署 1 次跑通
````

#### D.4 Commit 列表组织

> 本 PR 共 **3 个 commit**，按「**原子提交**」原则组织。

**Commit 1**（基础设施）：

```bash
$ git log --oneline -3
a1b2c3d docs(readme): add Cohere to supported providers table
e4f5g6h feat(provider): add cohere provider with OpenAI-compatible API
i7j8k9l test(setup): add cohere to smoke test matrix
```

**Commit 1 详情**：

```bash
$ git show e4f5g6h
commit e4f5g6h8a9b0c1d2e3f4g5h6i7j8k9l0m1n2o3
Author: 王龙德 <wanglongde@hotmail.com>
Date:   Wed Jun 17 09:15:23 2026 +0800

    feat(provider): add cohere provider with OpenAI-compatible API

    Adds `cohere` provider via COHERE_API_KEY env var. Uses
    Cohere's OpenAI-compatible endpoint at
    https://api.cohere.ai/compatibility/v1 to minimize code surface.

    Closes #87

    Signed-off-by: 王龙德 <wanglongde@hotmail.com>

 setup-opencode-wsl.sh | 28 ++++++++++++++++++++++++++++
 1 file changed, 28 insertions(+)
```

**Commit 拆分原则**：
- ✅ 1 个 commit = 1 个独立可回滚的变更
- ✅ 顺序：核心功能 → 测试 → 文档（CI 友好）
- ❌ 避免「fix typo」单独成 commit（用 `git commit --fixup` 合并）

**合并前 rebase 整理**（如有 fixup）：

```bash
git rebase -i --autosquash main
# 自动把 fixup! commit 合并到原始 commit
git push --force-with-lease
```

#### D.5 Review 互动流程

> **作者视角**：提 PR → 等 Review → 响应反馈 → 修复 → 再次推。

**时间线**：

```markdown
[09:30] 作者提 PR #145
[09:31] CI 自动开始跑
[09:35] CI 全绿 ✓
[10:15] Reviewer A 评论: "整体不错，2 个小问题"
[10:18] 作者响应: "收到，1 小时内修好"
[10:45] 作者 push 修复 commit
[10:46] CI 重跑
[10:50] CI 全绿 ✓
[11:00] Reviewer A 评论: "LGTM ✓"
[11:05] 维护者 squash merge
[11:05] PR #145 自动关闭
[11:06] Issue #87 因 "Fixes #87" 自动关闭
```

**Review 评论示例**：

```markdown
# ✅ 好的评论（具体、可操作）
> L42 `baseURL` 写死为 `https://api.cohere.ai/compatibility/v1`，
> 建议用 `COHERE_BASE_URL` env var 允许用户自定义（如同 openai 的 `OPENAI_BASE_URL`）

> 冒烟测试里 `cohere` 的 latency 142ms 看起来偏高，
> 是不是没复用 keep-alive？建议加上 `-H 'Connection: keep-alive'`

# ❌ 不好的评论（空泛、不可操作）
> 不太好
> 改改
> 这块代码很烂
```

**作者响应示例**：

```markdown
# ✅ 好的响应
> 收到，已在 0a1b2c3 修复：
> 1. `COHERE_BASE_URL` env var 已支持，默认值保持原样
> 2. keep-alive header 已加，重新跑冒烟测试 latency 降至 38ms
>
> 麻烦再 review 一下，谢谢！

# ❌ 不好的响应
> 不改
> 你是错的
> LMAO
```

**遇到分歧时**：

```markdown
> 我理解你的顾虑，但目前的实现是故意这样的：
> - 理由 1：...（技术约束）
> - 理由 2：...（向后兼容）
> - 理由 3：...（性能考虑）
>
> 如果你有更优方案，欢迎提个 RFC 讨论。本次 PR 维持现状。
```

#### D.6 CI 失败 → 修复 → 重推

> **常见 CI 失败原因及处理**（继承 §10.6）。

**情景 1：ShellCheck warning**

```markdown
[CI 报错]
setup-opencode-wsl.sh:125:9: warning: Use 'cd ... || exit' instead of '|| exit 1'. [SC2164]

[本地复现]
$ shellcheck -S warning setup-opencode-wsl.sh
... 同上 ...

[修复]
$ vim setup-opencode-wsl.sh  # 改 L125
$ git diff
-  cd "$opencode_config_dir" || exit 1
+  cd "$opencode_config_dir" || exit
$ git add .
$ git commit --fixup=HEAD
$ git push --force-with-lease

[CI 自动重跑]
✓ All checks passed
```

**情景 2：测试失败**

```markdown
[CI 报错]
Error: cohere provider not found in opencode.json

[本地复现]
$ COHERE_API_KEY=demo ./setup-opencode-wsl.sh --providers cohere --no-smoke
$ cat ~/.config/opencode/opencode.json | jq .provider
{
  "deepseek": {...},
  "anthropic": {...}
  # 缺 cohere！
}

[根因]
$ git diff main...HEAD
+  # 漏写 case "cohere)" 分支

[修复]
$ vim setup-opencode-wsl.sh  # 补 case 分支
$ git add .
$ git commit --fixup=HEAD
$ git push --force-with-lease
```

#### D.7 Rebase + Force-push

> 提 PR 期间 main 有新 commit，必须 rebase。

**触发场景**：

```bash
# 你提了 PR #145 后，main 又有新 commit
$ git fetch origin
$ git log --oneline main..HEAD
# 显示 main 比你的分支旧很多
# 或：你的分支和 main 分叉
```

**正确做法**：

```bash
# 1) 切到你的功能分支
git checkout feat/provider-cohere

# 2) rebase 到最新 main
git rebase origin/main

# 3) 解决冲突（如果有）
#    - 编辑冲突文件
#    - git add <file>
#    - git rebase --continue

# 4) 安全 force-push（推荐 --force-with-lease 而非 --force）
git push --force-with-lease origin feat/provider-cohere

# 5) PR 自动同步（GitHub 会更新 PR 的 commit 列表）
```

**❌ 危险做法**（请避免）：

```bash
# 这些都会覆盖远端历史，**禁止**：
git push --force origin feat/provider-cohere  # 不用 --force-with-lease
git push --no-verify --force origin ...        # 跳过 hooks
```

#### D.8 Stacked PR 实战

> 当 Cohere provider 需要拆成 2 个 PR 时（PR 太大时）。

**场景**：发现 Cohere 还有个特殊功能「custom rerank model」需要单独测试。

**拆分策略**：

```
PR #145 (基础)           PR #146 (扩展)
├─ feat(provider):        ├─ feat(provider):
│  add cohere base        │  add cohere rerank
├─ docs(readme):          ├─ test(setup):
│  cohere in matrix       │  cohere rerank test
└─ test(setup):           └─ docs(readme):
   cohere ping               cohere rerank model
```

**PR #146 描述**：

```markdown
## 关联 Issue
- Part of #87（Cohere provider 主 Issue）
- Depends on #145（基础 PR，必须先合并）

## 改动说明
本 PR 依赖 #145 提供的 `cohere` provider 基础。
在 #145 合并后，本 PR 可独立 Review 和合并。

新增 Cohere 的 Rerank 模型支持：
- `COHERE_RERANK_MODEL` env var
- 冒烟测试覆盖 rerank 端点
- README 更新示例

## 测试
- [x] 在 #145 合并后的代码上测试通过
- [x] 不破坏 #145 的现有功能
- [x] 单独跑 PR #146 也会失败（因为缺基础），属预期
```

**等待合并的节奏**：

```markdown
[Day 1] 提 PR #145
[Day 2] 提 PR #146 (Depends on #145)
[Day 3] #145 合并 → 自动重跑 #146 CI → 通过
[Day 4] #146 合并
```

#### D.9 合并后的状态

> **Squash 合并**是本项目默认策略（§10.8）。

**合并前 PR 状态**：

```markdown
PR #145: feat(provider): add Cohere provider with OpenAI-compatible API
  └─ 3 commits
     ├─ a1b2c3d docs(readme): add Cohere to supported providers table
     ├─ e4f5g6h feat(provider): add cohere provider with OpenAI-compatible API
     └─ i7j8k9l test(setup): add cohere to smoke test matrix
  └─ 0 conversations
  └─ 5 file changes, 47 additions(+), 0 deletions(-)
  └─ ✓ All checks passed
  └─ ✓ 1 approving review
  └─ ✓ No merge conflicts
```

**Squash 合并**：

```bash
# 维护者点击 "Squash and merge" 按钮
# GitHub 自动生成单个 commit：
#   "feat(provider): add Cohere provider with OpenAI-compatible API (#145)"
```

**合并后 main 的 commit**：

```bash
$ git log --oneline -3
3f4g5h6  feat(provider): add Cohere provider with OpenAI-compatible API (#145)
z9a8b7c  chore: bump opencode to v1.17.8 (#144)
y8x7w6v  docs: clarify ufw rule priority (#143)
```

**main 的线性历史保持**：

```bash
$ git log --graph --oneline -10
* 3f4g5h6  feat(provider): add Cohere provider (#145)
* z9a8b7c  chore: bump opencode (#144)
* y8x7w6v  docs: clarify ufw rule priority (#143)
* x7w6v5u  fix(setup): handle missing /etc/os-release (#142)
* ...
```

**自动关闭的 Issue**：

```markdown
Issue #87 [CLOSED via PR #145]
  "Add Cohere provider to setup-opencode-wsl.sh"
  └─ Closed by commit 3f4g5h6
  └─ Closing comment: "Resolved by #145"
```

#### D.10 PR 提交速查表

> 打印贴墙，每天看 3 遍。

| 阶段 | 必做 | 严禁 |
|------|------|------|
| 提 PR 前 | self-review / rebase 到最新 main / 跑完整本地测试 | `git push --force` / 提交调试代码 |
| 提 PR 时 | 填 6 段描述 / @ 相关 reviewer / 加标签 | 描述只写「WIP」 |
| CI 红 | 本地复现 / 修复 / `--force-with-lease` | `[skip ci]` / `--admin` 合并 |
| Review 反馈 | 24h 内首次响应 / 解释 vs 顺从 | 吵架 / 「不改」 |
| 合并前 | rebase 整理 / squash fixup / CI 全绿 | merge commit（除非大型 feature） |
| 合并后 | 删功能分支 / 同步本地 main / 庆祝 🎉 | 立刻提下一个巨型 PR |

> 💡 **彩蛋**：把这份附录打印出来，贴在显示器旁边。提 PR 前过一遍，
> 平均能让你的合并时间从 5 天缩短到 24 小时。

---