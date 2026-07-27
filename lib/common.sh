#!/bin/sh
#===============================================================================
# 公共函数：颜色输出、日志、工具函数
#===============================================================================

# --- 颜色 ---
if [ -t 1 ]; then
    RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'
    BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'
else
    RED=''; GREEN=''; YELLOW=''; BLUE=''; CYAN=''; NC=''
fi

# --- 日志函数 ---
info()   { printf "${GREEN}[INFO]${NC} %s\n" "$*"; }
warn()   { printf "${YELLOW}[WARN]${NC} %s\n" "$*"; }
error()  { printf "${RED}[ERROR]${NC} %s\n" "$*" >&2; }
step()   { printf "${BLUE}[STEP]${NC} %s\n" "$*"; }
header() { printf "\n${CYAN}━━━ %s ━━━${NC}\n" "$*"; }

# --- Banner ---
print_banner() {
    echo ""
    printf "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}\n"
    printf "${CYAN}║     OpenSSH RPM 一键打包脚本 (POSIX sh)                ║${NC}\n"
    printf "${CYAN}║     适用于 Kylin V10 / RHEL / CentOS                   ║${NC}\n"
    printf "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}\n"
    echo ""
}

# --- 工具函数 ---
is_root() { [ "$(id -u)" -eq 0 ]; }

has_command() { command -v "$1" >/dev/null 2>&1; }

get_nproc() {
    nproc 2>/dev/null || echo 1
}

# 安全删除目录
safe_rm() {
    [ -n "$1" ] && [ "$1" != "/" ] && [ -d "$1" ] && rm -rf "$1" 2>/dev/null || true
}