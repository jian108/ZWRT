# ZXHN F7005MV3 — KDAE + Prism build

This branch adds an independent KDAE package while retaining the existing Prism LuCI package.

## Target
- Repository: jian108/ZWRT
- Target: zte / zx279133
- Profile: zte_f7005mv3
- Architecture: ARM64
- Kernel: ZWRT target Linux 7.3.x
- Core source: itoywh/kdae, pinned to commit `1cacceb59bece3b62f7b351db2466ec335beabe4`

## Runtime design
- KDAE is installed as `/usr/bin/kdae`, with its own UCI config `/etc/config/dae`, runtime config `/etc/dae/config.dae`, and procd service `/etc/init.d/dae`.
- KDAE is disabled by default. Configure `/etc/dae/config.dae` before enabling it.
- Prism and its LuCI app remain independent and continue to manage Mihomo. Do not enable Prism transparent interception and KDAE LAN/WAN interception at the same time; they can conflict over routing, marks, nftables and traffic-control hooks.
- This package does not claim that Prism manages KDAE. Prism's existing Mihomo control model is unchanged.
- The KDAE upstream repository does not provide a LuCI app in this build. KDAE is controlled through UCI/procd and its config file.

## Kernel requirements
KDAE's upstream quick-start guide lists BPF, BPF_SYSCALL, BPF_JIT, CGROUPS, KPROBES, NET_INGRESS, NET_EGRESS, NET_SCH_INGRESS, NET_CLS_BPF, NET_CLS_ACT, BPF_STREAM_PARSER, DEBUG_INFO, DEBUG_INFO_BTF, KPROBE_EVENTS and BPF_EVENTS. The ZWRT 7.3 target fragment already contains these except BTF; this branch enables `CONFIG_DEBUG_INFO_BTF=y` and keeps reduced debug info disabled.

## Run the workflow
GitHub → Actions → **Build ZXHN F7005MV3 — KDAE + Prism + BTF** → Run workflow.

Artifacts include the sysupgrade image, packages and kernel diagnostics. A successful CI build is not proof that the image is safe for every device variant. Check the image metadata and current partition map before flashing.

## First boot checks
```sh
uname -r
ls -l /sys/kernel/btf/vmlinux
grep -E 'CONFIG_(BPF|BPF_SYSCALL|BPF_JIT|CGROUPS|CGROUP_BPF|KPROBES|KPROBE_EVENTS|BPF_EVENTS|NET_INGRESS|NET_EGRESS|NET_SCH_INGRESS|NET_CLS_BPF|NET_CLS_ACT|BPF_STREAM_PARSER|DEBUG_INFO_BTF)=' /proc/config.gz 2>/dev/null || true
opkg list-installed 2>/dev/null | grep -E 'kdae|prism|sched-bpf|sched-core|veth'
```

Enable KDAE only after editing its config:
```sh
vi /etc/dae/config.dae
uci set dae.config.enabled='1'
uci commit dae
/etc/init.d/dae enable
/etc/init.d/dae start
logread -e dae
```
