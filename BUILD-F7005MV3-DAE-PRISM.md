# ZXHN F7005MV3 — upstream dae + Prism

This branch builds the ZTE ZXHN F7005MV3 image from ZWRT with:

- upstream `dae` from `daeuniverse/openwrt-packages`
- `luci-app-dae` and `luci-lib-daeuniverse`
- existing ZWRT `luci-app-prism` and ZTE `kmod-npu-tun`
- kernel BTF compiled into this exact ZTE kernel

## Why BTF is built into the kernel

The dae package uses CO-RE eBPF and depends on `vmlinux-btf`. The published daeuniverse BTF kmods matrix does not list the ZTE `zte/zx279133` target. Do not install a BTF blob built for another target merely because both systems are AArch64. This build enables `CONFIG_DEBUG_INFO_BTF=y` in the F7005MV3 kernel and includes `vmlinux-btf-builtin` only as the virtual package provider required by dae's package dependency. The provider package itself does not generate BTF.

## Run the build

1. Open the repository's Actions tab.
2. Select **Build ZXHN F7005MV3 — dae + Prism + BTF**.
3. Choose **Run workflow** on branch `feature/f7005mv3-dae-prism-btf`.
4. Wait for the build job to finish.
5. Download artifact **ZXHN-F7005MV3-dae-Prism-BTF**.

The workflow also runs on pushes to this branch when one of the build configuration files changes.

## Runtime notes

- dae and Prism are separate applications. Prism's existing core controls are Mihomo-specific; this build does not make Prism manage dae.
- Do not enable both transparent-proxy datapaths at the same time. Stop one service before starting the other.
- dae starts disabled by default. Review `/etc/dae/config.dae` and the LAN/WAN interface names before enabling it.
- A successful CI build is not proof that the image is safe to flash on every F7005MV3 variant. Check the current partition map and recovery path before upgrading.

## Expected outputs

- F7005MV3 `sysupgrade.bin` image under `bin/targets/zte/zx279133/`
- dae, LuCI dae, shared LuCI library, BTF provider and Prism packages
- final build configuration and logs for diagnosis
