#!/bin/bash
# ── 03_rebuild.sh ──────────────────────────────────────────────────────
# Rebuild, sign, and align the modified APK
#
# Steps:
#   1. apktool build - recompile smali/resources into APK
#   2. Create debug keystore (if not exists)
#   3. Sign APK with apksigner
#   4. Zipalign the signed APK
# ────────────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../config.sh"

echo "══════════════════════════════════════════════════"
info "Step 3: Rebuild & Sign APK"
echo "══════════════════════════════════════════════════"

if [ ! -d "${DECOMPILE_DIR}" ]; then
    error "Decompile directory not found!"
    info "Run 01_decompile.sh first!"
    exit 1
fi

mkdir -p "${OUTPUT_DIR}"

UNSIGNED_APK="${OUTPUT_DIR}/app-unsigned.apk"
SIGNED_APK="${OUTPUT_DIR}/app-modified.apk"
ALIGNED_APK="${OUTPUT_DIR}/app-modified-aligned.apk"

# ── Step 3a: Rebuild with apktool ────────────────────────────────────
echo ""
info "[3a/4] Rebuilding APK with apktool..."
${JAVA} -jar "${APKTOOL_JAR}" b \
    "${DECOMPILE_DIR}" \
    -o "${UNSIGNED_APK}" 2>&1

if [ $? -ne 0 ] || [ ! -f "${UNSIGNED_APK}" ]; then
    error "apktool rebuild failed!"
    exit 1
fi

UNSIGNED_SIZE=$(du -h "${UNSIGNED_APK}" | cut -f1)
ok "APK rebuilt successfully! (${UNSIGNED_SIZE})"

# ── Step 3b: Create debug keystore (if needed) ───────────────────────
echo ""
info "[3b/4] Setting up keystore..."
KEYSTORE_DIR="$(dirname "${KEYSTORE}")"
mkdir -p "${KEYSTORE_DIR}"

if [ ! -f "${KEYSTORE}" ]; then
    info "Creating debug keystore..."
    keytool -genkey -v \
        -keystore "${KEYSTORE}" \
        -alias "${KEY_ALIAS}" \
        -storepass "${KEYSTORE_PASS}" \
        -keypass "${KEYSTORE_PASS}" \
        -keyalg RSA \
        -keysize 2048 \
        -validity "${KEY_VALIDITY}" \
        -dname "CN=Android Debug, O=Android, C=US" 2>&1
    ok "Debug keystore created at: ${KEYSTORE}"
else
    ok "Using existing keystore: ${KEYSTORE}"
fi

# ── Step 3c: Sign APK with apksigner ────────────────────────────────
echo ""
info "[3c/4] Signing APK..."
# Use apksigner for proper APK signing (supports APK signature scheme v2/v3)
"${APKSIGNER}" sign \
    --ks "${KEYSTORE}" \
    --ks-pass "pass:${KEYSTORE_PASS}" \
    --ks-key-alias "${KEY_ALIAS}" \
    --v2-signing-enabled true \
    --v3-signing-enabled true \
    --out "${SIGNED_APK}" \
    "${UNSIGNED_APK}" 2>&1

if [ $? -ne 0 ] || [ ! -f "${SIGNED_APK}" ]; then
    error "APK signing failed!"
    # Try jarsigner as fallback
    warn "Trying jarsigner fallback..."
    jarsigner \
        -keystore "${KEYSTORE}" \
        -storepass "${KEYSTORE_PASS}" \
        -keypass "${KEYSTORE_PASS}" \
        -sigalg SHA256withRSA \
        -digestalg SHA-256 \
        "${UNSIGNED_APK}" \
        "${KEY_ALIAS}" 2>&1

    if [ $? -ne 0 ]; then
        error "jarsigner also failed!"
        exit 1
    fi
    cp "${UNSIGNED_APK}" "${SIGNED_APK}"
    ok "APK signed with jarsigner (fallback)"
else
    ok "APK signed with apksigner!"
fi

# Verify APK signature
echo ""
info "Verifying APK signature..."
"${APKSIGNER}" verify --print-certs "${SIGNED_APK}" 2>&1
if [ $? -eq 0 ]; then
    ok "APK signature verified!"
else
    warn "Signature verification issue (may still work)"
fi

# ── Step 3d: Zipalign ───────────────────────────────────────────────
echo ""
info "[3d/4] Aligning APK (zipalign)..."
"${ZIPALIGN}" -v -p -f 4 "${SIGNED_APK}" "${ALIGNED_APK}" 2>&1

if [ $? -eq 0 ] && [ -f "${ALIGNED_APK}" ]; then
    ok "APK aligned successfully!"
    FINAL_APK="${ALIGNED_APK}"
else
    warn "Zipalign failed, using signed APK directly"
    FINAL_APK="${SIGNED_APK}"
fi

FINAL_SIZE=$(du -h "${FINAL_APK}" | cut -f1)
echo ""
echo "══════════════════════════════════════════════════"
ok "Rebuild complete!"
echo "══════════════════════════════════════════════════"
echo ""
echo "📦  Output:"
echo "   Final APK: ${FINAL_APK}"
echo "   Size:      ${FINAL_SIZE}"
echo ""
echo "   To install on device:"
echo "   ${ADB} install -r \"${FINAL_APK}\""
