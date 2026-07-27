#!/bin/sh
#===============================================================================
# 依赖安装
#===============================================================================

install_deps() {
    header "安装编译依赖"

    if [ "$SKIP_DEPS" -eq 1 ]; then
        info "已跳过依赖安装 (--skip-deps)"
        return
    fi

    _use_sudo=""
    if ! is_root; then
        if has_command sudo; then
            _use_sudo="sudo"
            info "将以 sudo 权限安装依赖包"
        else
            warn "非 root 用户且无 sudo，跳过依赖安装..."
            return
        fi
    fi

    # 检测包管理器
    _pkg_install=""
    if has_command yum; then
        _pkg_install="${_use_sudo} yum install -y"
    elif has_command dnf; then
        _pkg_install="${_use_sudo} dnf install -y"
    elif has_command apt-get; then
        warn "检测到 Debian/Ubuntu 系统，RPM 构建推荐使用 Kylin/CentOS"
        _pkg_install="${_use_sudo} apt-get install -y"
    else
        warn "未检测到支持的包管理器，跳过依赖安装"
        warn "请确保已安装: gcc make rpm-build openssl-devel pam-devel zlib-devel"
        return
    fi

    if [ -n "$_pkg_install" ]; then
        info "安装编译依赖包..."
        $_pkg_install \
            gcc gcc-c++ make autoconf automake \
            rpm-build rpmdevtools \
            openssl-devel pam-devel zlib-devel \
            libselinux-devel krb5-devel libedit-devel \
            perl perl-IPC-Cmd wget curl \
            xauth libXt-devel gtk2-devel tk-devel 2>&1 | tail -5 || true
        info "编译依赖安装完成 ✓"
    fi
}