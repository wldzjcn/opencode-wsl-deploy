<!--
感谢你提 PR！🎉

请确保：
1. 标题遵循 Conventional Commits 规范 (feat: / fix: / docs: / refactor: 等)
2. 已关联相关 Issue (Fixes #xxx 或 Refs #xxx)
3. 已阅读 [CONTRIBUTING.md](../../blob/main/CONTRIBUTING.md)
4. 所有 checkbox 都已勾选
-->

## 改动说明

<!-- 1-3 句话说明这个 PR 做了什么，为什么需要 -->

## 改动类型

<!-- 勾选所有适用的 -->

- [ ] 新功能 (feat)
- [ ] Bug 修复 (fix)
- [ ] 文档改进 (docs)
- [ ] 重构 (refactor)
- [ ] CI / 构建 (ci/chore)
- [ ] 性能优化 (perf)
- [ ] 测试改进 (test)
- [ ] 破坏性变更 (BREAKING CHANGE)

## 关联 Issue

<!-- 关联的 Issue 编号，Fixes 自动关闭，Refs 仅引用 -->

- Fixes #
- Refs #

## 测试清单

<!-- 勾选已跑过的测试 -->

- [ ] `bash -n setup-opencode-wsl.sh` 通过
- [ ] `shellcheck setup-opencode-wsl.sh` 通过（0 警告）
- [ ] `./setup-opencode-wsl.sh --help` 输出正常
- [ ] 在已部署环境跑 2 次（验证幂等性）
- [ ] 新功能加了对应测试
- [ ] 在真实 WSL 环境跑通

## 截图 / 日志（如适用）

<!-- 粘贴输出、截图、动画等帮助 reviewer 理解 -->

```bash
# 粘贴相关命令输出
```

## Checklist

- [ ] 代码符合 [代码规范](../../blob/main/CONTRIBUTING.md#-代码规范)
- [ ] 已更新 [README.md](../../blob/main/README.md) 相关章节（如需）
- [ ] 已在 [CHANGELOG.md](../../blob/main/CHANGELOG.md) `[Unreleased]` 区块追加
- [ ] 提交信息遵循 [Conventional Commits](../../blob/main/CONTRIBUTING.md#-提交规范-conventional-commits)
- [ ] 已在本地 rebase 到最新 `main`
- [ ] 没有合并冲突
- [ ] 自我 Review 过 diff

## 额外说明

<!-- 其他 reviewer 需要知道的信息 -->

---

> 💡 **Review SLA**: 1-3 天首次响应，3-7 天完成 Review
> 📖 详细流程见 [CONTRIBUTING.md §7](https://github.com/wanglongde/opencode-wsl-deploy/blob/main/CONTRIBUTING.md#-pull-request-流程)
