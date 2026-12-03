#!/usr/bin/env bash
set -euo pipefail

[[ -f config.seed ]] || { echo "config.seed missing" >&2; exit 1; }
[[ -f package/fxfall/luci-app-prism/Makefile ]] || {
  echo "This does not look like the expected ZWRT source tree" >&2; exit 1;
}
[[ -f target/linux/zte/image/pon-onus.mk ]] || {
  echo "F7005MV3 device profile definition not found" >&2; exit 1;
}

# Official daeuniverse OpenWrt feed: dae + LuCI app + virtual BTF provider.
grep -qE '^src-git daeuniverse ' feeds.conf.default ||
  echo 'src-git daeuniverse https://github.com/daeuniverse/openwrt-packages.git' >> feeds.conf.default

./scripts/feeds update daeuniverse

# The dae package embeds CO-RE eBPF objects from the upstream dae source
# submodule. Feeds update does not guarantee recursive submodule checkout.
if [[ -f feeds/daeuniverse/.gitmodules ]]; then
  git -C feeds/daeuniverse submodule update --init --recursive
fi

./scripts/feeds install -p daeuniverse dae luci-app-dae luci-lib-daeuniverse vmlinux-btf-builtin

# Geo databases are provided by the ZWRT packages feed; fail early if absent.
./scripts/feeds install v2ray-geoip v2ray-geosite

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
require_y CONFIG_PACKAGE_dae
require_y CONFIG_PACKAGE_luci-app-dae
require_y CONFIG_PACKAGE_luci-lib-daeuniverse
require_y CONFIG_PACKAGE_vmlinux-btf-builtin
require_y CONFIG_PACKAGE_v2ray-geoip
require_y CONFIG_PACKAGE_v2ray-geosite
require_y CONFIG_PACKAGE_luci-app-prism
require_y CONFIG_PACKAGE_kmod-npu-tun
require_y CONFIG_KERNEL_DEBUG_INFO
require_y CONFIG_KERNEL_DEBUG_INFO_BTF
require_n CONFIG_KERNEL_DEBUG_INFO_REDUCED

echo "Resolved configuration validated for ZXHN F7005MV3 + upstream dae + Prism + built-in BTF."
