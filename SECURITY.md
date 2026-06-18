# Security Policy

> 🔒 我们非常重视本项目与用户的安全。
> 本文档说明如何报告安全漏洞、我们的响应流程、以及用户应采取的安全实践。

---

## 📋 目录

- [支持的版本](#-支持的版本)
- [🚨 报告漏洞](#-报告漏洞)
- [⏱️ 响应流程与时间](#️-响应流程与时间)
- [📊 严重性评级（CVSS）](#-严重性评级cvss)
- [🛠️ 安全更新政策](#️-安全更新政策)
- [🔐 用户安全最佳实践](#-用户安全最佳实践)
- [⚠️ 已知安全问题](#️-已知安全问题)
- [🧩 第三方组件安全](#-第三方组件安全)
- [🙏 安全致谢](#-安全致谢)
- [📜 许可证与免责](#-许可证与免责)
- [📞 联系方式](#-联系方式)

---

## 🟢 支持的版本

下表列出当前获得安全更新的版本：

| 版本 | 支持状态 | 备注 |
|---|---|---|
| **v1.0.x** | ✅ 积极支持 | 当前主线，接收安全更新 |
| **v0.x.x** | ❌ 不再支持 | 1.0 之前的版本，强烈建议升级 |
| **Git `main` 分支** | ⚠️ 预发布 | 可能含未发布的安全修复，不建议生产使用 |

### 升级建议

- **始终使用最新稳定版**：https://github.com/wanglongde/opencode-wsl-deploy/releases/latest
- **生产环境**：仅使用打了 tag 的 release 版本
- **CI/CD**：固定到具体版本（如 `v1.0.0`），避免自动跟随 main

---

## 🚨 报告漏洞

### 推荐方式（私密渠道）

**请勿在公开 GitHub Issue 报告安全漏洞**。

请通过以下私密渠道之一联系我们：

| 渠道 | 联系方式 | 推荐度 |
|---|---|---|
| 📧 **Email** | wanglongde@hotmail.com | ⭐⭐⭐⭐⭐ 最快 |
| 🔒 **GitHub Security Advisories** | [Report a vulnerability](https://github.com/wanglongde/opencode-wsl-deploy/security/advisories/new) | ⭐⭐⭐⭐ |
| 💬 **Signal** | 联系邮件获取 Signal 号 | ⭐⭐⭐ |

> **首选 Email**，因为 GitHub Security Advisories 需维护者先配置，且可能延迟收到通知。

### 报告加密（可选）

如担心 Email 传输安全：

1. **PGP/GPG 加密**：发邮件前先联系我们获取公钥
2. **加密压缩包**：用 7-Zip / GPG 加密附件
3. **线下传递**：极端情况下，可面交 U 盘

### 应提供的信息

请尽可能包含以下内容（不全也可，但越详细越快）：

```markdown
## 漏洞类型
<!-- 例: RCE / 权限提升 / 信息泄露 / DoS / 注入 / 越权访问 -->

## 影响范围
- 受影响版本: v1.0.0
- 受影响组件: setup-opencode-wsl.sh (step_install)
- 受影响环境: Ubuntu 24.04, systemd enabled, WSL 2

## 漏洞描述
<!-- 1-3 句话 -->

## 复现步骤
1. 跑 `setup-opencode-wsl.sh -p attacker-controlled-provider`
2. ...
3. ...

## 概念验证（PoC）
```bash
# 最小复现命令
```

## 影响评估
<!-- 攻击者能做什么？影响多少用户？需要什么前置条件？ -->

## 建议修复方案
<!-- 如有 -->

## 你的信息
- 报告者: [可选, 实名/匿名/GitHub handle]
- 联系方式: [email/Twitter/etc]
- 是否已公开: [否 / 仅在私人仓库 / 已公开链接]
```

### 报告 SLA

| 阶段 | 时间 |
|---|---|
| 确认收到 | ≤ 24 小时 |
| 初步评估 | ≤ 72 小时 |
| 严重漏洞修复 | ≤ 7 天 |
| 中等漏洞修复 | ≤ 30 天 |
| 低等漏洞修复 | 下一版本 |

### 我们承诺

- ✅ **不会**因你报告漏洞而起诉你
- ✅ **不会**要求你先签 NDA（除非是极严重漏洞）
- ✅ **会**在修复后公开致谢（除非你要求匿名）
- ✅ **会**在公开前通知你，给予合理时间窗口

---

## ⏱️ 响应流程与时间

### 标准流程

```
T+0    你提交报告
  ↓
T+24h  我们确认收到（自动回复或人工）
  ↓
T+72h  初步评估：确认是否为真漏洞、严重级别、影响范围
  ↓
T+7d   制定修复方案（critical/high）
  ↓
T+30d  发布修复版本（含 CVE 编号 + Security Advisory）
  ↓
T+30d+ 公开致谢
```

### 状态更新

我们会在以下时间点主动联系你：

- 收到报告后 24 小时内
- 确认漏洞后 72 小时内
- 修复发布后 24 小时内
- 公开披露前 24 小时

如超过 SLA 未收到回复，请发邮件催促（见文末联系方式）。

---

## 📊 严重性评级（CVSS）

我们使用 [CVSS 3.1](https://www.first.org/cvss/specification-document) 评估漏洞严重性：

| 级别 | CVSS 分数 | 响应时间 | 示例 |
|---|---|---|---|
| 🔴 **Critical** | 9.0 - 10.0 | 24h 修复 | 远程代码执行、权限提升到 root |
| 🟠 **High** | 7.0 - 8.9 | 7d 修复 | 本地权限提升、API Key 泄露 |
| 🟡 **Medium** | 4.0 - 6.9 | 30d 修复 | 拒绝服务、信息泄露（有限） |
| 🟢 **Low** | 0.1 - 3.9 | 下一版本 | 配置建议、最佳实践违反 |
| ⚪ **None** | 0.0 | 不修 | 仅理论风险 |

### 本项目特有风险评估

| 风险 | 严重性 | 缓解措施 |
|---|---|---|
| 脚本以 sudo 写入 systemd service | Medium | 用户需 sudo 权限，信任前提 |
| 脚本执行任意 bash 命令 | High（设计如此） | 需用户明确知情同意 |
| API Key 写入文件 | High | chmod 600 + 仅本机可读 |
| 监听 0.0.0.0:4096 | Medium | ufw 限制 LAN、密码保护可选 |
| systemd-env 含明文 Key | Medium | chmod 600，建议加 server 密码 |

---

## 🛠️ 安全更新政策

### 发布渠道

| 渠道 | 用途 | 推荐 |
|---|---|---|
| **GitHub Releases** | 正式发布（含 tarball + SHA256） | ⭐⭐⭐⭐⭐ |
| **GitHub Security Advisories** | 安全公告 + CVE | ⭐⭐⭐⭐⭐ |
| **CHANGELOG** | 所有变更记录 | ⭐⭐⭐⭐ |
| **GitHub Tags** | 永久归档 | ⭐⭐⭐ |
| **Discussions** | 讨论、公告 | ⭐⭐ |

### 更新类型

#### 🛡️ Security Release（安全发布）

- 修复严重或高危漏洞
- 标记为 PATCH 版本（如 `v1.0.1`）
- 立即在 [GitHub Security Advisories](https://github.com/wanglongde/opencode-wsl-deploy/security/advisories) 公告
- CHANGELOG 中标记 `🔒 Security`

#### 🐛 Regular Release（常规发布）

- 包含安全修复 + 其他改进
- MINOR 或 PATCH 版本
- CHANGELOG 正常记录

#### 🚑 Hotfix（紧急修复）

- 极端严重漏洞的快速修复
- 跳过常规发版流程，立即发 PATCH
- 同时发布 Security Advisory

### 自动更新建议

- **关闭 `autoupdate: notify`**：默认就是 notify，需要用户主动升级
- **定期跑** `git pull` + 重跑脚本（脚本本身幂等）
- **CI/CD**：监控 GitHub Releases 的 `v*` tag

---

## 🔐 用户安全最佳实践

### 1. API Key 管理

```bash
# ✅ 好的做法
echo "export DEEPSEEK_API_KEY=sk-..." >> ~/.env.secrets
chmod 600 ~/.env.secrets
source ~/.env.secrets

# ❌ 坏的做法
echo "DEEPSEEK_API_KEY=sk-..." >> ~/.bashrc  # 泄露风险
export DEEPSEEK_API_KEY=sk-...               # 临时设置，容易忘记
```

详细规范见 [README §13 安全考虑](README.md#13-安全考虑)。

### 2. systemd Server 安全

```bash
# 1) 加 server 密码（防 LAN 未授权访问）
echo "OPENCODE_SERVER_PASSWORD=$(openssl rand -hex 16)" \
  >> ~/.config/opencode/systemd-env
chmod 600 ~/.config/opencode/systemd-env
sudo systemctl restart opencode.service

# 2) 限制 LAN 放行（仅放行你自己的 IP）
sudo ufw delete allow from 192.168.1.0/24 to any port 4096 proto tcp
sudo ufw allow from 192.168.1.100 to any port 4096 proto tcp comment "opencode-my-laptop"

# 3) 定期轮换 API Key（在 Provider 控制台）
```

### 3. WSL 环境加固

```bash
# 启用自动安全更新
sudo apt install -y unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades

# 定期更新 WSL 本身
# 在 PowerShell 跑: wsl --update

# 限制 WSL 资源（防 DoS）
# .wslconfig:
#   memory=8GB
#   processors=4
```

### 4. 不可信代码沙箱

OpenCode 的 build 模式会执行任意 bash。跑陌生代码前：

```bash
# 方案 A: 用 Docker 隔离
docker run -it --rm -v "$PWD":/workspace -w /workspace \
  -e ANTHROPIC_API_KEY node:22-bookworm-slim \
  bash -c "npm i -g opencode-ai && opencode run '...'"

# 方案 B: 限制 OpenCode 权限（opencode.json）
{
  "permission": {
    "bash": "deny",      # 禁止 bash
    "edit": "ask",        # 编辑前询问
    "webfetch": "deny"    # 禁止联网
  }
}

# 方案 C: 用 --no-systemd 模式跑临时任务
./setup-opencode-wsl.sh --no-systemd --no-firewall
```

### 5. SSH 与远程访问

```bash
# 如通过 Tailscale 远程访问，启用：
sudo tailscale up --ssh    # Tailscale SSH

# 不要直接暴露 4096 到公网
# 避免: ssh -R 0.0.0.0:4096:localhost:4096
```

### 6. 监控与审计

```bash
# 定期检查 systemd 日志
sudo journalctl -u opencode.service --since "1 day ago"

# 监控异常 API 调用
opencode stats --since "7 days ago"

# 检查配置文件变更
ls -la ~/.config/opencode/

# 检查未知进程
ps aux | grep opencode
```

---

## ⚠️ 已知安全问题

我们透明地记录已知的安全考虑（不一定是漏洞）：

### v1.0.0 已知项

| 编号 | 描述 | 严重性 | 缓解 |
|---|---|---|---|
| OC-WSL-001 | 默认 server 监听 0.0.0.0 | Medium | ufw 默认 deny，仅放行 LAN |
| OC-WSL-002 | OPENCODE_SERVER_PASSWORD 未设 | Low | 警告提示，用户主动设置 |
| OC-WSL-003 | API Key 写入文件 | High（设计如此）| chmod 600 + 仅本机 |
| OC-WSL-004 | 脚本任意 bash 执行权限 | High（设计如此）| 用户主动选择 build 模式 |
| OC-WSL-005 | edit 权限默认 ask | None | 默认安全设置 |
| OC-WSL-006 | bash 权限默认 ask | None | 默认安全设置 |

**这些不是漏洞**——是 OpenCode/脚本的设计权衡。详见 [README §13 安全考虑](README.md#13-安全考虑)。

### 上游已知问题

OpenCode 本身的安全问题应报告给上游：
- https://github.com/anomalyco/opencode/security/advisories

我们会在 [CHANGELOG](CHANGELOG.md) 中跟踪上游安全更新对本项目的影响。

---

## 🧩 第三方组件安全

本项目不直接分发第三方软件，但调用了以下组件：

| 组件 | 用途 | 风险 | 缓解 |
|---|---|---|---|
| **OpenCode** | 核心 LLM 客户端 | 自身安全由上游负责 | 跟踪 upstream security advisories |
| **npm** | 安装 opencode-ai | 供应链风险 | 用官方源（registry.npmjs.org） |
| **curl** | 下载安装脚本 | MITM 风险 | 验证 GPG 签名（如有） |
| **systemd** | 服务管理 | 已有大量安全审计 | 跟随发行版更新 |
| **ufw** | 防火墙 | 简单可靠 | 跟随发行版更新 |
| **GitHub Actions** | CI/CD | 第三方 CI 平台 | 锁定 action SHA 而非 tag |
| **ShellCheck** | 静态分析（仅开发时） | 无运行时风险 | 仅本地/CI 使用，不分发 |

### GitHub Actions 固定

我们建议其他 fork 也用 SHA 锁定：

```yaml
# ✅ 锁定到具体 SHA
- uses: actions/checkout@b4ffde65f46336ab88eb53be808477a3936bae11 # v4.1.1
- uses: actions/setup-python@0a5c61591373683505ea898e09a3ea4f39ef2b9c # v5.0.0

# ⚠️ 不推荐: 用浮动 tag
- uses: actions/checkout@v4  # 可能被恶意更新
```

---

## 🙏 安全致谢

感谢以下安全研究者和用户的负责任披露：

<!-- 修复后会追加 -->

| 报告者 | 漏洞 | 报告日期 | 修复版本 |
|---|---|---|---|
| _暂无_ | — | — | — |

如果你报告了有效漏洞并同意公开致谢，你的名字会出现在此。

### 致谢标准

- 🏆 **Hall of Fame**：报告过 1 个以上有效漏洞的研究者
- 💎 **Critical Finder**：报告过 Critical 级别漏洞
- 🎖️ **Pioneer**：第一个报告某类漏洞的人

---

## 📜 许可证与免责

### 安全研究授权

我们授权对**最新版本**进行善意安全研究，前提是：

- ✅ 仅测试你拥有或有权测试的系统
- ✅ 不进行 DoS / 暴力破解 / 社会工程
- ✅ 不访问、修改、保留其他用户数据
- ✅ 发现漏洞后立即私密报告，不公开
- ✅ 给合理修复时间（≥ 90 天）后再公开

### 免责声明

- 本项目按"现状"提供，[MIT License](LICENSE)
- 作者不对因使用本项目造成的任何损失负责
- 用户应自行评估风险并采取适当安全措施
- 部署到生产环境前，建议先在测试环境验证

---

## 📞 联系方式

### 安全相关

| 类型 | 联系方式 |
|---|---|
| 🔒 **漏洞报告（首选）** | wanglongde@hotmail.com |
| 🔒 **GitHub Security Advisories** | https://github.com/wanglongde/opencode-wsl-deploy/security/advisories/new |
| 🆘 **紧急情况** | wanglongde@hotmail.com （邮件标题加 `[URGENT]`） |
| 💬 **一般安全问题（非漏洞）** | GitHub Discussions |

### 其他渠道

| 类型 | 联系方式 |
|---|---|
| 🐛 **一般 Bug** | GitHub Issues |
| 💡 **Feature Request** | GitHub Issues |
| 💬 **一般讨论** | GitHub Discussions |
| 📖 **文档问题** | GitHub Issues |
| 🤝 **合作** | wanglongde@hotmail.com |

### 维护者

- **王龙德** (wanglongde@hotmail.com)
- 时区：Asia/Shanghai (UTC+8)
- 响应时间：工作日 24h 内

---

## 📎 附录

### 附录 A：完整报告示例

```markdown
## 漏洞类型
本地权限提升（symlink race in step_install）

## 影响范围
- 受影响版本: v1.0.0
- 受影响组件: setup-opencode-wsl.sh step_install (npm i -g 部分)
- 受影响环境: Ubuntu 24.04 + 多用户共享 WSL
- 影响: 低（需要本地用户权限）

## 漏洞描述
step_install 用 `npm i -g opencode-ai@latest` 时未做 TOCTOU 防护。
攻击者可在 /home/user/.npm-global/bin/ 创建符号链接指向敏感位置，
npm 安装时跟随符号链接，可能覆盖任意文件。

## 复现步骤
1. 普通用户 A 跑 setup-opencode-wsl.sh（输入 sudo 密码）
2. 用户 B 在 A 跑脚本同时: `ln -s /etc/cron.d/attacker ~/.npm-global/bin/opencode`
3. npm 把 opencode 写到 /etc/cron.d/attacker
4. cron 执行 attacker 内容

## 概念验证（PoC）
```bash
# 需 root 权限的 cron job
echo "* * * * * root chmod 777 /etc/shadow" > /tmp/payload
# 等受害者跑 setup-opencode-wsl.sh
ln -sf /tmp/payload ~/.npm-global/bin/opencode
```

## 影响评估
- 需要本地用户权限 + 时机窗口
- 实际利用难度中
- 影响用户：使用多用户 WSL 的开发者

## 建议修复方案
安装前检查:
```bash
for f in ~/.npm-global/bin/*; do
  [[ -L "$f" ]] && die "发现符号链接, 拒绝安装"
done
```

## 你的信息
- 报告者: anonymous
- 联系方式: anon@example.com
- 是否已公开: 否
```

### 附录 B：CVE 申请流程

如漏洞被确认且达到 CVE 申请标准：

1. 维护者会通过 [GitHub Security Advisories](https://github.com/wanglongde/opencode-wsl-deploy/security/advisories) 创建公告
2. GitHub 自动向 MITRE 申请 CVE 编号
3. 在 CHANGELOG 标记 `🔒 Security: CVE-2026-XXXXX`

### 附录 C：相关资源

- 📖 [README - 安全考虑](README.md#13-安全考虑)
- 📖 [OpenCode 官方安全政策](https://github.com/anomalyco/opencode/security/policy)
- 📖 [GitHub Security Lab](https://securitylab.github.com/)
- 📖 [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- 📖 [CVSS 3.1 规范](https://www.first.org/cvss/specification-document)

---

<p align="center">
  <sub>🔒 Last updated: 2026-06-17</sub>
  <br>
  <sub>Made with ❤️ for the open source community</sub>
  <br><br>
  <sub>
    <a href="README.md">README</a> ·
    <a href="CHANGELOG.md">CHANGELOG</a> ·
    <a href="CONTRIBUTING.md">CONTRIBUTING</a> ·
    <a href="LICENSE">LICENSE</a> ·
    <a href="SECURITY.md">SECURITY</a>
  </sub>
</p>
