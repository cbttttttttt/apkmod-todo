#!/bin/bash
# ── 02_modify.sh ───────────────────────────────────────────────────────
# Modify decompiled APK code and resources
#
# Modifications performed:
#   1. Change app_name string resource (visible in launcher)
#   2. Change ADD button text in TodoList (UI modification)
#   3. Update versionName in apktool.yml (version tracking)
# ────────────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../config.sh"

echo "══════════════════════════════════════════════════"
info "Step 2: Modify APK Code & Resources"
echo "══════════════════════════════════════════════════"

if [ ! -d "${DECOMPILE_DIR}" ]; then
    error "Decompile directory not found at ${DECOMPILE_DIR}"
    info "Run 01_decompile.sh first!"
    exit 1
fi

MOD_COUNT=0

# ── Modification 1: Change app_name string ────────────────────────────
echo ""
info "[1/3] Modifying app name resource..."
STRINGS_XML="${DECOMPILE_DIR}/res/values/strings.xml"
if [ -f "${STRINGS_XML}" ]; then
    # Change app_name from TODO_APP to TODO_APP(MODIFIED)
    sed -i 's|<string name="app_name">TODO_APP</string>|<string name="app_name">TODO_APP(MODIFIED)</string>|' "${STRINGS_XML}"
    ok "Changed app_name to 'TODO_APP(MODIFIED)'"
    MOD_COUNT=$((MOD_COUNT + 1))
else
    warn "strings.xml not found, skipping app_name modification"
fi

# ── Modification 2: Change ADD button text ────────────────────────────
echo ""
info "[2/3] Modifying ADD button text in TodoList..."
ADD_SMALI="${DECOMPILE_DIR}/smali_classes4/com/example/todo_app/ComposableSingletons\$TodoListKt\$lambda-1\$1.smali"
if [ -f "${ADD_SMALI}" ]; then
    sed -i 's/const-string v3, "ADD"/const-string v3, "ADD+"/' "${ADD_SMALI}"
    ok "Changed ADD button text to 'ADD+'"
    MOD_COUNT=$((MOD_COUNT + 1))
else
    warn "TodoList button smali not found at: ${ADD_SMALI}"
    # Try to find alternative ADD string location
    FOUND=$(grep -rl '"ADD"' "${DECOMPILE_DIR}/smali_classes4/" 2>/dev/null | head -3)
    if [ -n "${FOUND}" ]; then
        for f in ${FOUND}; do
            sed -i 's/const-string [^,]\+, "ADD"/const-string v3, "ADD+"/' "${f}"
            ok "Patched ADD string in: $(echo ${f} | sed 's|.*/smali_classes[0-9]/||')"
            MOD_COUNT=$((MOD_COUNT + 1))
        done
    fi
fi

# ── Modification 3: Update versionName ────────────────────────────────
echo ""
info "[3/3] Updating version info..."
APKTOOL_YML="${DECOMPILE_DIR}/apktool.yml"
if [ -f "${APKTOOL_YML}" ]; then
    sed -i 's/versionName: 1.0/versionName: 1.0-modified/' "${APKTOOL_YML}"
    ok "Changed versionName to '1.0-modified'"
    MOD_COUNT=$((MOD_COUNT + 1))
else
    warn "apktool.yml not found"
fi

echo ""
echo "══════════════════════════════════════════════════"
ok "All modifications completed! (${MOD_COUNT} changes applied)"
echo "══════════════════════════════════════════════════"
echo ""
echo "📝  Modifications applied:"
echo "   1. App name:  TODO_APP → TODO_APP(MODIFIED)"
echo "   2. Button:    ADD      → ADD+"
echo "   3. Version:   1.0      → 1.0-modified"
