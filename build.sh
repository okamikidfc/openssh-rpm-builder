#!/bin/sh
#===============================================================================
# OpenSSH RPM 打包脚本 - 主入口
#===============================================================================

set -eu

# 获取脚本所在目录
SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)

# 加载所有模块
. "$SCRIPT_DIR/lib/common.sh"
. "$SCRIPT_DIR/lib/config.sh"
. "$SCRIPT_DIR/lib/os.sh"
. "$SCRIPT_DIR/lib/deps.sh"
. "$SCRIPT_DIR/lib/source.sh"
. "$SCRIPT_DIR/lib/spec.sh"
. "$SCRIPT_DIR/lib/rpm.sh"

#===============================================================================
# 主流程
#===============================================================================
main() {
    print_banner
    
    parse_args "$@"
    check_os
    
    if [ -z "$VERSION" ]; then
        detect_latest_version
    fi
    
    print_summary
    
    install_deps
    prepare_build_env
    download_source
    generate_spec
    build_rpm
    _build_ok=$?
    
    if [ "$_build_ok" -eq 0 ]; then
        show_results
    else
        error "构建失败，请检查错误信息"
        exit 1
    fi
    
    cleanup_build
    info "所有操作完成！RPM 包位置: $OUTPUT_DIR/"
}

main "$@"