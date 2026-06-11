#!/bin/bash
# ── run.sh ──────────────────────────────────────────────────────────────
# APKMod Tool — Android APK解包、修改、重打包与验证工具
#
# Usage:
#   ./run.sh                    # Interactive menu mode
#   ./run.sh all [apk path]     # Run full pipeline
#   ./run.sh 1 [apk path]       # Decompile only
#   ./run.sh 2                  # Modify only (needs decompiled)
#   ./run.sh 3                  # Rebuild & sign only
#   ./run.sh 4                  # Install & verify only
# ────────────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

mkdir -p "${APK_DIR}" "${OUTPUT_DIR}"

# Determine APK path from argument or default
APK_PATH="${2:-${DEFAULT_APK}}"

show_banner() {
    echo ""
    echo "  ╔══════════════════════════════════════════╗"
    echo "  ║        APKMod Tool  v1.0                 ║"
    echo "  ║   APK 解包 → 修改 → 重打包 → 验证        ║"
    echo "  ╚══════════════════════════════════════════╝"
    echo ""
}

show_menu() {
    echo "  Target APK: ${APK_PATH}"
    echo ""
    echo "  ┌─────────────────────────────────────────────┐"
    echo "  │  [1]  解包 (apktool decode)                 │"
    echo "  │  [2]  修改 (modify smali/resources)         │"
    echo "  │  [3]  重打包+签名 (rebuild & sign)          │"
    echo "  │  [4]  安装并验证 (install & verify)         │"
    echo "  │  [5]  全部执行 (full pipeline)              │"
    echo "  │  [q]  退出                                  │"
    echo "  └─────────────────────────────────────────────┘"
    echo ""
}

run_all() {
    echo "══════════════════════════════════════════════════"
    info "Running full modification pipeline..."
    echo "══════════════════════════════════════════════════"
    echo ""

    bash "${SCRIPT_DIR}/scripts/01_decompile.sh" "${APK_PATH}"
    [ $? -ne 0 ] && { error "Decompile failed, aborting"; exit 1; }
    echo ""

    bash "${SCRIPT_DIR}/scripts/02_modify.sh"
    [ $? -ne 0 ] && { error "Modify failed, aborting"; exit 1; }
    echo ""

    bash "${SCRIPT_DIR}/scripts/03_rebuild.sh"
    [ $? -ne 0 ] && { error "Rebuild failed, aborting"; exit 1; }
    echo ""

    bash "${SCRIPT_DIR}/scripts/04_verify.sh"

    echo ""
    ok "Pipeline complete!"
    echo "  Final APK: ${OUTPUT_DIR}/app-modified-aligned.apk"
}

# ── Command-line mode ────────────────────────────────────────────────
if [ $# -ge 1 ]; then
    case "$1" in
        all|5)   run_all ;;
        1)       bash "${SCRIPT_DIR}/scripts/01_decompile.sh" "${APK_PATH}" ;;
        2)       bash "${SCRIPT_DIR}/scripts/02_modify.sh" ;;
        3)       bash "${SCRIPT_DIR}/scripts/03_rebuild.sh" ;;
        4)       bash "${SCRIPT_DIR}/scripts/04_verify.sh" ;;
        *)       echo "Usage: $0 {all|1|2|3|4} [apk_path]"; exit 1 ;;
    esac
    exit 0
fi

# ── Interactive menu mode ────────────────────────────────────────────
while true; do
    show_banner
    show_menu
    read -p "  选择操作 [1-5/q]: " choice

    case "$choice" in
        1) bash "${SCRIPT_DIR}/scripts/01_decompile.sh" "${APK_PATH}" ;;
        2) bash "${SCRIPT_DIR}/scripts/02_modify.sh" ;;
        3) bash "${SCRIPT_DIR}/scripts/03_rebuild.sh" ;;
        4) bash "${SCRIPT_DIR}/scripts/04_verify.sh" ;;
        5) run_all ;;
        q|Q) info "bye!"; exit 0 ;;
        *) warn "无效选项，请重新选择" ;;
    esac

    echo ""
    read -p "按回车继续..."
done
