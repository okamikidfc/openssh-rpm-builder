#!/bin/sh
#===============================================================================
# 源码版本检测和下载
#===============================================================================

# 检测最新版本
detect_latest_version() {
    header "检测最新版 OpenSSH"

    info "正在从 $OPENBSD_URL 获取版本列表..."

    _version_list=$(curl -sL "$OPENBSD_URL" 2>/dev/null | \
        sed -n 's/.*openssh-\([0-9]\+\.[0-9]\+p[0-9]\+\).tar.gz.*/\1/p' | \
        sort -t. -k1,1n -k2,2n -k3,3V 2>/dev/null | tail -1)

    if [ -z "$_version_list" ]; then
        warn "官方源获取失败，尝试 GitHub..."
        _version_list=$(curl -sL "https://api.github.com/repos/openssh/openssh-portable/releases/latest" 2>/dev/null | \
            sed -n 's/.*"tag_name": *"V_\([0-9]\+\)_\([0-9]\+\)_P\([0-9]\+\).*/\1.\2p\3/p')
    fi

    if [ -z "$_version_list" ]; then
        _v=$(curl -sL "$OPENBSD_URL" 2>/dev/null | \
            sed -n 's/.*openssh-\([0-9]\+\.[0-9]\+p[0-9]\+\).tar.gz.*/\1/p' | \
            sort -t. -k1,1n -k2,2n -k3,3V 2>/dev/null | tail -1)
        [ -n "$_v" ] && _version_list="$_v"
    fi

    if [ -z "$_version_list" ]; then
        error "无法检测最新版本，请使用 -v 参数手动指定"
        exit 1
    fi

    VERSION="$_version_list"
    info "检测到最新版本: $VERSION"
}

# 下载源码
download_source() {
    header "下载 OpenSSH $VERSION 源码包"

    _sources_dir="${BUILD_DIR}/SOURCES"
    mkdir -p "$_sources_dir"

    # 使用本地文件
    if [ -n "$SOURCE_FILE" ] && [ -f "$SOURCE_FILE" ]; then
        info "使用本地源码包: $SOURCE_FILE"
        _target="${_sources_dir}/openssh-${VERSION}.tar.gz"
        cp "$SOURCE_FILE" "$_target"
        info "已重命名为: openssh-${VERSION}.tar.gz"
        return
    fi

    _filename="openssh-${VERSION}.tar.gz"
    _target="${_sources_dir}/${_filename}"

    # 检查已有文件
    if [ -f "$_target" ] && [ "$FORCE_REBUILD" -eq 0 ]; then
        if gzip -t "$_target" 2>/dev/null; then
            info "源码包已存在且通过完整性检查 ✓"
            return
        else
            warn "文件损坏，重新下载..."
        fi
    fi

    _downloaded=0

    info "尝试 Cloudflare CDN 源..."
    curl -fSL --connect-timeout 15 --max-time 300 \
        -o "$_target" "$CLOUDFLARE_MIRROR/$_filename" 2>/dev/null && \
    gzip -t "$_target" 2>/dev/null && _downloaded=1

    if [ "$_downloaded" -eq 0 ]; then
        _github_tag="V_$(printf '%s' "$VERSION" | sed 's/\./_/g; s/p/_P/')"
        info "尝试 GitHub 镜像源..."
        curl -fSL --connect-timeout 15 --max-time 300 \
            -o "$_target" "$GITHUB_MIRROR/$_github_tag.tar.gz" 2>/dev/null && \
        gzip -t "$_target" 2>/dev/null && _downloaded=1
    fi

    if [ "$_downloaded" -eq 0 ]; then
        info "尝试 OpenBSD 官方源..."
        curl -fSL --connect-timeout 15 --max-time 300 \
            -o "$_target" "$OPENBSD_URL/$_filename" 2>/dev/null && \
        gzip -t "$_target" 2>/dev/null && _downloaded=1
    fi

    if [ "$_downloaded" -eq 0 ]; then
        error "所有下载源均失败！"
        error "请手动下载后使用 -f 参数指定本地文件"
        error "下载地址: https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-${VERSION}.tar.gz"
        exit 1
    fi

    info "源码包下载成功 ✓"
}