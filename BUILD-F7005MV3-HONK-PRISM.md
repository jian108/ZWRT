# ZTE ZXHN F7005MV3 — Honk + Prism + BTF

This build configuration targets the existing ZWRT source tree and its in-tree F7005MV3 device profile.

## Selected components

- Target: ZTE SoCs → ZX279133 based boards → ZTE ZXHN F7005MV3 (`zte_f7005mv3`)
- Honk core: `honk`
- LuCI / Doona UI: `luci-app-honk` (Doona UI assets are packaged by this package; no separate Doona package is selected)
- GeoIP / Geosite: `v2ray-geoip`, `v2ray-geosite`
- Prism: in-tree `luci-app-prism`
- Prism NPU bridge: `kmod-npu-tun`
- Kernel BTF: `CONFIG_KERNEL_DEBUG_INFO=y`, `CONFIG_KERNEL_DEBUG_INFO_BTF=y`, `CONFIG_KERNEL_DEBUG_INFO_REDUCED=n`

## Run the build

1. Open the repository Actions tab.
2. Select **Build ZXHN F7005MV3 — Honk + Prism + BTF**.
3. Click **Run workflow** on branch `feature/f7005mv3-honk-prism-btf`.
4. On success, download artifact `ZXHN-F7005MV3-Honk-Prism-BTF`.
5. On failure, download `ZXHN-F7005MV3-build-diagnostics` and inspect `build.log`, `final.config` and feed configuration.

The script validates that the feed packages and target selections survive `make defconfig`. The workflow then checks the built kernel config for BTF and checks that the expected firmware and package files exist.

## Safety

This change only adds build configuration. It does not modify U-Boot, flash partitions, NAND/UBI layout or upgrade scripts. Do not flash an image merely because compilation succeeded. First verify the current device partition map and the exact generated image format, preserve the original bootloader/environment and optical/PON calibration data, and establish a recovery path. Never use `sysupgrade -F`, raw `mtd write` or `ubiformat` as trial-and-error commands.
