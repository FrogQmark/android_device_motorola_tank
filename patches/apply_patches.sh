#!/usr/bin/env bash
# Applies ROM-side and pending vendor/kernel patches for Motorola Edge 50 (tank)
# Usage: bash device/motorola/tank/patches/apply_patches.sh [ROM_ROOT]
set -euo pipefail

ROOT="${1:-$(pwd)}"
PATCH_DIR="$(cd "$(dirname "$0")" && pwd)"

apply_one() {
    local rel="$1"
    local patch="$2"
    if [ ! -d "$ROOT/$rel" ]; then
        echo "[SKIP] $rel (missing)"
        return
    fi
    if git -C "$ROOT/$rel" apply --reverse --check "$patch" >/dev/null 2>&1; then
        echo "[OK]   $rel (already applied)"
    elif git -C "$ROOT/$rel" apply --check "$patch" >/dev/null 2>&1; then
        git -C "$ROOT/$rel" apply "$patch"
        echo "[DONE] $rel"
    else
        echo "[FAIL] $rel (conflict - check manually)"
        exit 1
    fi
}

apply_one "packages/modules/Connectivity"      "$PATCH_DIR/packages_modules_Connectivity.patch"
apply_one "system/netd"                        "$PATCH_DIR/system_netd.patch"
apply_one "frameworks/native"                  "$PATCH_DIR/frameworks_native.patch"
apply_one "frameworks/base"                    "$PATCH_DIR/frameworks_base.patch"
apply_one "hardware/qcom-caf/sm8450/display"   "$PATCH_DIR/hardware_qcom-caf_sm8450_display.patch"
apply_one "hardware/qcom-caf/sm8450/audio/pal" "$PATCH_DIR/hardware_qcom-caf_sm8450_audio_pal.patch"
apply_one "hardware/qcom-caf/sm8450/audio/primary-hal" "$PATCH_DIR/hardware_qcom-caf_sm8450_audio_primary-hal.patch"
apply_one "vendor/motorola/sm7450-common"      "$PATCH_DIR/vendor_motorola_sm7450-common.patch"
apply_one "kernel/motorola/sm7450"             "$PATCH_DIR/kernel_motorola_sm7450.patch"
apply_one "kernel/motorola/sm7450-modules"     "$PATCH_DIR/kernel_motorola_sm7450-modules.patch"
