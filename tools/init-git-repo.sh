#!/usr/bin/env bash
# =============================================================================
# init-git-repo.sh
# -----------------------------------------------------------------------------
# 一键初始化 Git 仓库并完成首次提交 / 推送
#
# 特性:
#   - 幂等: 重复运行不破坏现有仓库
#   - 自动生成 .gitignore
#   - 自动检测已存在仓库 / 远程 / 配置
#   - 支持 GPG 签名
#   - 可选推送到远程
#   - 可选创建初始 tag
#
# 用法:
#   ./init-git-repo.sh                                # 默认初始化
#   ./init-git-repo.sh -u "王龙德" -e "you@example.com"
#   ./init-git-repo.sh -r git@github.com:xxx/yyy.git
#   ./init-git-repo.sh --push                         # 推送到远程
#   ./init-git-repo.sh --tag v1.0.0                   # 创建 tag
#   ./init-git-repo.sh --gpg                          # GPG 签名
#   ./init-git-repo.sh -h                             # 帮助
#
# Author: WPS 灵犀
# Version: 1.0.0
# Date: 2026-06-17
# =============================================================================

set -euo pipefail

# -----------------------------------------------------------------------------
# 常量
# -----------------------------------------------------------------------------
# SC2155 修复: 拆开 readonly 声明和命令替换赋值, 避免掩盖 $(basename "$0") 的退出码
SCRIPT_NAME="$(basename "$0")"
readonly SCRIPT_NAME
readonly SCRIPT_VERSION="1.0.0"

# 默认参数
USER_NAME="${GIT_AUTHOR_NAME:-王龙德}"
USER_EMAIL="${GIT_AUTHOR_EMAIL:-}"
REMOTE_URL=""
PUSH=false
TAG=""
INITIAL_BRANCH="main"
GPG_SIGN=false
VERBOSE=false
ASSUME_YES=false
GITIGNORE_TEMPLATE="default"

# -----------------------------------------------------------------------------
# 颜色
# -----------------------------------------------------------------------------
if [[ -t 1 ]]; then
    C_RED=$'\033[0;31m'; C_GRN=$'\033[0;32m'; C_YEL=$'\033[0;33m'
    C_BLU=$'\033[0;34m'; C_DIM=$'\033[2m'; C_RST=$'\033[0m'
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
${SCRIPT_NAME} v${SCRIPT_VERSION} - 一键初始化 Git 仓库

${C_DIM}用法:${C_RST}
  ${SCRIPT_NAME} [选项]

${C_DIM}选项:${C_RST}
  -u, --user NAME       Git 用户名 (默认: 王龙德)
  -e, --email EMAIL     Git 邮箱
  -r, --remote URL      远程仓库 URL (如 git@github.com:user/repo.git)
  -b, --branch NAME     默认分支名 (默认: main)
  -t, --tag TAG         创建初始 tag (如 v1.0.0)
  -g, --gpg             用 GPG 签名提交
      --push            推送到远程
      --no-push         不推送 (默认)
  -y, --yes             非交互模式
  -v, --verbose         详细输出
  -h, --help            显示帮助

${C_DIM}环境变量:${C_RST}
  GIT_AUTHOR_NAME, GIT_AUTHOR_EMAIL   Git 用户信息
  GPG_TTY                             GPG 终端 (自动设置)

${C_DIM}示例:${C_RST}
  ${SCRIPT_NAME}                                            # 默认初始化
  ${SCRIPT_NAME} -e you@example.com                         # 设邮箱
  ${SCRIPT_NAME} -r git@github.com:user/repo.git --push     # 初始化 + 推送
  ${SCRIPT_NAME} --tag v1.0.0                               # 创建初始 tag
  ${SCRIPT_NAME} -g                                         # GPG 签名
  ${SCRIPT_NAME} -y                                         # 全自动模式

EOF
}

# -----------------------------------------------------------------------------
# 参数解析
# -----------------------------------------------------------------------------
parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -u|--user)       USER_NAME="$2"; shift 2 ;;
            -e|--email)      USER_EMAIL="$2"; shift 2 ;;
            -r|--remote)     REMOTE_URL="$2"; shift 2 ;;
            -b|--branch)     INITIAL_BRANCH="$2"; shift 2 ;;
            -t|--tag)        TAG="$2"; shift 2 ;;
            -g|--gpg)        GPG_SIGN=true; shift ;;
            --push)          PUSH=true; shift ;;
            --no-push)       PUSH=false; shift ;;
            -y|--yes)        ASSUME_YES=true; shift ;;
            -v|--verbose)    VERBOSE=true; shift ;;
            -h|--help)       usage; exit 0 ;;
            *) die "未知参数: $1 (用 -h 查看帮助)" ;;
        esac
    done
}

# -----------------------------------------------------------------------------
# 工具函数
# -----------------------------------------------------------------------------
command_exists() { command -v "$1" >/dev/null 2>&1; }

run() {
    if [[ $VERBOSE == true ]]; then
        echo "${C_DIM}\$ $*${C_RST}"
        "$@"
    else
        "$@" >/dev/null 2>&1
    fi
}

# 询问 (y/N)
ask() {
    if [[ $ASSUME_YES == true ]]; then
        return 0
    fi
    local prompt="$1"
    local default="${2:-N}"
    local answer
    read -rp "$prompt [$default] " answer
    answer="${answer:-$default}"
    [[ "$answer" =~ ^[Yy]$ ]]
}

# 检测 .git 是否存在
is_git_repo() { [[ -d .git ]]; }

# 获取 git status
git_status_clean() {
    [[ -z "$(git status --porcelain 2>/dev/null)" ]]
}

# -----------------------------------------------------------------------------
# 步骤 1: 前置检查
# -----------------------------------------------------------------------------
step_check() {
    log "步骤 1/8: 环境检查"

    command_exists git || die "git 未安装"
    ok "git: $(git --version)"

    # 检查当前目录
    local cwd
    cwd=$(basename "$PWD")
    log "当前目录: $cwd"

    # 检查是否已有 .git
    if is_git_repo; then
        warn "检测到已存在的 .git 目录"
        log "  当前分支: $(git symbolic-ref --short HEAD 2>/dev/null || echo 'detached')"
        log "  当前远程: $(git remote -v 2>/dev/null | head -2 || echo '无')"
        log "  本次操作将保留现有仓库, 仅补缺"
    fi

    # 邮箱必须提供
    if [[ -z "$USER_EMAIL" ]]; then
        warn "未提供邮箱, 尝试从 git config 全局读"
        USER_EMAIL=$(git config --global user.email 2>/dev/null || echo "")
        if [[ -z "$USER_EMAIL" ]]; then
            die "未提供邮箱, 请用 -e 指定 (例如: -e you@example.com)"
        fi
    fi
    ok "Git 用户: $USER_NAME <$USER_EMAIL>"

    # GPG 检查
    if [[ $GPG_SIGN == true ]]; then
        command_exists gpg || die "GPG 签名需 gpg, 但未安装"
        local signing_key
        signing_key=$(git config --global user.signingkey 2>/dev/null || echo "")
        if [[ -z "$signing_key" ]]; then
            warn "未配置 user.signingkey, 尝试自动选择"
            signing_key=$(gpg --list-secret-keys --with-colons 2>/dev/null | awk -F: '/^sec/ {print $5; exit}')
            if [[ -n "$signing_key" ]]; then
                git config --global user.signingkey "$signing_key"
                ok "自动设置 signing key: $signing_key"
            else
                die "未找到 GPG 密钥, 请先生成: gpg --gen-key"
            fi
        else
            ok "GPG signing key: $signing_key"
        fi
    fi
}

# -----------------------------------------------------------------------------
# 步骤 2: git init
# -----------------------------------------------------------------------------
step_init() {
    log "步骤 2/8: 初始化仓库"

    if is_git_repo; then
        ok ".git 已存在, 跳过"
    else
        run git init -b "$INITIAL_BRANCH"
        ok "已初始化 (默认分支: $INITIAL_BRANCH)"
    fi

    # 设置本地 user (优先用参数, 不污染全局)
    run git config user.name "$USER_NAME"
    run git config user.email "$USER_EMAIL"
    ok "本地 user: $(git config user.name) <$(git config user.email)>"

    # 默认分支
    if [[ "$(git symbolic-ref --short HEAD 2>/dev/null || echo '')" != "$INITIAL_BRANCH" ]]; then
        if git show-ref --verify --quiet "refs/heads/$INITIAL_BRANCH" 2>/dev/null; then
            run git symbolic-ref HEAD "refs/heads/$INITIAL_BRANCH"
        fi
    fi
}

# -----------------------------------------------------------------------------
# 步骤 3: 创建 .gitignore
# -----------------------------------------------------------------------------
step_ignore() {
    log "步骤 3/8: 创建 .gitignore"

    if [[ -f .gitignore ]]; then
        ok ".gitignore 已存在, 保留"
        return
    fi

    cat > .gitignore <<'GITIGNORE'
# =============================================================================
# .gitignore for opencode-wsl-deploy
# =============================================================================

# --- 编辑器 / IDE ---
.idea/
.vscode/
*.swp
*.swo
*~
.DS_Store
Thumbs.db
*.sublime-project
*.sublime-workspace

# --- 临时文件 ---
*.tmp
*.bak
*.bak.*
*.orig
*.log
*.pid
*.seed
*.pid.lock

# --- 敏感信息 (绝不能提交!) ---
.env
.env.local
.env.*.local
*.pem
*.key
*.crt
*.p12
secrets/
config.local.*

# --- 构建产物 (如有) ---
dist/
build/
out/
*.tar.gz
*.tar.bz2
*.zip
*.tgz

# --- 依赖目录 (如有) ---
node_modules/
vendor/
__pycache__/
*.pyc
.venv/
venv/

# --- 测试产物 ---
coverage/
.nyc_output/
*.lcov
.pytest_cache/

# --- OpenCode 运行时数据 (本仓库已 gitignore, 仅作提醒) ---
# 这些是部署后的运行时数据, 不会进仓库, 但用户可能要排除
# ~/.config/opencode/package.json
# ~/.config/opencode/package-lock.json
# ~/.config/opencode/node_modules/

# --- WSL 特定 ---
.wslconfig.bak

# --- 个人脚本 / 测试 ---
scratch/
test-local/
TODO.local.md
GITIGNORE

    ok ".gitignore 已创建"
    log "  包含: IDE/编辑器、临时文件、敏感信息、构建产物、依赖目录"
}

# -----------------------------------------------------------------------------
# 步骤 4: 添加远程
# -----------------------------------------------------------------------------
step_remote() {
    log "步骤 4/8: 配置远程"

    local existing
    existing=$(git remote get-url origin 2>/dev/null || echo "")

    if [[ -n "$existing" ]]; then
        ok "origin 已存在: $existing"
        if [[ -n "$REMOTE_URL" && "$existing" != "$REMOTE_URL" ]]; then
            warn "请求的新 URL 与已存在不同"
            if ask "是否更新 origin 到 $REMOTE_URL? [y/N]"; then
                run git remote set-url origin "$REMOTE_URL"
                ok "origin 已更新"
            fi
        fi
        return
    fi

    if [[ -z "$REMOTE_URL" ]]; then
        warn "未指定远程 URL (-r), 跳过添加远程"
        log "  后续可手动: git remote add origin <url>"
        return
    fi

    run git remote add origin "$REMOTE_URL"
    ok "origin 已添加: $REMOTE_URL"
}

# -----------------------------------------------------------------------------
# 步骤 5: 状态检查
# -----------------------------------------------------------------------------
step_status() {
    log "步骤 5/8: 检查工作区状态"

    if git_status_clean; then
        ok "工作区干净, 无变更"
    else
        local count
        count=$(git status --porcelain | wc -l)
        log "  待添加文件: $count"
        if [[ $VERBOSE == true ]]; then
            git status --short | head -20 | sed 's/^/    /'
            if [[ $count -gt 20 ]]; then
                log "  ... 还有 $((count - 20)) 个"
            fi
        fi
    fi
}

# -----------------------------------------------------------------------------
# 步骤 6: 首次提交
# -----------------------------------------------------------------------------
step_commit() {
    log "步骤 6/8: 首次提交"

    if ! git_status_clean; then
        run git add .
        local added
        added=$(git diff --cached --name-only | wc -l)
        ok "已暂存 $added 个文件"
    else
        log "  无文件可暂存"
    fi

    # 检查 HEAD 是否有提交
    if git rev-parse --verify HEAD >/dev/null 2>&1; then
        # 已有提交
        local last_commit
        last_commit=$(git log -1 --oneline 2>/dev/null || echo "无")
        ok "已有 HEAD: $last_commit"
        if ask "是否要创建新提交? [y/N]"; then
            do_commit
        fi
    else
        # 首次提交
        do_commit
    fi
}

do_commit() {
    # SC2155 修复: 拆开 local 声明和字符串赋值, 让 $(date ...) 的退出码能被捕获
    local commit_msg
    commit_msg="chore: initial commit

项目: opencode-wsl-deploy
版本: v1.0.0
日期: $(date +%Y-%m-%d)

包含:
- setup-opencode-wsl.sh: WSL 一键部署脚本
- README.md: 用户文档
- CHANGELOG.md: 变更日志
- CONTRIBUTING.md: 贡献指南
- SECURITY.md: 安全政策
- LICENSE: MIT 许可证
- .github/: Issue/PR 模板 + CI 工作流"

    local gpg_flag=""
    if [[ $GPG_SIGN == true ]]; then
        gpg_flag="-S"
    fi

    if run git commit $gpg_flag -m "$commit_msg"; then
        local short
        short=$(git log -1 --oneline 2>/dev/null)
        ok "提交成功: $short"
    else
        warn "无变更需提交"
    fi
}

# -----------------------------------------------------------------------------
# 步骤 7: 创建 tag
# -----------------------------------------------------------------------------
step_tag() {
    log "步骤 7/8: 创建 tag"

    if [[ -z "$TAG" ]]; then
        log "  未指定 --tag, 跳过"
        return
    fi

    # 验证 SemVer
    if ! [[ "$TAG" =~ ^v([0-9]+)\.([0-9]+)\.([0-9]+)(-([a-zA-Z0-9.-]+))?$ ]]; then
        die "tag 不符合 SemVer 格式: $TAG (期望: v1.0.0 或 v1.0.0-rc1)"
    fi

    # 检查是否已存在
    if git tag --list | grep -q "^${TAG}$"; then
        warn "tag $TAG 已存在"
        if ask "是否删除并重新创建? [y/N]"; then
            run git tag -d "$TAG"
        else
            return
        fi
    fi

    local tag_msg="Release ${TAG}

详见 CHANGELOG.md"

    local tag_sign_flag=""
    if [[ $GPG_SIGN == true ]]; then
        tag_sign_flag="-s"
    fi

    if run git tag $tag_sign_flag -a "$TAG" -m "$tag_msg"; then
        ok "tag 已创建: $TAG"
        git show "$TAG" --stat --no-patch 2>/dev/null | head -5 | sed 's/^/  /'
    fi
}

# -----------------------------------------------------------------------------
# 步骤 8: 推送
# -----------------------------------------------------------------------------
step_push() {
    log "步骤 8/8: 推送到远程"

    if [[ $PUSH != true ]]; then
        log "  未指定 --push, 跳过推送"
        return
    fi

    local origin
    origin=$(git remote get-url origin 2>/dev/null || echo "")
    if [[ -z "$origin" ]]; then
        die "未配置 origin 远程, 无法推送 (用 -r 指定)"
    fi

    log "  推送到: $origin"
    log "  分支: $INITIAL_BRANCH"

    if [[ -n "$TAG" ]]; then
        if ask "同时推送 tag $TAG? [y/N]"; then
            run git push -u origin "$INITIAL_BRANCH" --tags
        else
            run git push -u origin "$INITIAL_BRANCH"
        fi
    else
        run git push -u origin "$INITIAL_BRANCH"
    fi

    ok "推送完成"
}

# -----------------------------------------------------------------------------
# 状态汇总
# -----------------------------------------------------------------------------
step_summary() {
    log "完成 ✅"

    cat <<EOF

${C_GRN}╔═══════════════════════════════════════════════════════════════╗
║  Git 仓库初始化完成                                              ║
╚═══════════════════════════════════════════════════════════════╝${C_RST}

  ${C_BLU}仓库根${C_RST}      $(pwd)
  ${C_BLU}默认分支${C_RST}    $(git symbolic-ref --short HEAD 2>/dev/null || echo 'detached')
  ${C_BLU}用户名${C_RST}      $(git config user.name) <$(git config user.email)>

  ${C_BLU}远程${C_RST}        $(git remote -v 2>/dev/null | head -2 || echo '未配置')

  ${C_BLU}最新提交${C_RST}    $(git log -1 --oneline 2>/dev/null || echo '无')

  ${C_BLU}Tags${C_RST}        $(git tag -l 2>/dev/null | head -5 || echo '无')

  ${C_BLU}文件统计${C_RST}
    提交数:    $(git rev-list --count HEAD 2>/dev/null || echo 0)
    跟踪文件:  $(git ls-files | wc -l)
    .gitignore: $(if [[ -f .gitignore ]]; then echo "✓"; else echo "✗"; fi)

EOF

    if [[ $PUSH != true && -n "$(git remote -v 2>/dev/null)" ]]; then
        cat <<EOF
  ${C_DIM}提示: 你可以稍后推送:${C_RST}
    git push -u origin $INITIAL_BRANCH
EOF
    fi

    cat <<EOF
  ${C_DIM}下一步建议:${C_RST}
    1. 在 GitHub 创建空仓库: https://github.com/new
    2. 关联并推送: git remote add origin <url> && git push -u origin $INITIAL_BRANCH
    3. 配置 branch protection (Settings > Branches)
    4. 启用 Dependabot / Code scanning (Security tab)
    5. 标记 1-2 个 good first issue 给新贡献者

EOF
}

# -----------------------------------------------------------------------------
# 主流程
# -----------------------------------------------------------------------------
TOTAL_STEPS=8
parse_args "$@"

# Banner
cat <<EOF
${C_BLU}╭─────────────────────────────────────────────╮
│  Git 仓库初始化脚本 v${SCRIPT_VERSION}                    │
│  WPS 灵犀 · 2026-06-17                       │
╰─────────────────────────────────────────────╯${C_RST}

  用户:       $USER_NAME
  邮箱:       $USER_EMAIL
  默认分支:   $INITIAL_BRANCH
  远程:       ${REMOTE_URL:-未指定}
  推送:       $([[ $PUSH == true ]] && echo "是" || echo "否")
  Tag:        ${TAG:-无}
  GPG 签名:   $([[ $GPG_SIGN == true ]] && echo "是" || echo "否")

EOF

step_check
step_init
step_ignore
step_remote
step_status
step_commit
step_tag
step_push
step_summary

ok "全部完成 🎉"
