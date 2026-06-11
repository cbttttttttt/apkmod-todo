#!/bin/bash
# ── apkmod-todo configuration ──────────────────────────────────────────
# Modify these paths according to your environment

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APK_DIR="${PROJECT_DIR}/apk"
DECOMPILE_DIR="${PROJECT_DIR}/apk_decompiled"
OUTPUT_DIR="${PROJECT_DIR}/output"
TEMPLATES_DIR="${PROJECT_DIR}/templates"

# Tool paths
APKTOOL_JAR="${APKTOOL_JAR:-C:/Users/dell/AppData/Local/Temp/apktool.jar}"
# Auto-detect apksigner (handle .bat extension on Windows)
if [ -z "${APKSIGNER}" ]; then
    for apks in \
        "D:/soft/Android-sdk/build-tools/34.0.0/apksigner.bat" \
        "D:/soft/Android-sdk/build-tools/34.0.0/apksigner" \
        "/c/Users/dell/AppData/Local/Android/Sdk/build-tools/34.0.0/apksigner.bat" \
        "$(find /d/soft/Android-sdk/build-tools -name 'apksigner*' 2>/dev/null | head -1)"; do
        [ -f "${apks}" ] && { APKSIGNER="${apks}"; break; }
    done
fi
APKSIGNER="${APKSIGNER:-D:/soft/Android-sdk/build-tools/34.0.0/apksigner.bat}"
ZIPALIGN="${ZIPALIGN:-D:/soft/Android-sdk/build-tools/34.0.0/zipalign}"
ADB="${ADB:-D:/soft/Android-sdk/platform-tools/adb}"
JAVA="java"

# Signing config (debug keystore is auto-created if missing)
KEYSTORE="${PROJECT_DIR}/signing/debug.keystore"
KEYSTORE_PASS="android"
KEY_ALIAS="androiddebugkey"
KEY_VALIDITY=36500

# Source APK
DEFAULT_APK="${APK_DIR}/app-debug.apk"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

info()  { echo -e "${CYAN}[INFO]${NC}  $*"; }
ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }
