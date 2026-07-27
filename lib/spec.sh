#!/bin/sh
#===============================================================================
# RPM Spec 文件生成
#===============================================================================

generate_spec() {
    header "生成 RPM Spec 文件"

    _spec_file="$BUILD_DIR/SPECS/openssh.spec"
    mkdir -p "$(dirname "$_spec_file")"

    # 使用模板文件
    _template="${SCRIPT_DIR}/templates/openssh.spec.template"
    if [ -f "$_template" ]; then
        info "使用模板文件: $_template"
        cp "$_template" "$_spec_file"
    else
        error "模板文件不存在: $_template"
        exit 1
    fi

    # 替换变量
    _date=$(LC_ALL=C date '+%a %b %d %Y')
    sed -i \
        -e "s|@VERSION@|${VERSION}|g" \
        -e "s|@OPENBSD_URL@|${OPENBSD_URL}|g" \
        -e "s|@DATE@|${_date}|g" \
        "$_spec_file"

    # 自动适配解压目录名
    _source_tar="${BUILD_DIR}/SOURCES/openssh-${VERSION}.tar.gz"
    if [ -f "$_source_tar" ]; then
        _actual_dir=$(tar tzf "$_source_tar" 2>/dev/null | \
            sed 's@^\./@@' | \
            awk -F/ 'NF>1{print $1}' | \
            sort -u | head -1)
        _expected_dir="openssh-${VERSION}"
        if [ -n "$_actual_dir" ] && [ "$_actual_dir" != "$_expected_dir" ]; then
            sed -i "s/%setup -q -n openssh-%{version}/%setup -q -n ${_actual_dir}/" "$_spec_file"
            info "tarball 解压目录为: $_actual_dir，已自动适配 spec"
        fi
    fi

    info "Spec 文件已生成: $_spec_file"
}