#!/bin/sh
#===============================================================================
# 配置和参数解析
#===============================================================================

# --- 全局变量（可被其他模块引用） ---
WORK_DIR=""
OUTPUT_DIR=""
VERSION=""
SOURCE_FILE=""
DIST_TAG="ky10"
SKIP_DEPS=0
FORCE_REBUILD=0
BUILD_DIR=""

# 源码下载地址
OPENBSD_URL="https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable"
GITHUB_MIRROR="https://github.com/openssh/openssh-portable/archive/refs/tags"
CLOUDFLARE_MIRROR="https://cloudflare.cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable"

# --- 帮助信息 ---
usage() {
    cat <<EOF
用法: $0 [选项]

选项:
  -v VERSION            指定版本（如 10.3p1），默认自动检测最新版
  -f PATH               使用本地已下载的源码包
  -o DIR                指定 RPM 输出目录（默认: 当前目录/RPMS/）
  -d TAG                指定发行版标签（默认: ky10，可选: el7/el8/el9）
  --skip-deps           跳过安装编译依赖
  --force               强制重新构建
  -h                    显示帮助

示例:
  $0                                         # 自动下载最新版
  $0 -v 10.3p1                               # 指定版本
  $0 -f ./openssh-10.2p1.tar.gz              # 使用本地源码包
  $0 -v 10.3p1 -o /tmp/rpms                  # 指定输出目录
EOF
    exit 0
}

# --- 参数解析 ---
parse_args() {
    WORK_DIR=$(pwd)
    
    while [ $# -gt 0 ]; do
        case "$1" in
            -v|--version)
                VERSION="$2"; shift 2 ;;
            -f|--file)
                SOURCE_FILE="$2"; shift 2 ;;
            -o|--output)
                OUTPUT_DIR="$2"; shift 2 ;;
            -d|--dist)
                DIST_TAG="$2"; shift 2 ;;
            --skip-deps)
                SKIP_DEPS=1; shift ;;
            --force)
                FORCE_REBUILD=1; shift ;;
            -h|--help)
                usage ;;
            *)
                error "未知选项: $1"; usage ;;
        esac
    done

    # 从文件名解析版本
    if [ -n "$SOURCE_FILE" ]; then
        if [ ! -f "$SOURCE_FILE" ]; then
            error "指定的源码包文件不存在: $SOURCE_FILE"
            exit 1
        fi
        if [ -z "$VERSION" ]; then
            _basename=$(basename "$SOURCE_FILE")
            VERSION=$(printf '%s' "$_basename" | sed -n \
                -e 's/^openssh-\([0-9]\+\.[0-9]\+p[0-9]\+\)\.tar\.gz$/\1/p' \
                -e 's/^openssh-\([0-9]\+\.[0-9]\+\)\.tar\.gz$/\1p0/p')
            if [ -z "$VERSION" ]; then
                error "无法从文件名解析版本号，请使用 -v 参数指定"
                exit 1
            fi
            info "从文件名解析出版本号: $VERSION"
        fi
    fi

    OUTPUT_DIR="${OUTPUT_DIR:-$WORK_DIR/RPMS}"
}

# --- 打印配置摘要 ---
print_summary() {
    echo ""
    info "========================================"
    info " OpenSSH 版本:     ${VERSION}"
    info " RPM 输出目录:     ${OUTPUT_DIR}"
    info " 发行版标签:       .${DIST_TAG}"
    info "========================================"
    echo ""
}

# --- 准备构建环境 ---
prepare_build_env() {
    header "准备 RPM 构建环境"
    BUILD_DIR="$WORK_DIR/rpmbuild-ssh-${VERSION}"
    mkdir -p "$BUILD_DIR/BUILD" "$BUILD_DIR/BUILDROOT" \
             "$BUILD_DIR/RPMS/x86_64" "$BUILD_DIR/RPMS/aarch64" \
             "$BUILD_DIR/RPMS/noarch" \
             "$BUILD_DIR/SOURCES" "$BUILD_DIR/SPECS" "$BUILD_DIR/SRPMS"
    info "构建目录已创建: $BUILD_DIR"
}