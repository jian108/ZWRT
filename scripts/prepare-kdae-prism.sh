#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PROFILE="CONFIG_TARGET_zte_zx279133_DEVICE_zte_f7005mv3=y"
KERNEL_CONFIG="target/linux/zte/zx279133/config-7.3"

[[ -f "$KERNEL_CONFIG" ]] || { echo "Missing $KERNEL_CONFIG"; exit 1; }
grep -q '^define Device/zte_f7005mv3' target/linux/zte/image/pon-onus.mk
[[ -f package/fxfall/luci-app-prism/Makefile ]]
[[ -f package/fxfall/kdae/Makefile ]]
[[ -s dl/kdae ]] || { echo "Missing prebuilt ARM64 KDAE binary at dl/kdae"; exit 1; }

cp config-kdae-prism.seed .config
make defconfig

grep -q "^$PROFILE$" .config
grep -q '^CONFIG_PACKAGE_kdae=y$' .config
grep -q '^CONFIG_PACKAGE_luci-app-prism=y$' .config
grep -q '^CONFIG_KERNEL_DEBUG_INFO_BTF=y$' .config
grep -q '^CONFIG_KERNEL_DEBUG_INFO_REDUCED is not set$' .config || grep -q '^# CONFIG_KERNEL_DEBUG_INFO_REDUCED is not set$' .config

echo "KDAE + Prism F7005MV3 config validated."
