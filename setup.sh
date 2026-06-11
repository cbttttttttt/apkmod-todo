#!/bin/bash
# ── setup.sh ────────────────────────────────────────────────────────────
# Auto-detect tool paths and configure config.sh
# Also copies the latest APK from the build output
# ────────────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/config.sh"

echo "APKMod Tool — Environment Setup"
echo "═══════════════════════════════════════"

# ── Detect apktool ───────────────────────────────────────────────────
APKTOOL=""
for loc in \
    "/c/Users/dell/AppData/Local/Temp/apktool.jar" \
    "$(which apktool 2>/dev/null)" \
    "/usr/local/bin/apktool.jar" \
    "$(find /c/Users -name 'apktool*.jar' -maxdepth 5 2>/dev/null | head -1)"; do
    if [ -n "${loc}" ] && [ -f "${loc}" ]; then
        APKTOOL="${loc}"
        break
    fi
done

# ── Detect Android SDK ───────────────────────────────────────────────
SDK_DIR=""
for loc in \
    "D:/soft/Android-sdk" \
    "/c/Users/dell/AppData/Local/Android/Sdk" \
    "$ANDROID_HOME" \
    "$ANDROID_SDK_ROOT"; do
    if [ -n "${loc}" ] && [ -d "${loc}" ]; then
        SDK_DIR="${loc}"
        break
    fi
done

# ── Detect build tools ───────────────────────────────────────────────
if [ -n "${SDK_DIR}" ]; then
    BT=$(ls -d "${SDK_DIR}/build-tools/"* 2>/dev/null | sort -V | tail -1)
    if [ -z "${BT}" ]; then
        BT=$(ls -d "${SDK_DIR}/build-tools/"* 2>/dev/null | sort -V | tail -1)
    fi
fi

# ── Print detected paths ─────────────────────────────────────────────
echo ""
echo "Detected tools:"
echo "  Java:       $(java -version 2>&1 | head -1)"
echo "  apktool:    ${APKTOOL:-NOT FOUND}"
echo "  Android SDK:${SDK_DIR:-NOT FOUND}"
echo "  Build-tools:${BT:-NOT FOUND}"
echo ""

if [ -z "${APKTOOL}" ] || [ -z "${BT}" ]; then
    echo "[!] Some tools not found. Please install:"
    echo "  - apktool: https://apktool.org/docs/install"
    exit 1
fi

echo "Setup complete! Edit config.sh if needed for custom paths."
