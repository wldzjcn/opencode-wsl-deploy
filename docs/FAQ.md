# ❓ 常见问题 (FAQ)

> 本文档汇总使用 `setup-opencode-wsl.sh` 部署 OpenCode 时的**高频问题**。
> 分为 8 大类共 24 个 Q&A，每个回答包含**问题 / 原因 / 解决方案 / 相关链接**四要素。
>
> 找不到答案？欢迎在 [GitHub Issues](https://github.com/yourname/opencode-wsl-deploy/issues) 提问。

## 快速跳转

| 类别 | 问题数 | 跳转 |
|------|------|------|
| [Q1 部署类](#q1-部署类) | 5 | [→](#q1-部署类) |
| [Q2 OpenCode 类](#q2-opencode-类) | 7 | [→](#q2-opencode-类) |
| [Q3 systemd 类](#q3-systemd-类) | 4 | [→](#q3-systemd-类) |
| [Q4 防火墙 / 网络类](#q4-防火墙--网络类) | 4 | [→](#q4-防火墙--网络类) |
| [Q5 卸载 / 清理类](#q5-卸载--清理类) | 2 | [→](#q5-卸载--清理类) |
| [Q6 性能 / 资源类](#q6-性能--资源类) | 3 | [→](#q6-性能--资源类) |
| [Q7 安全类](#q7-安全类) | 4 | [→](#q7-安全类) |
| [Q8 进阶类](#q8-进阶类) | 4 | [→](#q8-进阶类) |

---

## Q1 部署类

### Q1.1 脚本跑了一半失败怎么办？

**症状**：执行 `./setup-opencode-wsl.sh` 中途报错退出，部分步骤已完成。

**原因**：网络中断、权限不足、依赖缺失等。

**解决方案**：

```bash
# 1) 查看错误信息定位失败步骤
bash -x ./setup-opencode-wsl.sh 2>&1 | tee /tmp/setup.log

# 2) 修复环境后直接重跑（脚本设计为幂等）
./setup-opencode-wsl.sh

# 3) 跳过冒烟测试快速重试
./setup-opencode-wsl.sh --no-smoke
```

**相关**：[README §10 故障排查](../README.md#10-故障排查-faq) · [PR_EXAMPLE.md D.6](PR_EXAMPLE.md#d6-ci-失败--修复--重推)

---

### Q1.2 是否支持 WSL 1？

**答**：❌ **不支持**。本方案依赖 systemd，WSL 1 无 systemd。

**迁移方案**：

```powershell
# Windows 管理员 PowerShell
wsl --set-version Ubuntu-24.04 2
```

**相关**：[README §3 前置要求](../README.md#3-前置要求)

---

### Q1.3 能否在原生 Linux（无 WSL）上跑？

**答**：⚠️ **理论可以**，但本脚本针对 WSL 优化（自动检测 Windows 路径、互操作等）。

**建议**：

- Ubuntu 22.04+ / Debian 12+ 可直接用
- 其他发行版需手动改 `setup-opencode-wsl.sh` 中的 `apt` 命令
- 跳过 WSL 特定步骤（`wslpath` 转换、Windows 盘挂载等）

**相关**：[CONTRIBUTING §5 代码规范](../CONTRIBUTING.md#5-代码规范)

---

### Q1.4 能否在 macOS 上跑？

**答**：❌ **不直接支持**。本脚本使用 `apt`、`ufw` 等 Linux 专属工具。

**替代方案**：

- macOS 自带 `pf` 防火墙，需手动改脚本
- OpenCode 二进制本身跨平台，可手动部署（参考 [OpenCode 官方文档](https://opencode.ai/docs)）

---

### Q1.5 部署后能否迁移到另一台机器？

**答**：✅ **可以**。备份关键文件即可。

```bash
# 1) 备份配置
tar czf opencode-backup-$(date +%Y%m%d).tar.gz \
  ~/.config/opencode/ \
  ~/.env.secrets \
  ~/bin/setup-opencode-wsl.sh

# 2) 在新机器恢复
tar xzf opencode-backup-*.tar.gz -C ~/
chmod 600 ~/.env.secrets

# 3) 重跑部署（自动检测已有配置）
./setup-opencode-wsl.sh
```

**相关**：[README §9 日常运维 - 备份](../README.md#9-日常运维)

---

## Q2 OpenCode 类

### Q2.1 OpenCode 启动后无法访问？

**症状**：浏览器访问 `http://localhost:4096` 报"无法连接"。

**排查步骤**：

```bash
# 1) 检查服务状态
sudo systemctl status opencode.service

# 2) 检查端口监听
sudo ss -tlnp | grep 4096

# 3) 查看最近 50 行日志
sudo journalctl -u opencode.service -n 50 --no-pager

# 4) 测试本地连通性
curl -v http://localhost:4096/health

# 5) 如 LAN 访问失败，检查防火墙
sudo ufw status | grep 4096
```

**相关**：[README §10 故障排查](../README.md#10-故障排查-faq)

---

### Q2.2 怎样切换 provider？

**方案 A：脚本参数（推荐）**

```bash
# 同时启用多个 provider
./setup-opencode-wsl.sh -p deepseek,anthropic,openai

# 重启服务
sudo systemctl restart opencode.service
```

**方案 B：TUI 切换（最灵活）**

```bash
opencode
# 在 TUI 中按 Ctrl+M 选择模型
```

**方案 C：修改 opencode.json**

```bash
vim ~/.config/opencode/opencode.json
# 改 "model": "anthropic/claude-sonnet-4-5"
sudo systemctl restart opencode.service
```

**相关**：[README §6 典型场景](../README.md#6-典型场景) · [README §5 详细用法](../README.md#5-详细用法)

---

### Q2.3 API Key 怎么管理才安全？

**最佳实践（按推荐度排序）**：

1. **环境变量文件**（`~/.env.secrets`，chmod 600）
2. **systemd EnvironmentFile**（`~/.config/opencode/systemd-env`，chmod 600）
3. **密码管理器**（1Password / Bitwarden，导出到 env 文件）
4. ❌ **不要**写在 `opencode.json` 里（明文，会被 git 提交）
5. ❌ **不要**用 `.bashrc` 永久 export（任何子进程都能读）

**审计清单**：

```bash
# 确认无明文 Key
grep -rE 'sk-[a-zA-Z0-9]{20,}' ~/.config/opencode/ 2>/dev/null
# 应该无输出（或只在 systemd-env 里，且权限 600）
```

**相关**：[SECURITY §环境变量](../SECURITY.md) · [README §13 安全考虑](../README.md#13-安全考虑)

---

### Q2.4 服务异常退出？

**排查**：

```bash
# 1) 查看退出原因
sudo journalctl -u opencode.service -n 100 --no-pager

# 2) 常见原因：
#    - 内存不足（OOM Killer）
#    - API Key 失效
#    - OpenCode 自身 bug
#    - 磁盘满

# 3) 限制内存防 OOM
sudo systemctl edit opencode.service
# 添加：
# [Service]
# MemoryMax=512M

# 4) 重启
sudo systemctl restart opencode.service
```

**相关**：[README §6 典型场景 - 资源限制](../README.md#6-典型场景)

---

### Q2.5 怎么升级 OpenCode 到最新版？

```bash
# 1) 查看当前版本
opencode --version

# 2) 升级
npm i -g opencode-ai@latest
# 或
curl -fsSL https://opencode.ai/install | bash

# 3) 重启服务
sudo systemctl restart opencode.service

# 4) 验证
opencode --version
systemctl status opencode.service
```

**注意**：升级前查 [CHANGELOG](../CHANGELOG.md) 和 OpenCode 官方 release notes。

---


### Q2.6 WSL2 中 localhost:4096 连不上（127.0.0.1 timeout）？

**症状**：`curl http://127.0.0.1:4096/` 超时，但 `http://192.168.1.7:4096/` 正常。
ufw 规则已添加 `allow in on lo`，`ss -tlnp` 确认 `0.0.0.0:4096` 在监听。

**根因**：WSL2 虚拟化层对 `127.0.0.0/8` loopback 路由存在已知异常。
`127.0.0.1` 和 `0.0.0.0` 的 TCP 连接均会卡死在路由层，
与 ufw / iptables / systemd 配置**无关**。

**WSL2 真实 loopback IP** 是 `10.255.255.254`（绑定在 `lo` 接口上）：

```bash
ip -br addr show lo
# lo               UNKNOWN        127.0.0.1/8 10.255.255.254/32 ::1/128
```

**解决方案**：

| 目标 | 结果 | 说明 |
|------|------|------|
| `127.0.0.1:4096` | ❌ TIMEOUT | WSL2 loopback 路由异常 |
| `0.0.0.0:4096` | ❌ TIMEOUT | 同上 |
| **`10.255.255.254:4096`** | ✅ **OK** | **WSL2 真实 loopback** |
| `192.168.1.7:4096` | ✅ OK | LAN（eth0） |

```bash
# 用真实 loopback 替代 localhost
curl -u "opencode:$PASSWORD" http://10.255.255.254:4096/
opencode attach http://10.255.255.254:4096
```

> **注意**：此问题仅在 WSL2 Mirrored 网络模式下出现。
> WSL1 / 原生 Linux 不存在此问题。

**相关**：[Q4.1 远程访问被拒](#q41-远程访问被拒) · [Q7.4 Basic Auth 认证失败](#q74-浏览器提示-401-unauthorized)
---

### Q2.7 TUI 报 "Authentication Fails, Your api key: ****xxxx is invalid"？

**症状**：OpenCode TUI 桌面版发送消息后返回红色错误：
`Authentication Fails, Your api key: ****xxxx is invalid`。
serve 后台服务运行正常，仅 TUI 报错。

**根因**：`~/.env.secrets` 中 `DEEPSEEK_API_KEY` 被定义了多次，
后定义的占位符 `sk-xxxxxxxxxxxx` 覆盖了前面的真实 key。
Shell 的 `source` 机制是后定义覆盖先定义，
TUI 进程启动时加载到的是占位符而非真实 key。

**诊断步骤**：

```bash
# 1) 检查是否有重复定义
grep -n 'DEEPSEEK_API_KEY' ~/.env.secrets
# 如果输出多行，说明存在重复定义

# 2) 识别哪行是占位符
# 占位符通常包含 "xxxx"，长度较短（约 15 字符）
# 真实 key 长度通常为 35+ 字符，如 sk-0b89...

# 3) 确认 TUI 进程加载的 key
# 找到 opencode TUI 的 PID
PID=$(pgrep -f "opencode$" | grep -v serve)
# 查看其环境变量
cat /proc/$PID/environ | tr '\0' '\n' | grep DEEPSEEK_API_KEY
# 如果输出 sk-xxxxxxxxxxxx，说明加载了占位符

# 4) 对比 serve 进程（应加载了正确的 key）
SERVE_PID=$(pgrep -f "opencode serve")
cat /proc/$SERVE_PID/environ | tr '\0' '\n' | grep DEEPSEEK_API_KEY
```

**修复步骤**：

```bash
# 方法 A：用 Python 脚本自动替换（推荐）
python3 << 'PYEOF'
import re

path = '$HOME/.env.secrets'
with open(path) as f:
    content = f.read()

# 提取第一个（真实）key
m = re.search(r'DEEPSEEK_API_KEY="(sk-[a-f0-9]+)"', content)
if not m:
    print('ERROR: No real key found'); exit(1)
real_key = m.group(1)
print(f'Real key: {real_key[:15]}..., length={len(real_key)}')

# 替换所有占位符（含 xxxx 的短 key）为真实 key
def replacer(match):
    val = match.group(1).strip('"')
    if 'xxxx' in val:
        return f'DEEPSEEK_API_KEY="{real_key}"'
    return match.group(0)

fixed = re.sub(r'DEEPSEEK_API_KEY=("[^"]+")', replacer, content)
with open(path, 'w') as f:
    f.write(fixed)

# 验证
with open(path) as f:
    remaining = re.findall(r'DEEPSEEK_API_KEY="([^"]+)"', f.read())
placeholders = [k for k in remaining if 'xxxx' in k]
print(f'Placeholders remaining: {len(placeholders)}')
PYEOF

# 方法 B：手动编辑
vim ~/.env.secrets
# 将所有 sk-xxxxxxxxxxxx 替换为真实 key

# 方法 C：删除重复行，只保留第一个定义
sed -i '0,/DEEPSEEK_API_KEY/! {/DEEPSEEK_API_KEY/d}' ~/.env.secrets
```

**验证修复**：

```bash
# 1) 确认无占位符残留
grep 'DEEPSEEK_API_KEY' ~/.env.secrets
# 所有行应输出相同的长 key

# 2) 验证 API 调用
source ~/.env.secrets
curl -s -o /dev/null -w "HTTP %{http_code}\n" \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  https://api.deepseek.com/v1/models
# 应输出 HTTP 200

# 3) 重启 TUI（桌面版需关闭后重新打开）
# 或命令行：
opencode
```

**预防措施**：

```bash
# 定期检查是否有重复/占位符残留
grep -c 'DEEPSEEK_API_KEY' ~/.env.secrets
# 应输出 1（只有一个定义）

# 如需多 provider 的 key 模板，使用注释而非占位符：
# export DEEPSEEK_API_KEY="sk-your-key-here"   # ← 注释掉，不会被 source
```

**进程级对比**（serve 正常但 TUI 报错的典型场景）：

| 进程 | 环境变量来源 | 加载的 key | API 结果 |
|------|------------|-----------|----------|
| `opencode serve` (systemd) | `systemd-env` (EnvironmentFile) | 真实 key (35 字符) | ✅ HTTP 200 |
| `opencode` TUI (桌面/终端) | `.env.secrets` (source) | 占位符 (15 字符) | ❌ HTTP 401 |

> **关键**：serve 进程通过 systemd `EnvironmentFile` 独立加载 `systemd-env`，
> 不受 `.env.secrets` 重复定义影响，因此 serve 可能正常但 TUI 报错。

**相关**：[Q2.3 API Key 怎么管理才安全](#q23-api-key-怎么管理才安全) · [Q7.1 API Key 泄漏了怎么办](#q71-api-key-泄漏了怎么办)

---

## Q3 systemd 类

### Q3.1 怎么查看 OpenCode 日志？

```bash
# 实时跟踪
sudo journalctl -u opencode.service -f

# 最近 100 行
sudo journalctl -u opencode.service -n 100 --no-pager

# 今天的所有日志
sudo journalctl -u opencode.service --since today

# 按时间范围
sudo journalctl -u opencode.service --since "2026-06-17 09:00" --until "2026-06-17 10:00"

# 按错误级别过滤
sudo journalctl -u opencode.service -p err

# 导出到文件
sudo journalctl -u opencode.service > opencode.log
```

**相关**：[README §9 日常运维 - 日志](../README.md#9-日常运维)

---

### Q3.2 怎么修改服务端口？

```bash
# 1) 编辑 service
sudo systemctl edit opencode.service
# 添加：
# [Service]
# ExecStart=
# ExecStart=/home/wanglongde/.npm-global/bin/opencode serve --hostname 0.0.0.0 --port 8080

# 2) 重载 + 重启
sudo systemctl daemon-reload
sudo systemctl restart opencode.service

# 3) 同步更新防火墙
sudo ufw allow from 192.168.1.0/24 to any port 8080
sudo ufw delete allow 4096
```

**相关**：[README §6 典型场景 - 端口冲突](../README.md#6-典型场景)

---

### Q3.3 怎么禁用 LAN 访问（只允许本地）？

```bash
# 1) 改 service 仅监听 localhost
sudo systemctl edit opencode.service
# ExecStart=
# ExecStart=/home/wanglongde/.npm-global/bin/opencode serve --hostname 127.0.0.1 --port 4096

# 2) 删防火墙规则
sudo ufw delete allow from 192.168.1.0/24 to any port 4096

# 3) 重启
sudo systemctl daemon-reload
sudo systemctl restart opencode.service
```

**相关**：[README §13 安全考虑](../README.md#13-安全考虑)

---

### Q3.4 服务开机不自动启动？

```bash
# 1) 启用服务
sudo systemctl enable opencode.service

# 2) 检查是否启用
sudo systemctl is-enabled opencode.service
# 应输出：enabled

# 3) 立即启动并测试
sudo systemctl start opencode.service
sudo systemctl status opencode.service
```

**注意**：WSL 关机后 systemd 服务会停止，"开机自启"是指 WSL **重启**时自动启动。

---

## Q4 防火墙 / 网络类

### Q4.1 远程访问被拒？

**症状**：从局域网其他设备访问 `http://<WSL-IP>:4096` 被拒。

**排查清单**：

```bash
# 1) 确认 OpenCode 在监听 0.0.0.0
sudo ss -tlnp | grep 4096
# 应看到 0.0.0.0:4096 而非 127.0.0.1:4096

# 2) 确认 WSL 防火墙允许（WSL 2 模式）
sudo ufw status
sudo ufw allow from 192.168.1.0/24 to any port 4096

# 3) 确认 Windows 防火墙允许（WSL 2 在 Hyper-V 虚拟机内）
# Windows 管理员 PowerShell：
New-NetFirewallRule -DisplayName "WSL OpenCode" -Direction Inbound -LocalPort 4096 -Protocol TCP -Action Allow

# 4) 确认 WSL IP
hostname -I
# 192.168.1.7  ← 用这个

# 5) 从其他设备测试
curl http://192.168.1.7:4096/health
```

**相关**：[README §6 典型场景 - LAN 访问](../README.md#6-典型场景) · [SECURITY §网络暴露](../SECURITY.md)

---

### Q4.2 ufw 和 iptables 冲突？

**症状**：`sudo ufw status` 报错 `iptables not found` 或规则不生效。

**原因**：WSL 2 默认无 iptables。

**修复**：

```bash
# 1) WSL 启用 iptables
sudo apt install -y iptables

# 2) 启用 ufw
sudo ufw enable

# 3) 重新应用规则
./setup-opencode-wsl.sh
```

**相关**：[README §3 前置要求](../README.md#3-前置要求)

---

### Q4.3 局域网 IP 变了（DHCP）怎么办？

**症状**：WSL IP 从 `192.168.1.7` 变成 `192.168.1.15`，防火墙规则失效。

**方案 A：固定 IP（路由器端）**

在路由器后台给 WSL 机器绑定 MAC-IP。

**方案 B：脚本自动检测（推荐）**

`setup-opencode-wsl.sh` 默认 `auto` 模式从 `hostname -I` 检测当前 IP，重跑即可：

```bash
./setup-opencode-wsl.sh
```

**方案 C：扩大网段**

```bash
# 允许整个 /16 网段（粗粒度）
sudo ufw allow from 192.168.0.0/16 to any port 4096
```

---

### Q4.4 能否通过 Tailscale / WireGuard 访问？

**答**：✅ **可以**，且更安全（端到端加密，不暴露 LAN）。

```bash
# 1) 安装 Tailscale
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up

# 2) 获取 Tailscale IP
tailscale ip -4
# 100.x.y.z

# 3) 添加防火墙规则（仅放行 Tailscale）
sudo ufw allow from 100.0.0.0/8 to any port 4096

# 4) 远程访问
# 手机装 Tailscale App，用 100.x.y.z 访问
```

**相关**：[README §6 典型场景 - Tailscale](../README.md#6-典型场景)

---

## Q5 卸载 / 清理类

### Q5.1 怎样彻底卸载？

```bash
# 1) 跑脚本的卸载命令
./setup-opencode-wsl.sh --uninstall

# 2) 手动删除残留（如有）
sudo rm -f /etc/systemd/system/opencode.service
sudo rm -rf ~/.config/opencode/
sudo rm -rf ~/.local/share/opencode/

# 3) 卸载 OpenCode 二进制
npm uninstall -g opencode-ai
# 或
rm -f ~/.npm-global/bin/opencode

# 4) 清 API Key（可选但推荐）
rm -f ~/.env.secrets
```

**相关**：[README §11 卸载与回滚](../README.md#11-卸载与回滚)

---

### Q5.2 卸载后 systemd service 残留？

**症状**：`systemctl status opencode.service` 报 `Unit not found` 或 `Failed`。

**修复**：

```bash
# 1) 重载 systemd
sudo systemctl daemon-reload
sudo systemctl reset-failed

# 2) 验证无残留
systemctl list-units --all | grep opencode
# 应无输出

# 3) 删除 unit 文件
sudo rm -f /etc/systemd/system/opencode.service
sudo systemctl daemon-reload
```

---

## Q6 性能 / 资源类

### Q6.1 OpenCode 占内存太多？

**症状**：`free -h` 显示可用内存 < 100M，OpenCode 被 OOM 杀掉。

**修复**：

```bash
# 1) 限制 systemd 内存
sudo systemctl edit opencode.service
# [Service]
# MemoryMax=512M
# MemoryHigh=400M

# 2) 减少并发
# 编辑 opencode.json 限制 max-concurrent
```

**相关**：[README §6 典型场景 - 资源限制](../README.md#6-典型场景)

---

### Q6.2 CPU 占用高？

**排查**：

```bash
# 1) 看进程 CPU
top -p $(pgrep -f opencode)

# 2) 常见原因：
#    - 同时跑多个 session
#    - 大上下文对话
#    - 长输出生成

# 3) 限制 CPU（50% 单核）
sudo systemctl edit opencode.service
# CPUQuota=50%
```

---

### Q6.3 启动慢？

**症状**：`systemctl start opencode.service` 到 `active (running)` > 10 秒。

**原因**：OpenCode 启动时加载 provider 配置、初始化 session 存储。

**优化**：

```bash
# 1) 检查是否首次启动（首次较慢）
time sudo systemctl start opencode.service

# 2) 检查 .npm-global 路径在 systemd PATH 中
sudo systemctl show opencode.service | grep -i path

# 3) 减少启动 provider 数量
./setup-opencode-wsl.sh -p deepseek  # 只启用必要的
```

---

## Q7 安全类

### Q7.1 API Key 泄漏了怎么办？

**立即行动**（4 步，按顺序）：

1. **撤销 Key**：去 Provider 控制台（DeepSeek/Anthropic/OpenAI）立即 revoke
2. **生成新 Key**：重新创建
3. **替换并重启**：
   ```bash
   vim ~/.env.secrets        # 替换新 Key
   ./setup-opencode-wsl.sh  # 同步到 systemd-env
   sudo systemctl restart opencode.service
   ```
4. **审计日志**：检查 Provider 控制台是否有未授权调用

**预防**：

- 定期轮换 Key（建议 90 天）
- 设置 Provider 侧的 IP 白名单
- 监控异常调用量

**相关**：[SECURITY §API Key 管理](../SECURITY.md) · [README §13 安全考虑](../README.md#13-安全考虑)

---

### Q7.2 暴露在公网安全吗？

**答**：⚠️ **极不安全**，强烈不建议。

**风险**：

- OpenCode 服务端无认证
- API Key 可能被滥用（产生高额费用）
- 历史对话可能被窃取

**如必须公网访问**：

```bash
# 1) 加 nginx + Basic Auth 反向代理
# 2) 或加 Cloudflare Tunnel + Access
# 3) 限制源 IP（仅白名单 IP）
sudo ufw allow from <your-fixed-ip> to any port 4096
```

**相关**：[README §13 安全考虑 - 公网暴露](../README.md#13-安全考虑) · [SECURITY §网络暴露](../SECURITY.md)

---

### Q7.3 怎样限制访问 IP？

**方案 A：ufw 网段限制**

```bash
# 仅允许 192.168.1.0/24 网段
sudo ufw allow from 192.168.1.0/24 to any port 4096
```

**方案 B：systemd 绑定特定 IP**

```bash
sudo systemctl edit opencode.service
# ExecStart=
# ExecStart=/home/wanglongde/.npm-global/bin/opencode serve --hostname 192.168.1.7 --port 4096
```

**方案 C：仅本机访问**

```bash
sudo systemctl edit opencode.service
# ExecStart=
# ExecStart=/home/wanglongde/.npm-global/bin/opencode serve --hostname 127.0.0.1 --port 4096
sudo ufw delete allow from 192.168.1.0/24 to any port 4096
```

---


### Q7.4 浏览器提示 401 Unauthorized？

**症状**：浏览器访问 `http://<IP>:4096/` 弹出认证框，输入密码后仍报 401。
`curl` 返回 `HTTP 401 WWW-Authenticate: Basic realm="Secure Area"`。

**根因**：OpenCode 的 HTTP Basic Auth 使用**固定用户名 `opencode`**，
密码取自 `systemd-env` 中 `OPENCODE_SERVER_PASSWORD` 的值。

**常见错误**：

| 用户名 | 密码 | 结果 |
|--------|------|------|
| （空） | OPENCODE_SERVER_PASSWORD | ❌ 401 |
| OPENCODE_SERVER_PASSWORD | OPENCODE_SERVER_PASSWORD | ❌ 401 |
| admin | OPENCODE_SERVER_PASSWORD | ❌ 401 |
| **opencode** | **OPENCODE_SERVER_PASSWORD** | ✅ **200** |

**解决方案**：

```bash
# 方案 A：curl（推荐调试用）
curl -u "opencode:$OPENCODE_SERVER_PASSWORD" http://10.255.255.254:4096/

# 方案 B：浏览器
# 用户名填 opencode，密码填 OPENCODE_SERVER_PASSWORD 的值

# 方案 C：opencode TUI attach
opencode attach http://10.255.255.254:4096
# TUI 会自动使用配置中的密码

# 如密码未设置（日志有 "server is unsecured" 警告）：
python3 -c 'import secrets; print(secrets.token_urlsafe(24))'
# 把输出生成的随机字符串写入 systemd-env：
echo "OPENCODE_SERVER_PASSWORD=<上面生成的密码>" >> ~/.config/opencode/systemd-env
sudo systemctl restart opencode.service
```

**验证密码已生效**：

```bash
# 1) 无密码访问应返回 401
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://10.255.255.254:4096/
# HTTP 401

# 2) 正确认证应返回 200
curl -s -o /dev/null -w "HTTP %{http_code}\n" -u "opencode:$PASSWORD" http://10.255.255.254:4096/
# HTTP 200
```

**相关**：[Q2.6 WSL2 localhost 问题](#q26-wsl2-中-localhost4096-连不上127001-timeout) · [Q7.2 暴露在公网安全吗](#q72-暴露在公网安全吗)
---

## Q8 进阶类

### Q8.1 能否在多台 WSL 实例上部署？

**答**：✅ **可以**，每台独立配置即可。

**批量管理建议**：

- 用 Ansible / shell 脚本批量推送配置
- 用 git 仓库管理 `opencode.json` 模板
- API Key 单独管理（不进 git）

---

### Q8.2 能否跟其他 systemd 服务共存？

**答**：✅ **完全可以**。

**注意**：

- 端口不要冲突
- 资源限制（MemoryMax / CPUQuota）要合理分配
- 启动顺序如需依赖，用 `After=` / `Requires=`

---

### Q8.3 怎样备份 / 恢复配置？

```bash
# 备份
tar czf opencode-$(date +%Y%m%d).tar.gz \
  ~/.config/opencode/ \
  ~/.env.secrets \
  /etc/systemd/system/opencode.service

# 上传到云端（可选）
rclone copy opencode-*.tar.gz remote:backup/

# 恢复
tar xzf opencode-*.tar.gz -C ~/
chmod 600 ~/.env.secrets
sudo cp etc/systemd/system/opencode.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl restart opencode.service
```

**自动化**：见 [README §9 日常运维 - crontab 备份](../README.md#9-日常运维)

---
### Q8.4 怎样推送到 GitHub？

**前置条件**：

1. GitHub 上已创建仓库（如 `opencode-wsl-deploy`）
2. WSL 内已配置 SSH Key 或 Personal Access Token (PAT)
3. 本地仓库已有 commit 和 tag

**方案 A：SSH 推送（推荐）**

```bash
# 1) 添加 SSH remote
cd ~/bin/opencode-wsl-deploy
git remote add origin git@github.com:<yourname>/opencode-wsl-deploy.git

# 2) 推送 main 分支 + 所有 tag
git push -u origin main --follow-tags
```

**方案 B：HTTPS + PAT 推送**

```bash
# 1) 添加 HTTPS remote
git remote add origin https://github.com/<yourname>/opencode-wsl-deploy.git

# 2) 推送（PAT 通过 URL 嵌入或 credential helper 提供）
git push -u origin main --follow-tags
# 如需在 URL 中嵌入 PAT（不推荐长期使用）：
# git remote set-url origin https://<PAT>@github.com/<yourname>/opencode-wsl-deploy.git
```

**方案 C：使用 GitHub CLI**

```bash
# 1) 安装 gh CLI（如未安装）
# sudo apt install gh || brew install gh

# 2) 登录
gh auth login

# 3) 一键创建远程仓库并推送
cd ~/bin/opencode-wsl-deploy
gh repo create opencode-wsl-deploy --public --source=. --remote=origin --push
```

**验证推送结果**：

```bash
# 确认远程 tag
git ls-remote --tags origin
# 应包含 v1.0.0 和 v1.0.1

# 确认分支跟踪
git branch -vv
# 应显示 main -> origin/main

# 确认远程 commit 数一致
git rev-list --count origin/main
git rev-list --count HEAD
# 两个数字应相同
```

**常见问题**：

| 症状 | 原因 | 解决 |
|------|------|------|
| `Permission denied (publickey)` | SSH Key 未添加到 GitHub | `gh auth login` 或上传 `~/.ssh/id_ed25519.pub` |
| `fatal: remote origin already exists` | remote 已存在 | `git remote set-url origin <新URL>` |
| tag 推送被跳过 | 首次 push 未加 `--follow-tags` | `git push origin --tags` 补推 |
| 推送后 GitHub Actions 未触发 | `.github/workflows/` 未推上去 | 确认 `git ls-files \| grep workflows` 有输出 |

**相关**：[CONTRIBUTING.md §10 PR 提交规范](../CONTRIBUTING.md#-pr-提交规范) · [README §9 日常运维](../README.md#9-日常运维)

---

---

## 找不到答案？

| 渠道 | 链接 |
|------|------|
| 🐛 Bug 报告 | [GitHub Issues](https://github.com/yourname/opencode-wsl-deploy/issues/new?template=01-bug-report.yml) |
| 💡 功能请求 | [GitHub Issues](https://github.com/yourname/opencode-wsl-deploy/issues/new?template=02-feature-request.yml) |
| ❓ 提问 | [GitHub Discussions](https://github.com/yourname/opencode-wsl-deploy/discussions) |
| 🔒 安全问题 | 私下联系：[SECURITY.md §安全问题](../SECURITY.md) |

---

**贡献 FAQ**：发现高频问题但本文档未覆盖？欢迎提 PR（参考 [CONTRIBUTING.md §10 PR 提交规范](../CONTRIBUTING.md#-pr-提交规范)）。
