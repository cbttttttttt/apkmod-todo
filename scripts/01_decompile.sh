#!/bin/bash
# ── 01_decompile.sh ────────────────────────────────────────────────────
# Decompile APK using apktool
#
# Usage: ./01_decompile.sh [path/to/app.apk]
#   If no APK path given, uses apk/app-debug.apk
# ────────────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../config.sh"

APK_PATH="${1:-${APK_DIR}/app-debug.apk}"

echo "══════════════════════════════════════════════════"
info "Step 1: Decompile APK"
echo "══════════════════════════════════════════════════"

# Check APK exists
if [ ! -f "${APK_PATH}" ]; then
    error "APK not found at: ${APK_PATH}"
    info "Please copy your APK to ${APK_DIR}/ or specify path as argument"
    exit 1
fi

info "APK: ${APK_PATH}"
info "Output: ${DECOMPILE_DIR}"

# Clean previous decompile
if [ -d "${DECOMPILE_DIR}" ]; then
    warn "Removing previous decompile output..."
    rm -rf "${DECOMPILE_DIR}"
fi

# Run apktool decode
info "Running apktool decode..."
${JAVA} -jar "${APKTOOL_JAR}" d \
    -f \
    -o "${DECOMPILE_DIR}" \
    "${APK_PATH}" 2>&1

if [ $? -ne 0 ]; then
    error "apktool decode failed!"
    exit 1
fi

ok "APK decompiled successfully!"
info "Decompile directory: ${DECOMPILE_DIR}"
info "  - AndroidManifest.xml: ${DECOMPILE_DIR}/AndroidManifest.xml"
info "  - Smali code:         ${DECOMPILE_DIR}/smali*/com/example/todo_app/"
info "  - Resources:          ${DECOMPILE_DIR}/res/"

# Show summary
echo ""
echo "📦  Decompile Summary:"
echo "   APK:         $(basename ${APK_PATH})"
echo "   Package:     $(grep 'package=' "${DECOMPILE_DIR}/AndroidManifest.xml" | head -1 | sed 's/.*package="\([^"]*\)".*/\1/')"
echo "   Smali files: $(find ${DECOMPILE_DIR} -name '*.smali' | wc -l)"
echo "   Resources:   $(find ${DECOMPILE_DIR}/res -type f | wc -l)"
