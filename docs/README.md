# 📚 文档中心

> 本目录收录项目所有**长生命周期文档**（区别于 README / CHANGELOG 等根目录文件）。
> 短生命周期、面向用户的内容保留在根目录。

## 文档索引

| 文档 | 类型 | 主题 | 状态 | 推荐读者 |
|------|------|------|------|---------|
| [README.md](README.md) | 索引 | 文档中心入口（当前文件） | ✅ 稳定 | 所有人 |
| [PR_EXAMPLE.md](PR_EXAMPLE.md) | 实操示例 | PR 提交完整流程（含可 copy-paste 模板） | ✅ 稳定 | 所有贡献者 |
| [FAQ.md](FAQ.md) | FAQ | 8 大类 29 个常见问题与故障排查 | ✅ 稳定 | 终端用户、新贡献者 |
| [ARCHITECTURE.md](ARCHITECTURE.md) | 架构 | 4 层系统架构、8 步部署流程、5 层安全模型 | ✅ 稳定 | 维护者、新加入者 |
| [REVIEW_GUIDE.md](REVIEW_GUIDE.md) | 流程 | Reviewer 评审指南（4 角色、8 维度、5 决策） | ✅ 稳定 | 维护者、核心贡献者 |
| [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) | 流程 | 发版清单（T-7/T-3/T-1/T+0/T+1 完整 SOP） | ✅ 稳定 | 维护者 |
| [FINAL_SUMMARY.md](FINAL_SUMMARY.md) | 历程 | 23 个原始请求 + 7 次"继续" + 17 commit 完整脉络 | ✅ 稳定 | 新贡献者、回顾者 |

## 目录结构

```
docs/
├── README.md                ← 本文件（文档索引）
├── PR_EXAMPLE.md            ← PR 提交完整示例（拆分自 CONTRIBUTING.md §附录 D）
├── FAQ.md                   ← 8 大类 29 个常见问题
├── ARCHITECTURE.md          ← 系统架构（4 层、8 步、5 层安全）
├── REVIEW_GUIDE.md          ← Reviewer 评审指南
├── RELEASE_CHECKLIST.md     ← 发版清单 SOP
└── FINAL_SUMMARY.md         ← 工程化收尾总结（23 请求 + 7 继续 + 17 commit）
```

## 读者路径

### 🆕 我是新贡献者

按顺序读这 3 个文件，约 30 分钟可建立完整心智模型：

1. 根目录 [`../README.md`](../README.md) — 了解项目能做什么、怎么用
2. [FAQ.md](FAQ.md) — **先查这里**：8 大类 29 个常见问题，可能已解决你的疑问
3. [`../CONTRIBUTING.md`](../CONTRIBUTING.md) **§10** — PR 提交规范
4. [PR_EXAMPLE.md](PR_EXAMPLE.md) — 完整 PR 提交流程演示

**提 PR 前必看**：

- [PR_EXAMPLE.md#D.2](PR_EXAMPLE.md#d2-pr-标题示例) — 标题怎么写
- [PR_EXAMPLE.md#D.3](PR_EXAMPLE.md#d3-pr-描述完整模板) — 描述怎么填
- [PR_EXAMPLE.md#D.6](PR_EXAMPLE.md#d6-ci-失败--修复--重推) — CI 红了怎么办

### 🛠️ 我是项目维护者

| 场景 | 文档 |
|------|------|
| 处理 Review 反馈 | [PR_EXAMPLE.md#D.5](PR_EXAMPLE.md#d5-review-互动流程) |
| 合并 PR 决策 | [`../CONTRIBUTING.md`](../CONTRIBUTING.md) §10.7-10.8 |
| 发版前 | [`../CONTRIBUTING.md`](../CONTRIBUTING.md) §16 + _RELEASE_CHECKLIST.md（计划）_ |
| 紧急修复 | [`../CONTRIBUTING.md`](../CONTRIBUTING.md) §16.3 SemVer 决策 + [`../SECURITY.md`](../SECURITY.md) |
| 评审者入门 | _REVIEW_GUIDE.md（计划）_ |

### 👤 我是终端用户

1. [`../README.md`](../README.md) §1-4 — 快速上手
2. [FAQ.md](FAQ.md) — **第一站**：8 大类 29 个常见问题与故障排查
3. 复杂配置 — 根 README §5-7 对应到 `setup-opencode-wsl.sh` 的参数说明
4. 进阶玩法 — 根 README §12 自定义扩展

## 文档规范

### 新增文档要求

- **文件名**：UPPER_SNAKE_CASE（如 `PR_EXAMPLE.md`）或 kebab-case（如 `release-checklist.md`），**避免中文 / 特殊字符**
- **位置**：`docs/` 根目录；如需分类，最多一层子目录（如 `docs/ci/`）
- **顶部**：1-2 句话说明文档目的与适用读者
- **主标题**：H1（`#`），一个文件**只允许一个 H1**
- **元信息**（可选 frontmatter）：

  ```yaml
  ---
  title: 文档标题
  description: 一句话描述
  audience: 新贡献者 | 维护者 | 终端用户
  last_updated: 2026-06-17
  ---
  ```

### 文档状态

| 标记 | 含义 |
|------|------|
| ✅ 稳定 | 已上线，频繁引用，可放心参考 |
| 🚧 草稿 | 内容不完整或待审阅，谨慎参考 |
| 🔜 计划 | 计划编写但尚未存在 |
| ❌ 弃用 | 保留供参考但不再维护，文件顶部有 `DEPRECATED` 标记 |

### 命名约定

| 类型 | 命名风格 | 示例 |
|------|---------|------|
| 实操示例 | `*_EXAMPLE.md` | `PR_EXAMPLE.md` |
| 架构文档 | `ARCHITECTURE.md` / `ARCH_*.md` | `ARCH_DEPLOY.md` |
| FAQ | `FAQ.md` | — |
| 流程清单 | `*_CHECKLIST.md` | `RELEASE_CHECKLIST.md` |
| 指南 | `*_GUIDE.md` | `REVIEW_GUIDE.md` |
| 参考 | `*_REFERENCE.md` | `CLI_REFERENCE.md` |

## 维护流程

### 新增文档

1. 在本 README 的「**文档索引**」表格添加一行
2. 在「**目录结构**」代码块添加文件位置
3. 如果有交叉引用，更新相关文档
4. 在 [`../CHANGELOG.md`](../CHANGELOG.md) `[Unreleased]` 段记录
5. 提 PR 时在描述中说明新增文档的目的

### 更新文档

- **单文件更新**：在 PR 描述的「**改动说明**」段写明影响范围
- **关联文件更新**：同步更新本 README 的对应条目
- **重大重构**：在 CHANGELOG 加 `[重构]` 标签

### 废弃文档

1. 状态改为「❌ 弃用」
2. 文件顶部加 `<!-- DEPRECATED: use XXX.md instead -->` 标记
3. 在本 README 表格中加废弃原因
4. 保留 **1 个大版本** 后删除
5. 任何引用该文档的位置改指替代文档

## 链接到本目录

如需在其他文档引用本目录：

```markdown
更多文档见 [docs/README.md](docs/README.md)
```

## 相关链接

- 根目录 [`README.md`](../README.md)
- 贡献指南 [`CONTRIBUTING.md`](../CONTRIBUTING.md)
- 变更日志 [`CHANGELOG.md`](../CHANGELOG.md)
- 安全政策 [`SECURITY.md`](../SECURITY.md)
- 许可证 [`LICENSE`](../LICENSE)
- 项目工具 [`../tools/README.md`](../tools/README.md)
