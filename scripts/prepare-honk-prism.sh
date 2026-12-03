#!/usr/bin/env bash
set -euo pipefail

[[ -f config.seed ]] || { echo "config.seed missing" >&2; exit 1; }
[[ -f package/fxfall/luci-app-prism/Makefile ]] || {
  echo "This does not look like the expected ZWRT source tree" >&2
  exit 1
}
[[ -f target/linux/zte/image/pon-onus.mk ]] || {
  echo "F7005MV3 device profile definition not found" >&2
  exit 1
}

# Add the external package feeds idempotently.
grep -qE '^src-git honk ' feeds.conf.default ||
  echo 'src-git honk https://github.com/kenzok8/openwrt-honk' >> feeds.conf.default
grep -qE '^src-git small ' feeds.conf.default ||
  echo 'src-git small https://github.com/kenzok8/small' >> feeds.conf.default

./scripts/feeds update honk
./scripts/feeds update small
./scripts/feeds install -p honk honk luci-app-honk
./scripts/feeds install -p small v2ray-geoip v2ray-geosite

cp config.seed .config
make defconfig

require_y() {
  local key="$1"
  grep -qx "${key}=y" .config || {
    echo "ERROR: ${key} was not enabled after make defconfig" >&2
    exit 1
  }
}
require_n() {
  local key="$1"
  grep -qx "${key}=n" .config || {
    echo "ERROR: ${key} is not disabled after make defconfig" >&2
    exit 1
  }
}

require_y CONFIG_TARGET_zte
require_y CONFIG_TARGET_zte_zx279133
require_y CONFIG_TARGET_zte_zx279133_DEVICE_zte_f7005mv3
require_y CONFIG_PACKAGE_honk
require_y CONFIG_PACKAGE_luci-app-honk
require_y CONFIG_PACKAGE_v2ray-geoip
require_y CONFIG_PACKAGE_v2ray-geosite
require_y CONFIG_PACKAGE_luci-app-prism
require_y CONFIG_PACKAGE_kmod-npu-tun
require_y CONFIG_KERNEL_DEBUG_INFO
require_y CONFIG_KERNEL_DEBUG_INFO_BTF
require_n CONFIG_KERNEL_DEBUG_INFO_REDUCED

echo "Resolved configuration validated for ZXHN F7005MV3 + Honk + Prism + BTF."
