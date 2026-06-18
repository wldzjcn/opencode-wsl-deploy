#!/usr/bin/env bash
# =============================================================================
# setup-opencode-wsl.sh
# -----------------------------------------------------------------------------
# 一键部署 OpenCode 到 WSL (Ubuntu 24.04 LTS) 环境
#
# 特性:
#   - 完全幂等: 重复运行不会破坏现有配置
#   - 可选 Provider: deepseek / anthropic / openai / google
#   - 自动检测 LAN 网段 (从 hostname -I 推断)
#   - 自动写入 systemd service + 启用
#   - 自动配置 ufw 防火墙
#   - 支持 uninstall 完全回滚
#   - 冒烟测试 + 健康检查
#
# 用法:
#   ./setup-opencode-wsl.sh                          # 默认部署 (deepseek)
#   ./setup-opencode-wsl.sh -p deepseek,anthropic   # 多 provider
#   ./setup-opencode-wsl.sh --port 8080             # 自定义端口
#   ./setup-opencode-wsl.sh --no-systemd            # 跳过 systemd
#   ./setup-opencode-wsl.sh --no-firewall           # 跳过 ufw
#   ./setup-opencode-wsl.sh --uninstall             # 完全卸载
#   ./setup-opencode-wsl.sh -h                      # 帮助
#
# Author: WPS 灵犀 (OpenCode 部署助手)
# Version: 1.0.0
# Date: 2026-06-17
# Tested on: Ubuntu 24.04 LTS, WSL 2, WSLg, systemd enabled
# =============================================================================

set -euo pipefail

# -----------------------------------------------------------------------------
# PATH 修正: bash -c 模式不加载 .zshrc/.bashrc, 手动补齐常用 bin
# -----------------------------------------------------------------------------
# 把这些 bin 目录放最前, 避免 npm-global/local 安装的工具找不到
for _bin_dir in \
    "$HOME/.local/bin" \
    "$HOME/.npm-global/bin" \
    "$HOME/bin" \
    "$HOME/.local/share/fnm"; do
    [[ -d "$_bin_dir" ]] && PATH="$_bin_dir:$PATH"
done
unset _bin_dir
export PATH

# 如果有 .zshrc/.bashrc 且包含 PATH 设置, 也 source 一下 (取 PATH 之外的 env)
for _rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.env.secrets"; do
    if [[ -f "$_rc" ]]; then
        # 只取非 PATH 的环境变量, 避免覆盖上面 prepend 的优先级
        _envs=$(grep -E '^[[:space:]]*(export[[:space:]]+)?[A-Z_][A-Z0-9_]*=' "$_rc" 2>/dev/null \
            | grep -v -E '(PATH|EDITOR|TERM|HOSTTYPE|OSTYPE|MACHTYPE|UID|GID|PWD|SHLVL|_=|LANG|LC_)=' \
            | sed 's/^[[:space:]]*export[[:space:]]*//' || true)
        if [[ -n "$_envs" ]]; then
            eval "$_envs" 2>/dev/null || true
        fi
    fi
done
unset _rc _envs

# -----------------------------------------------------------------------------
# 常量 & 默认值
# -----------------------------------------------------------------------------
# SC2155 修复: 拆开 readonly 声明和命令替换赋值, 避免掩盖 $(basename "$0") 的退出码
SCRIPT_NAME="$(basename "$0")"
readonly SCRIPT_NAME
readonly SCRIPT_VERSION="1.0.0"
readonly OC_CONFIG_DIR="$HOME/.config/opencode"
readonly OC_DATA_DIR="$HOME/.local/share/opencode"
readonly OC_BIN_PATH="$HOME/.npm-global/bin/opencode"
readonly SERVICE_NAME="opencode.service"
readonly SERVICE_FILE="/etc/systemd/system/${SERVICE_NAME}"
readonly SYSTEMD_ENV_FILE="${OC_CONFIG_DIR}/systemd-env"
readonly USER_OPENCODE_JSON="${OC_CONFIG_DIR}/opencode.json"
# SC2155 修复: 拆开 readonly 声明和命令替换赋值
BACKUP_TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
readonly BACKUP_TIMESTAMP

# 默认参数
PROVIDERS="deepseek"
PORT=4096
LAN_CIDR="auto"
ENABLE_SYSTEMD=1
ENABLE_FIREWALL=1
RUN_SMOKE_TEST=1
UNINSTALL=0
VERBOSE=0
ASSUME_YES=0

# -----------------------------------------------------------------------------
# 颜色
# -----------------------------------------------------------------------------
if [[ -t 1 ]]; then
    C_RED=$'\033[0;31m'
    C_GRN=$'\033[0;32m'
    C_YEL=$'\033[0;33m'
    C_BLU=$'\033[0;34m'
    C_DIM=$'\033[2m'
    C_RST=$'\033[0m'
else
    C_RED=""; C_GRN=""; C_YEL=""; C_BLU=""; C_DIM=""; C_RST=""
fi

log()  { echo "${C_BLU}[*]${C_RST} $*"; }
ok()   { echo "${C_GRN}[✓]${C_RST} $*"; }
warn() { echo "${C_YEL}[!]${C_RST} $*" >&2; }
err()  { echo "${C_RED}[✗]${C_RST} $*" >&2; }
die()  { err "$*"; exit 1; }

# -----------------------------------------------------------------------------
# 帮助
# -----------------------------------------------------------------------------
usage() {
    cat <<EOF
${SCRIPT_NAME} v${SCRIPT_VERSION} - WSL 一键部署 OpenCode

${C_DIM}用法:${C_RST}
  ${SCRIPT_NAME} [选项]

${C_DIM}选项:${C_RST}
  -p, --providers LIST      启用的 provider, 逗号分隔
                              支持: deepseek, anthropic, openai, google
                              默认: deepseek
  -P, --port PORT           监听端口 (默认: 4096)
  -l, --lan CIDR            放行的 LAN 网段 (默认: auto, 从 hostname -I 推断)
      --no-systemd          跳过 systemd 服务安装
      --no-firewall         跳过 ufw 防火墙配置
      --no-smoke            跳过冒烟测试
      --uninstall           完全卸载 (含配置 + systemd + ufw)
  -y, --yes                 非交互模式 (默认 yes, 保留以兼容)
  -v, --verbose             详细输出
  -h, --help                显示此帮助

${C_DIM}环境变量 (按需设置):${C_RST}
  DEEPSEEK_API_KEY, ANTHROPIC_API_KEY, OPENAI_API_KEY, GOOGLE_API_KEY

${C_DIM}示例:${C_RST}
  ${SCRIPT_NAME}                                          # 默认: deepseek, 4096 端口, systemd+ufw
  ${SCRIPT_NAME} -p deepseek,anthropic,openai             # 三个 provider
  ${SCRIPT_NAME} -P 8080 -l 10.0.0.0/8                    # 自定义端口和 LAN
  ${SCRIPT_NAME} --no-systemd --no-firewall               # 纯本地, 不开服务
  ${SCRIPT_NAME} --uninstall                              # 完全卸载

EOF
}

# -----------------------------------------------------------------------------
# 参数解析
# -----------------------------------------------------------------------------
parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -p|--providers)   PROVIDERS="$2"; shift 2 ;;
            -P|--port)        PORT="$2"; shift 2 ;;
            -l|--lan)         LAN_CIDR="$2"; shift 2 ;;
            --no-systemd)     ENABLE_SYSTEMD=0; shift ;;
            --no-firewall)    ENABLE_FIREWALL=0; shift ;;
            --no-smoke)       RUN_SMOKE_TEST=0; shift ;;
            --uninstall)      UNINSTALL=1; shift ;;
            -y|--yes)         ASSUME_YES=1; shift ;;
            -v|--verbose)     VERBOSE=1; shift ;;
            -h|--help)        usage; exit 0 ;;
            *) die "未知参数: $1 (用 -h 查看帮助)" ;;
        esac
    done
}

# -----------------------------------------------------------------------------
# 工具函数
# -----------------------------------------------------------------------------
command_exists() { command -v "$1" >/dev/null 2>&1; }

detect_lan_cidr() {
    if [[ "$LAN_CIDR" == "auto" ]]; then
        local ip
        ip=$(hostname -I 2>/dev/null | awk '{print $1}')
        if [[ -z "$ip" ]]; then
            warn "无法自动检测 IP, 使用默认 192.168.1.0/24"
            LAN_CIDR="192.168.1.0/24"
        else
            # 从 IP 推断 /24 网段
            LAN_CIDR="$(echo "$ip" | cut -d. -f1-3).0/24"
        fi
    fi
    log "LAN 网段: ${C_DIM}${LAN_CIDR}${C_RST}"
}

# sudo 包裹
sudo_run() {
    if [[ $EUID -eq 0 ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

# 备份文件 (幂等: 多次调用只生成一次)
backup_file() {
    local f="$1"
    [[ -f "$f" ]] || return 0
    local backup="${f}.bak.${BACKUP_TIMESTAMP}"
    if ! ls "${f}".bak.* >/dev/null 2>&1; then
        cp "$f" "$backup"
        log "  备份: ${C_DIM}${backup}${C_RST}"
    fi
}

# 用 Python 安全合并 JSON (避免 jq 依赖)
merge_json() {
    local target="$1"
    shift
    python3 - "$target" <<'PYEOF'
import sys, json, pathlib
target = pathlib.Path(sys.argv[1])
target.parent.mkdir(parents=True, exist_ok=True)
cfg = {}
if target.exists():
    try:
        cfg = json.loads(target.read_text())
    except json.JSONDecodeError:
        cfg = {}
# 应用覆盖
for k, v in sys.argv[2:]:
    if "=" in k:
        key, val = k.split("=", 1)
        if val.startswith("json:"):
            val = json.loads(val[5:])
        cfg[key] = val
# 强制保留注释字段 (如果有 $schema)
cfg.setdefault("$schema", "https://opencode.ai/config.json")
target.write_text(json.dumps(cfg, indent=2, ensure_ascii=False) + "\n")
print(f"OK merged: {target}")
PYEOF
}

# -----------------------------------------------------------------------------
# 步骤 1: 前置检查
# -----------------------------------------------------------------------------
step_check() {
    log "步骤 1/${TOTAL_STEPS}: 环境前置检查"

    # 必须 bash + Ubuntu
    [[ -f /etc/os-release ]] || die "非 Linux 系统, 此脚本仅支持 Ubuntu/WSL"
    . /etc/os-release
    [[ "$ID" == "ubuntu" ]] || warn "非 Ubuntu, 已尽力兼容但可能有问题"

    # 必须工具
    local missing=()
    for c in curl git python3 sudo; do
        command_exists "$c" || missing+=("$c")
    done
    if [[ ${#missing[@]} -gt 0 ]]; then
        warn "缺失工具: ${missing[*]}"
        log "  尝试安装: sudo apt-get install -y ${missing[*]}"
        sudo_run apt-get update -y
        sudo_run apt-get install -y "${missing[@]}"
    fi
    ok "基础工具齐全"

    # systemd 检查
    if [[ $ENABLE_SYSTEMD -eq 1 ]]; then
        local sys_state
        sys_state=$(systemctl is-system-running 2>/dev/null || echo "offline")
        if [[ "$sys_state" == "offline" ]] || ! systemctl show-environment >/dev/null 2>&1; then
            warn "systemd 不可用, 将跳过 systemd 服务安装"
            ENABLE_SYSTEMD=0
        else
            ok "systemd 运行中: $sys_state"
        fi
    fi

    # ufw 检查
    if [[ $ENABLE_FIREWALL -eq 1 ]]; then
        if ! command_exists ufw; then
            warn "ufw 未安装, 尝试安装"
            sudo_run apt-get install -y ufw || { warn "ufw 装失败, 跳过防火墙"; ENABLE_FIREWALL=0; }
        fi
    fi

    # 网络连通性
    if curl -fsSL -o /dev/null -m 10 https://opencode.ai/install 2>/dev/null; then
        ok "opencode.ai 可达"
    else
        warn "opencode.ai 不可达, 稍后可能安装失败"
    fi
}

# -----------------------------------------------------------------------------
# 步骤 2: 安装 OpenCode
# -----------------------------------------------------------------------------
step_install() {
    log "步骤 2/${TOTAL_STEPS}: 安装 OpenCode"

    if command_exists opencode; then
        local v
        v=$(opencode --version 2>/dev/null | head -1)
        ok "已安装: opencode v$v"
        return 0
    fi

    # 优先: npm i -g
    if command_exists npm; then
        log "  通过 npm 安装..."
        mkdir -p "$HOME/.npm-global"
        npm config set prefix "$HOME/.npm-global" 2>/dev/null || true
        npm i -g opencode-ai@latest
    elif command_exists curl; then
        # 兜底: 官方脚本
        log "  通过官方脚本安装..."
        export OPENCODE_INSTALL_DIR="$HOME/.local/bin"
        mkdir -p "$OPENCODE_INSTALL_DIR"
        curl -fsSL https://opencode.ai/install | bash
    else
        die "既无 npm 也无 curl, 无法安装"
    fi

    # 验证
    command_exists opencode || die "opencode 安装失败, 请检查 PATH"
    ok "opencode v$(opencode --version | head -1) 安装成功"
}

# -----------------------------------------------------------------------------
# 步骤 3: 写入 opencode.json (幂等)
# -----------------------------------------------------------------------------
step_config() {
    log "步骤 3/${TOTAL_STEPS}: 写入 opencode.json"

    mkdir -p "$OC_CONFIG_DIR"

    # 备份
    backup_file "$USER_OPENCODE_JSON"

    # 构建 providers JSON 片段
    local provider_block="{}"
    case ",${PROVIDERS}," in
        *,deepseek,*)
            if [[ -n "${DEEPSEEK_API_KEY:-}" ]]; then
                provider_block=$(cat <<'JSON'
{"deepseek":{"npm":"@ai-sdk/openai-compatible","options":{"baseURL":"https://api.deepseek.com/v1","apiKey":"{env:DEEPSEEK_API_KEY}","setCacheKey":true}}}
JSON
)
            else
                warn "DEEPSEEK_API_KEY 未设置, deepseek provider 不写入配置"
            fi
            ;;
    esac

    # 用 Python 合并
    local model
    model=$(echo "$PROVIDERS" | cut -d, -f1)  # 第一个 provider 作为默认模型
    PROVIDER_PY=$(cat <<PYEOF
import json
prov = json.loads('''$provider_block''')
# 追加其他已配置且有 Key 的 provider
PYEOF
)

    # 简化: 直接用 python 一次性写入
    python3 - "$USER_OPENCODE_JSON" "$PROVIDERS" "${DEEPSEEK_API_KEY:-}" "${ANTHROPIC_API_KEY:-}" "${OPENAI_API_KEY:-}" "${GOOGLE_API_KEY:-}" <<'PYEOF'
import sys, json, pathlib
target = pathlib.Path(sys.argv[1])
providers_arg = sys.argv[2]
keys = {
    "deepseek": sys.argv[3],
    "anthropic": sys.argv[4],
    "openai": sys.argv[5],
    "google": sys.argv[6],
}
target.parent.mkdir(parents=True, exist_ok=True)
cfg = {}
if target.exists():
    try:
        cfg = json.loads(target.read_text())
    except json.JSONDecodeError:
        cfg = {}

# $schema
cfg["$schema"] = "https://opencode.ai/config.json"
cfg["autoupdate"] = "notify"

# 权限策略
cfg.setdefault("permission", {
    "read": "allow", "grep": "allow", "glob": "allow", "list": "allow",
    "edit": "ask", "bash": "ask", "webfetch": "allow"
})

# 压缩
cfg.setdefault("compaction", {"auto": True, "prune": True})

# 主题
cfg.setdefault("theme", "system")

# watcher.ignore (合并去重)
ignore = cfg.setdefault("watcher", {}).setdefault("ignore", [])
patterns = [
    "**/node_modules/**", "**/dist/**", "**/build/**",
    "**/.next/**", "**/.nuxt/**", "**/.venv/**",
    "**/__pycache__/**", "**/target/**", "**/.git/**",
    "**/coverage/**", "**/.cache/**", "**/.parcel-cache/**",
    "**/.turbo/**", "**/.svelte-kit/**", "**/.angular/**",
]
for pat in patterns:
    if pat not in ignore:
        ignore.append(pat)
cfg["watcher"]["ignore"] = sorted(set(ignore))

# providers
cfg.setdefault("provider", {})
if "deepseek" in providers_arg.split(",") and keys["deepseek"]:
    cfg["provider"]["deepseek"] = {
        "npm": "@ai-sdk/openai-compatible",
        "options": {
            "baseURL": "https://api.deepseek.com/v1",
            "apiKey": "{env:DEEPSEEK_API_KEY}",
            "setCacheKey": True,
        },
    }
if "anthropic" in providers_arg.split(",") and keys["anthropic"]:
    cfg["provider"]["anthropic"] = {
        "options": {"apiKey": "{env:ANTHROPIC_API_KEY}"},
    }
if "openai" in providers_arg.split(",") and keys["openai"]:
    cfg["provider"]["openai"] = {
        "options": {"apiKey": "{env:OPENAI_API_KEY}"},
    }
if "google" in providers_arg.split(",") and keys["google"]:
    cfg["provider"]["google"] = {
        "options": {"apiKey": "{env:GOOGLE_API_KEY}"},
    }

# 默认 model
if not cfg.get("model"):
    first = providers_arg.split(",")[0]
    model_map = {"deepseek": "deepseek/deepseek-v4-pro",
                 "anthropic": "anthropic/claude-sonnet-4-5",
                 "openai": "openai/gpt-5",
                 "google": "google/gemini-2.5-pro"}
    cfg["model"] = model_map.get(first, f"{first}/<set-model>")

target.write_text(json.dumps(cfg, indent=2, ensure_ascii=False) + "\n")
print(f"OK 配置写入: {target}")
print(f"  默认模型: {cfg['model']}")
print(f"  启用的 provider: {list(cfg['provider'].keys())}")
PYEOF

    ok "opencode.json 已就绪"
}

# -----------------------------------------------------------------------------
# 步骤 4: 生成 systemd-env (systemd 格式)
# -----------------------------------------------------------------------------
step_envfile() {
    log "步骤 4/${TOTAL_STEPS}: 生成 systemd env 文件"

    mkdir -p "$OC_CONFIG_DIR"

    # 从 ~/.env.secrets 转换 (或从当前 shell 环境抓)
    local tmp_env
    tmp_env=$(mktemp)

    # 优先从 ~/.env.secrets 读
    if [[ -f "$HOME/.env.secrets" ]]; then
        log "  源: $HOME/.env.secrets"
        grep -v '^[[:space:]]*$' "$HOME/.env.secrets" \
            | sed 's/^[[:space:]]*export[[:space:]]*//' \
            | grep -E '^[A-Z_][A-Z0-9_]*=' \
            > "$tmp_env" || true
    fi

    # 追加当前 shell 中的 Key (作为补充)
    for k in DEEPSEEK_API_KEY ANTHROPIC_API_KEY OPENAI_API_KEY GOOGLE_API_KEY OPENCLAW_GATEWAY_TOKEN; do
        if [[ -n "${!k:-}" ]] && ! grep -q "^${k}=" "$tmp_env" 2>/dev/null; then
            echo "${k}=${!k}" >> "$tmp_env"
        fi
    done

    # 写入目标
    if [[ -s "$tmp_env" ]]; then
        backup_file "$SYSTEMD_ENV_FILE"
        mv "$tmp_env" "$SYSTEMD_ENV_FILE"
        chmod 600 "$SYSTEMD_ENV_FILE"
        local count
        count=$(wc -l < "$SYSTEMD_ENV_FILE")
        ok "systemd env: $SYSTEMD_ENV_FILE ($count 行, chmod 600)"
    else
        warn "未发现任何 API Key, ${SYSTEMD_ENV_FILE} 将不包含敏感变量"
        rm -f "$tmp_env"
    fi
}

# -----------------------------------------------------------------------------
# 步骤 5: 写入 systemd service
# -----------------------------------------------------------------------------
step_systemd() {
    if [[ $ENABLE_SYSTEMD -eq 0 ]]; then
        log "步骤 5/${TOTAL_STEPS}: 跳过 systemd (--no-systemd)"
        return 0
    fi

    log "步骤 5/${TOTAL_STEPS}: 写入 systemd service"

    # 找 opencode 实际路径
    local oc_bin
    oc_bin=$(command -v opencode || echo "$OC_BIN_PATH")
    [[ -x "$oc_bin" ]] || die "opencode 不在 PATH: $oc_bin"

    local service_content
    service_content=$(cat <<EOF
[Unit]
Description=OpenCode Server
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=$(whoami)
Group=$(id -gn)
WorkingDirectory=${HOME}
EnvironmentFile=${SYSTEMD_ENV_FILE}
ExecStart=${oc_bin} serve --hostname 0.0.0.0 --port ${PORT}
Restart=on-failure
RestartSec=3
StandardOutput=journal
StandardError=journal

NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=read-only
ReadWritePaths=${OC_DATA_DIR} ${OC_CONFIG_DIR} ${HOME}/.cache

[Install]
WantedBy=default.target
EOF
)

    # 写入
    echo "$service_content" | sudo_run tee "$SERVICE_FILE" >/dev/null
    sudo_run systemctl daemon-reload
    sudo_run systemctl enable "${SERVICE_NAME}" 2>&1 | sed 's/^/  /'
    sudo_run systemctl restart "${SERVICE_NAME}"
    sleep 2

    if sudo_run systemctl is-active --quiet "${SERVICE_NAME}"; then
        ok "systemd: ${SERVICE_NAME} active (running)"
        log "  监听: ${C_DIM}http://0.0.0.0:${PORT}${C_RST}"
    else
        err "systemd 服务未运行, 请检查: sudo journalctl -u ${SERVICE_NAME} -n 30"
        return 1
    fi
}

# -----------------------------------------------------------------------------
# 步骤 6: ufw 防火墙
# -----------------------------------------------------------------------------
step_firewall() {
    if [[ $ENABLE_FIREWALL -eq 0 ]]; then
        log "步骤 6/${TOTAL_STEPS}: 跳过 ufw (--no-firewall)"
        return 0
    fi

    log "步骤 6/${TOTAL_STEPS}: 配置 ufw 放行 ${LAN_CIDR} → ${PORT}"

    detect_lan_cidr

    # 启用 ufw (如果没启用)
    if ! sudo_run ufw status 2>/dev/null | grep -q "Status: active"; then
        log "  启用 ufw (默认 deny 入站, 放行 SSH)"
        sudo_run ufw allow OpenSSH 2>/dev/null || sudo_run ufw allow 22/tcp
        sudo_run ufw --force enable
    fi

    # 放行规则 (幂等)
    if ! sudo_run ufw status | grep -qE "4096.*ALLOW.*${LAN_CIDR}|^.*ALLOW.*${LAN_CIDR}.*${PORT}"; then
        sudo_run ufw allow from "${LAN_CIDR}" to any port "${PORT}" proto tcp comment "opencode-lan"
        ok "ufw 规则已添加: ${LAN_CIDR} → ${PORT}"
    else
        ok "ufw 规则已存在: ${LAN_CIDR} → ${PORT}"
    fi

    sudo_run ufw status | grep -E "(${PORT}|Status)" | head -5 | sed 's/^/  /'
}

# -----------------------------------------------------------------------------
# 步骤 7: 冒烟测试
# -----------------------------------------------------------------------------
step_smoke() {
    if [[ $RUN_SMOKE_TEST -eq 0 ]]; then
        log "步骤 7/${TOTAL_STEPS}: 跳过冒烟测试 (--no-smoke)"
        return 0
    fi

    log "步骤 7/${TOTAL_STEPS}: 冒烟测试"

    local model
    model=$(python3 -c "import json; print(json.load(open('$USER_OPENCODE_JSON'))['model'])" 2>/dev/null || echo "deepseek/deepseek-chat")
    log "  使用模型: $model"

    local out
    out=$(opencode run --model "$model" "用一句话回复: ping" 2>&1 | tail -5) || {
        err "冒烟测试失败"
        echo "$out" | sed 's/^/  /'
        return 1
    }

    if [[ -n "$out" ]]; then
        ok "Provider 通: $model"
        echo "$out" | sed 's/^/  /'
    else
        err "冒烟测试无输出"
        return 1
    fi
}

# -----------------------------------------------------------------------------
# 步骤 8: 状态汇总
# -----------------------------------------------------------------------------
step_summary() {
    log "步骤 8/${TOTAL_STEPS}: 状态汇总"

    cat <<EOF

${C_GRN}╔════════════════════════════════════════════════════════════════╗
║  OpenCode 部署完成                                                ║
╚════════════════════════════════════════════════════════════════╝${C_RST}

  ${C_BLU}二进制${C_RST}      $(command -v opencode 2>/dev/null) (v$(opencode --version 2>/dev/null | head -1))
  ${C_BLU}配置${C_RST}        ${USER_OPENCODE_JSON}
  ${C_BLU}systemd env${C_RST}  ${SYSTEMD_ENV_FILE} ($(test -f "$SYSTEMD_ENV_FILE" && echo "存在" || echo "缺失"))
  ${C_BLU}systemd unit${C_RST} ${SERVICE_NAME}

EOF

    if [[ $ENABLE_SYSTEMD -eq 1 ]]; then
        cat <<EOF
  ${C_GRN}服务状态${C_RST}    $(sudo_run systemctl is-active "${SERVICE_NAME}" 2>/dev/null || echo "unknown")
  ${C_GRN}监听地址${C_RST}    http://0.0.0.0:${PORT}
  ${C_GRN}本机访问${C_RST}    http://127.0.0.1:${PORT}
EOF
        local ip
        ip=$(hostname -I 2>/dev/null | awk '{print $1}')
        if [[ -n "$ip" ]]; then
            echo "  ${C_GRN}局域网${C_RST}      http://${ip}:${PORT}"
        fi
    fi

    cat <<EOF

  ${C_DIM}常用命令:${C_RST}
    systemctl status ${SERVICE_NAME}        # 查看服务状态
    systemctl restart ${SERVICE_NAME}       # 重启
    journalctl -u ${SERVICE_NAME} -f        # 实时日志
    opencode run --model <m> \"prompt\"      # 单次执行
    opencode models | grep -i <provider>    # 查看可用模型
    opencode session list                   # 历史会话

  ${C_DIM}卸载:${C_RST}
    ${SCRIPT_NAME} --uninstall

EOF
}

# -----------------------------------------------------------------------------
# 卸载
# -----------------------------------------------------------------------------
do_uninstall() {
    warn "执行卸载模式"

    # 停服务
    if [[ $ENABLE_SYSTEMD -eq 1 ]] && command_exists systemctl; then
        if systemctl list-units --type=service --all 2>/dev/null | grep -q "${SERVICE_NAME}"; then
            log "  停 ${SERVICE_NAME}"
            sudo_run systemctl stop "${SERVICE_NAME}" 2>/dev/null || true
            sudo_run systemctl disable "${SERVICE_NAME}" 2>/dev/null || true
            sudo_run rm -f "$SERVICE_FILE"
            sudo_run systemctl daemon-reload
            ok "systemd 清理完成"
        fi
    fi

    # 删 ufw
    if [[ $ENABLE_FIREWALL -eq 1 ]] && command_exists ufw; then
        if sudo_run ufw status 2>/dev/null | grep -q "opencode-lan"; then
            log "  删 ufw 规则"
            sudo_run ufw delete allow from "${LAN_CIDR}" to any port "${PORT}" proto tcp 2>/dev/null || true
            ok "ufw 规则已删除"
        fi
    fi

    # 删配置
    if [[ -d "$OC_CONFIG_DIR" ]]; then
        read -rp "  删除配置目录 $OC_CONFIG_DIR? (含 opencode.json, systemd-env, 备份) [y/N] " ans
        if [[ "$ans" =~ ^[Yy]$ ]]; then
            rm -rf "$OC_CONFIG_DIR"
            ok "配置已删除"
        else
            log "  配置目录保留"
        fi
    fi

    # 删数据
    if [[ -d "$OC_DATA_DIR" ]]; then
        read -rp "  删除数据目录 $OC_DATA_DIR? (含所有 session) [y/N] " ans
        if [[ "$ans" =~ ^[Yy]$ ]]; then
            rm -rf "$OC_DATA_DIR"
            ok "数据已删除"
        fi
    fi

    # 删二进制
    if [[ -x "$OC_BIN_PATH" ]]; then
        read -rp "  卸载 opencode 二进制 (npm i -g opencode-ai)? [y/N] " ans
        if [[ "$ans" =~ ^[Yy]$ ]]; then
            npm uninstall -g opencode-ai 2>/dev/null || true
            ok "二进制已卸载"
        fi
    fi

    ok "卸载完成"
    exit 0
}

# -----------------------------------------------------------------------------
# 主流程
# -----------------------------------------------------------------------------
TOTAL_STEPS=8
parse_args "$@"

# 卸载模式
if [[ $UNINSTALL -eq 1 ]]; then
    do_uninstall
fi

# Banner
cat <<EOF
${C_BLU}╭─────────────────────────────────────────────╮
│  OpenCode WSL 部署脚本 v${SCRIPT_VERSION}                  │
│  WPS 灵犀 · 2026-06-17                       │
╰─────────────────────────────────────────────╯${C_RST}

  Providers:  ${PROVIDERS}
  Port:       ${PORT}
  LAN:        ${LAN_CIDR}
  systemd:    $([[ $ENABLE_SYSTEMD -eq 1 ]] && echo "yes" || echo "no")
  firewall:   $([[ $ENABLE_FIREWALL -eq 1 ]] && echo "yes" || echo "no")
  smoke test: $([[ $RUN_SMOKE_TEST -eq 1 ]] && echo "yes" || echo "no")

EOF

step_check
step_install
step_config
step_envfile
step_systemd
step_firewall
step_smoke
step_summary

ok "全部完成 🎉"
