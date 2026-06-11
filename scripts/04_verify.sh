#!/bin/bash
# ── 04_verify.sh ───────────────────────────────────────────────────────
# Install modified APK and verify modifications
#
# Verification checks:
#   1. Install APK on device/emulator
#   2. Verify package name
#   3. Verify modified app_name (version display)
#   4. Launch the app
#   5. Check for modification markers in smali
# ────────────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../config.sh"

echo "══════════════════════════════════════════════════"
info "Step 4: Install & Verify Modified APK"
echo "══════════════════════════════════════════════════"

ALIGNED_APK="${OUTPUT_DIR}/app-modified-aligned.apk"
SIGNED_APK="${OUTPUT_DIR}/app-modified.apk"

# Pick the best available APK
if [ -f "${ALIGNED_APK}" ]; then
    INSTALL_APK="${ALIGNED_APK}"
elif [ -f "${SIGNED_APK}" ]; then
    INSTALL_APK="${SIGNED_APK}"
else
    error "No modified APK found! Run 03_rebuild.sh first."
    exit 1
fi

info "Using APK: ${INSTALL_APK}"

# ── Check 1: Static verification of modifications ────────────────────
echo ""
info "[Check 1/5] Static verification of modifications..."
VERIFY_PASS=0
VERIFY_FAIL=0

# Check app_name in strings.xml
if grep -q "app_name.*TODO_APP(MODIFIED)" "${DECOMPILE_DIR}/res/values/strings.xml" 2>/dev/null; then
    ok "  ✓ app_name modified to 'TODO_APP(MODIFIED)'"
    VERIFY_PASS=$((VERIFY_PASS + 1))
else
    warn "  ✗ app_name modification not found"
    VERIFY_FAIL=$((VERIFY_FAIL + 1))
fi

# Check ADD button text
ADD_SMALI="${DECOMPILE_DIR}/smali_classes4/com/example/todo_app/ComposableSingletons\$TodoListKt\$lambda-1\$1.smali"
if grep -q '"ADD+"' "${ADD_SMALI}" 2>/dev/null; then
    ok "  ✓ ADD button text changed to 'ADD+'"
    VERIFY_PASS=$((VERIFY_PASS + 1))
else
    warn "  ✗ ADD button modification not found"
    VERIFY_FAIL=$((VERIFY_FAIL + 1))
fi

# Check versionName
if grep -q "versionName: 1.0-modified" "${DECOMPILE_DIR}/apktool.yml" 2>/dev/null; then
    ok "  ✓ versionName changed to '1.0-modified'"
    VERIFY_PASS=$((VERIFY_PASS + 1))
else
    warn "  ✗ versionName modification not found"
    VERIFY_FAIL=$((VERIFY_FAIL + 1))
fi

# Check APK signature verification
echo ""
info "[Check 2/5] APK signature verification..."
SIG_CHECK=$("${APKSIGNER}" verify "${INSTALL_APK}" 2>&1)
if [ $? -eq 0 ]; then
    ok "  ✓ APK signature is valid"
    VERIFY_PASS=$((VERIFY_PASS + 1))
else
    warn "  ✗ APK signature issue: ${SIG_CHECK}"
    VERIFY_FAIL=$((VERIFY_FAIL + 1))
fi

# ── Check 3: Device connectivity and install ──────────────────────────
echo ""
info "[Check 3/5] Checking device..."
DEVICE=$("${ADB}" devices | grep -v "List" | grep "device$" | head -1)
if [ -z "${DEVICE}" ]; then
    warn "  ✗ No device/emulator connected"
    warn "  SKIP: Device-dependent checks"
    VERIFY_FAIL=$((VERIFY_FAIL + 1))
else
    DEVICE_NAME=$(echo "${DEVICE}" | awk '{print $1}')
    ok "  ✓ Device connected: ${DEVICE_NAME}"

    # Install APK
    echo ""
    info "[Check 4/5] Installing modified APK..."
    "${ADB}" install -r "${INSTALL_APK}" 2>&1
    if [ $? -eq 0 ]; then
        ok "  ✓ APK installed successfully!"
        VERIFY_PASS=$((VERIFY_PASS + 1))
    else
        warn "  ✗ APK installation failed (may need uninstall first)"
        warn "  Trying with uninstall..."
        "${ADB}" uninstall com.example.todo_app 2>/dev/null
        "${ADB}" install "${INSTALL_APK}" 2>&1
        if [ $? -eq 0 ]; then
            ok "  ✓ APK installed after uninstall!"
            VERIFY_PASS=$((VERIFY_PASS + 1))
        else
            warn "  ✗ Installation still failed"
            VERIFY_FAIL=$((VERIFY_FAIL + 1))
        fi
    fi

    # Launch app
    echo ""
    info "[Check 5/5] Launching app..."
    "${ADB}" shell am start -n "com.example.todo_app/.MainActivity" 2>&1
    if [ $? -eq 0 ]; then
        ok "  ✓ App launched! Check the device/emulator."
        VERIFY_PASS=$((VERIFY_PASS + 1))
    else
        warn "  ✗ App launch failed"
        VERIFY_FAIL=$((VERIFY_FAIL + 1))
    fi
fi

# ── Summary ──────────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════"
echo "  Verification Summary"
echo "══════════════════════════════════════════════════"
echo "  Passed: ${VERIFY_PASS}"
echo "  Failed: ${VERIFY_FAIL}"
echo ""

if [ ${VERIFY_FAIL} -eq 0 ]; then
    ok "All checks passed! ✓"
else
    warn "${VERIFY_FAIL} check(s) failed — review above"
fi
