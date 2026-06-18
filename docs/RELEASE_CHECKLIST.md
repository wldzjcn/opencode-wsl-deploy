# 📋 发版清单 (Release Checklist)

> 本文档是项目发版的标准 SOP（Standard Operating Procedure）。
> **每次发版前打印本清单，逐项打勾。**
>
> 目标读者：项目维护者
> 配套阅读：[CONTRIBUTING.md §16 发布流程](../CONTRIBUTING.md#-发布流程)

## 快速跳转

| 阶段 | 时间 | 跳转 |
|------|------|------|
| **T-7 天**：发版前一周 | 1-2 小时 | [→](#1-发版前一周-t-7-天) |
| **T-3 天**：发版前三天 | 30 分钟 | [→](#2-发版前三天-t-3-天) |
| **T-1 天**：发版前一天 | 2 小时 | [→](#3-发版前一天-t-1-天) |
| **T+0 天**：发版当天 | 1 小时 | [→](#4-发版当天-t-0-天) |
| **T+1 天**：发版后一天 | 30 分钟 | [→](#5-发版后一天-t-1-天) |
| **附录**：模板 | — | [→](#6-模板) |

---

## 1. 发版前一周 (T-7 天)

> 目标：确定发版范围、评估 SemVer、通知社区

### 1.1 收集待发版 PR

```bash
# 列出从上次发版至今的 PR
gh pr list --state merged --json number,title,mergedAt \
  --template '{{range .}}{{.mergedAt}} #{{.number}} {{.title}}{{"\n"}}{{end}}' \
  | sort
```

- [ ] 列出所有待发版 PR（按合并时间排序）
- [ ] 分类：
  - ✨ Feature（影响 SemVer MINOR）
  - 🐛 Bug Fix（影响 SemVer PATCH）
  - 💥 Breaking Change（影响 SemVer MAJOR）
  - 📝 Docs / 🚀 Perf / 🎨 Style（影响 PATCH）

### 1.2 评估 SemVer

**决策矩阵**：

| 变更类型 | SemVer 增量 | 触发条件 |
|---------|------------|---------|
| 🐛 Bug 修复 | **PATCH** | 修复但不破坏 API |
| ✨ 新功能（向后兼容） | **MINOR** | 新增功能 / 新增参数 |
| 💥 破坏性变更 | **MAJOR** | 参数重命名 / 不兼容升级 / 必填项变更 |
| 📝 Docs / 杂项 | **PATCH** | 不影响行为 |

**当前发版类型**（在方框打勾）：

- [ ] **PATCH**（如 v1.0.0 → v1.0.1）
- [ ] **MINOR**（如 v1.0.0 → v1.1.0）
- [ ] **MAJOR**（如 v1.0.0 → v2.0.0）

### 1.3 通知社区

- [ ] 在 GitHub Discussions 发"发版预告"
  - 包含：本版本主要变更 + 发版日期
  - 模板见 [§6.1 发版预告模板](#61-发版预告模板)
- [ ] 邀请测试（如有 Beta 阶段）
- [ ] 标记为 Milestone（如使用 GitHub Milestones）

### 1.4 准备发版 PR

- [ ] 创建 `release/vX.Y.Z` 分支
- [ ] 创建 `chore: prepare vX.Y.Z release` PR
- [ ] PR 内容应**只包含**版本号 / CHANGELOG / 文档更新
- [ ] 不应在 release PR 混入新功能

---

## 2. 发版前三天 (T-3 天)

> 目标：全量回归测试、文档 review

### 2.1 全量测试

- [ ] CI 全部 job 通过（GitHub Actions / 实际环境）
- [ ] 在干净 WSL 环境跑一次完整部署
  ```bash
  # 创建临时 WSL 实例
  wsl --export Ubuntu-24.04 /tmp/ubuntu-clean.tar
  wsl --import Ubuntu-24.04-test /tmp/ubuntu-test /tmp/ubuntu-clean.tar
  
  # 在测试实例跑脚本
  wsl -d Ubuntu-24.04-test -- bash -c "
    export DEEPSEEK_API_KEY='test-key'
    curl -fsSL https://raw.githubusercontent.com/.../setup-opencode-wsl.sh | bash
  "
  ```
- [ ] 跑 2 次验证幂等性
- [ ] 跑 --uninstall 验证清理完整

### 2.2 文档 review

- [ ] README.md 所有命令示例都跑过
- [ ] CHANGELOG.md 完整无遗漏
- [ ] 所有内部链接有效（用 `markdown-link-check` 工具）
- [ ] 拼写检查（用 `codespell` 或 `aspell`）

### 2.3 翻译 review（如适用）

- [ ] 检查 i18n 翻译是否跟上
- [ ] 关键术语在所有语言中一致

---

## 3. 发版前一天 (T-1 天)

> 目标：最终化 CHANGELOG、写 release notes

### 3.1 最终化 CHANGELOG

- [ ] 把 `[Unreleased]` 段改写为新版本号
- [ ] 在版本号下加发版日期（`## [X.Y.Z] - YYYY-MM-DD`）
- [ ] 在文件顶部加新版本链接（`## [X.Y.Z]: https://...`）
- [ ] 模板见 [§6.2 CHANGELOG 模板](#62-changelog-模板)

### 3.2 写 Release Notes

- [ ] 草拟 GitHub Release 内容
- [ ] 包含：本版本亮点 + 完整变更列表 + 升级指南（如 BREAKING）
- [ ] 模板见 [§6.3 Release Notes 模板](#63-release-notes-模板)

### 3.3 通知二次

- [ ] 在 Discussions 通知"明天发版"
- [ ] 提醒 reviewer 准备好合并

---

## 4. 发版当天 (T+0 天)

> 目标：执行发版、合并、发布

### 4.1 更新版本号

- [ ] 编辑 `setup-opencode-wsl.sh` 顶部 `SCRIPT_VERSION="X.Y.Z"`
- [ ] 编辑 `docs/PR_EXAMPLE.md` 等引用版本号的文档（如有）
- [ ] 提交：`git commit -s -m "chore(release): bump to vX.Y.Z"`

### 4.2 合并 Release PR

- [ ] 确保所有 CI 通过
- [ ] 至少 1 个 maintainer approve
- [ ] **Squash and merge**（保持 linear history）
- [ ] 验证 main 分支 commit 历史：
  ```bash
  git log --oneline -5
  ```

### 4.3 打 Tag

```bash
# 1) 创建带注释的 tag
git tag -a vX.Y.Z -m "Release vX.Y.Z

主要变更：
- ✨ ...
- 🐛 ...
- 📝 ..."

# 2) 推送 tag
git push origin vX.Y.Z

# 3) 验证
git tag -l "vX.Y.Z"
git ls-remote --tags origin | grep vX.Y.Z
```

### 4.4 触发 release workflow（如配置）

- [ ] 验证 `.github/workflows/release.yml` 自动跑
- [ ] 检查 release artifact 是否生成

### 4.5 发布 GitHub Release

- [ ] 在 GitHub → Releases → "Draft a new release"
- [ ] 选择刚 push 的 tag
- [ ] Release title：`vX.Y.Z`
- [ ] 描述：粘贴 Release Notes
- [ ] 勾选 "Set as the latest release"
- [ ] **发布**

### 4.6 更新文档

- [ ] 更新 README.md 顶部 badge 版本号
  ```markdown
  [![Version](https://img.shields.io/badge/version-X.Y.Z-blue.svg)](CHANGELOG.md)
  ```
- [ ] 提交：`git commit -s -m "docs: update badge to vX.Y.Z"`

---

## 5. 发版后一天 (T+1 天)

> 目标：监控问题、社区公告、复盘

### 5.1 监控 issue

- [ ] 24h 内密切监控 GitHub Issues
- [ ] 标记"regression"标签（如有）
- [ ] 准备 hotfix（如果发现严重 bug）

### 5.2 社区公告

- [ ] 在 GitHub Discussions 发"vX.Y.Z 已发布"公告
- [ ] 包含：链接到 GitHub Release
- [ ] 在 README / 官网（如果有）公告
- [ ] 通知邮件列表（如果有）

### 5.3 复盘

- [ ] 记录发版过程中的问题
- [ ] 估算下次发版日期
- [ ] 改进发版 SOP（如有）

---

## 6. 紧急发版（Hotfix）

> 当发现严重 bug 或安全漏洞时，绕过常规发版周期。

### 6.1 触发条件

- 🚨 安全漏洞（CVSS ≥ 7.0）
- 🚨 数据丢失风险
- 🚨 关键功能完全不可用
- 🚨 部署后大量用户报错

### 6.2 流程简化

```bash
# 1) 从 main 创建 hotfix 分支
git checkout main
git checkout -b hotfix/vX.Y.Z+1

# 2) 修复 + 测试
# ...

# 3) 提 PR，标注 [HOTFIX]
gh pr create --base main --title "hotfix: 修复 XXX [HOTFIX]" --label "hotfix"

# 4) 维护者**直接 Approve + 合并**（无需等 24h）

# 5) 立即打 tag + 发布
```

### 6.3 后续

- [ ] 在 CHANGELOG 标注 `[HOTFIX]`
- [ ] 在 Release Notes 顶部强调
- [ ] 通知所有用户

---

## 7. 模板

### 7.1 发版预告模板

```markdown
# 📢 vX.Y.Z 发版预告

我们计划于 **YYYY-MM-DD** 发布 vX.Y.Z 版本。

## 主要变更
- ✨ [Feature 1]
- 🐛 [Bug fix 1]
- 📝 [Doc 1]

## Breaking Changes（如有）
- ⚠️ [变更描述 + 升级指南]

## 测试
- [ ] Beta 测试周期：YYYY-MM-DD ~ YYYY-MM-DD
- [ ] 如何参与：在 #testing 频道报名

## 反馈
发现问题请开 [Issue](https://github.com/.../issues)。
```

### 7.2 CHANGELOG 模板

```markdown
## [X.Y.Z] - YYYY-MM-DD

### ✨ Added（新增）
- ...

### 🐛 Fixed（修复）
- ...

### 💥 Breaking Changes（破坏性变更）
- **行为变更**：...
- **迁移指南**：...
```

### 7.3 Release Notes 模板

```markdown
# 🚀 vX.Y.Z 发布

**发布日期**：YYYY-MM-DD
**类型**：MINOR / PATCH / MAJOR
**升级方式**：`./setup-opencode-wsl.sh`（已部署用户直接重跑即可）

## 🌟 主要亮点

- ✨ **Feature 1**：[一句话描述 + 链接]
- 🐛 **Bug fix 1**：[描述影响范围]

## 📊 变更统计

- 5 个新功能
- 12 个 bug 修复
- 3 篇文档更新
- 共 18 个 PR

## ⬆️ 升级指南

### 从 v1.0.0 升级到 v1.1.0

无破坏性变更，直接重跑部署脚本：

\`\`\`bash
./setup-opencode-wsl.sh
\`\`\`

### 从 v0.x 升级到 v1.0.0（如有）

⚠️ **破坏性变更**：

1. 旧版配置 `~/.config/opencode/config.json` 已迁移到 `opencode.json`
2. 运行迁移脚本：
   \`\`\`bash
   ./setup-opencode-wsl.sh --migrate
   \`\`\`

## 📋 完整变更列表

[链接到 CHANGELOG.md]

## 🙏 致谢

感谢以下贡献者（按字母排序）：
@alice, @bob, @carol

## 📥 下载

- [Source code (tar.gz)](https://github.com/.../archive/vX.Y.Z.tar.gz)
- [Source code (zip)](https://github.com/.../archive/vX.Y.Z.zip)
```

### 7.4 发版 PR 模板

```markdown
# chore(release): prepare vX.Y.Z

## 变更
- [ ] 更新 `setup-opencode-wsl.sh` 顶部 `SCRIPT_VERSION="X.Y.Z"`
- [ ] 更新 `CHANGELOG.md`（把 [Unreleased] 改写为 [X.Y.Z]）
- [ ] 更新 README badge（如适用）

## 发版类型
- [ ] PATCH
- [ ] MINOR
- [ ] MAJOR

## 预发版检查
- [x] CI 全绿
- [x] 全量测试通过
- [x] 文档 review 完成
- [x] Release Notes 已写好

## 发布日期
YYYY-MM-DD

/cc @maintainers
```

---

## 8. 角色分工

### 8.1 角色定义

| 角色 | 职责 | 当前人员 |
|------|------|---------|
| **Release Manager** | 主导整个发版流程 | @wanglongde |
| **Tester** | 跑全量测试 | TBD |
| **Reviewer** | Review 发版 PR | @core-team |
| **Announcer** | 社区公告 | @wanglongde |

### 8.2 交接清单

每次发版后，更新本节：

| 发版 | Release Manager | Tester | Reviewer | 备注 |
|------|---------------|--------|---------|------|
| v1.0.0 | @wanglongde | @wanglongde | @wanglongde | 首个版本 |
| v1.0.1 | | | | |
| v1.1.0 | | | | |

---

## 9. 发版后 7 天回顾

发版后 7 天填写：

### 9.1 数据
- 7 天内 issue 数：__ 个
- 7 天内 hotfix 数：__ 个
- 7 天内社区反馈：__ 条

### 9.2 问题
- 漏测的场景：__ 
- 文档不清楚的地方：__
- 用户投诉的痛点：__

### 9.3 改进项
- 下次发版要新增的检查：__
- 流程优化建议：__

---

## 相关链接

- 🔍 [REVIEW_GUIDE.md](REVIEW_GUIDE.md) — Reviewer 视角
- 🏗️ [ARCHITECTURE.md](ARCHITECTURE.md) — 系统架构
- 🤝 [CONTRIBUTING.md §16 发布流程](../CONTRIBUTING.md#-发布流程)
- 📚 [docs/README.md](README.md) — 文档中心索引

---

**让发版成为可重复、可验证、可改进的工程实践。**
