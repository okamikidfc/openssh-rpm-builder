#!/bin/sh
#===============================================================================
# 操作系统检测
#===============================================================================

check_os() {
    header "检查操作系统环境"

    if [ -f /etc/os-release ]; then
        _saved_version="$VERSION"
        . /etc/os-release
        VERSION="$_saved_version"
        info "操作系统: $PRETTY_NAME"
    else
        warn "无法检测操作系统类型，继续执行..."
    fi

    _missing=""
    for _cmd in rpm rpmbuild tar gcc make; do
        if ! has_command "$_cmd"; then
            _missing="$_missing $_cmd"
        fi
    done

    if [ -n "$_missing" ]; then
        warn "缺少以下工具:$_missing"
        if [ "$SKIP_DEPS" -eq 1 ]; then
            warn "已跳过依赖安装，请确保手动安装缺失工具"
        else
            info "将在下一步安装缺失工具"
        fi
    else
        info "基础构建工具已安装 ✓"
    fi
}