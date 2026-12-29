# Cudy TR3000 512MB 硬改版 · OpenWrt 官方精简版 v25.12.7 编译说明

## 一、保留内容（仅这些）

| 类别 | 包 |
|---|---|
| 系统基础 | OpenWrt 官方 v25.12.7（`CONFIG_USE_APK=y`）、`luci` 基础组件（含 `luci-app-firewall`、`luci-app-package-manager` 等 luci 默认项）、`wpad-basic-mbedtls`、`dnsmasq`（默认）、`dropbear` |
| 中文翻译 | `CONFIG_LUCI_LANG_zh_Hans=y`：自动带入 `luci-i18n-base-zh-cn`、`luci-i18n-firewall-zh-cn`、`luci-i18n-package-manager-zh-cn`、`luci-i18n-ttyd-zh-cn`、`luci-i18n-argon-config-zh-cn` |
| Argon 主题 | `luci-theme-argon` v3.2.3（+ 内置配置页 `luci-i18n-argon-config-zh-cn`，设置入口：系统 → Argon 主题设置） |
| USB 5G 网卡驱动 | `kmod-usb3`、`kmod-usb-net-cdc-ether`、`kmod-usb-net-rndis`、`kmod-usb-net-ipheth`、`kmod-usb-net-cdc-ncm`、`kmod-usb-net-cdc-mbim`、`kmod-usb-net-qmi-wwan`、`kmod-usb-net-huawei-cdc-ncm`、`kmod-usb-serial-option`、`kmod-usb-serial-wwan`、`kmod-usb-wdm`、`uqmi`、`umbim`、`usb-modeswitch`、`comgt`、`comgt-ncm`、`luci-proto-qmi`、`luci-proto-mbim`、`luci-proto-ncm` |
| 终端 | `ttyd` + `luci-app-ttyd`（LuCI 菜单：系统 → 终端） |
| 默认设置 | uci-defaults 写入：时区 `Asia/Shanghai`、NTP 阿里云、LuCI 默认 `zh_cn`、默认主题 Argon |
| Honk 透明代理 | `honk` + `luci-app-honk`（内置 Doona Web 界面）+ 依赖 `v2ray-geoip`、`v2ray-geosite`、`kmod-sched-core`、`kmod-sched-bpf`、`kmod-veth`、`kmod-nft-queue`、`ip-full`、`sqlite3-cli`、`coreutils-stat`、`ucode-mod-socket` 等 |
| 内核 BTF（vmlinux-btf） | `CONFIG_KERNEL_DEBUG_INFO_BTF=y`、`CONFIG_KERNEL_DEBUG_INFO_BTF_MODULES=y`、`CONFIG_KERNEL_MODULE_ALLOW_BTF_MISMATCH=y`、`# CONFIG_KERNEL_DEBUG_INFO_REDUCED is not set`，自动选中宿主 `pahole`（`CONFIG_DWARVES=y`） |

**已移除**：AdGuardHome、MosDNS、OpenClash、trafficctl、UPnP、attendedsysupgrade、bind-dig、htop、bash、ruby、tc、kmod-tproxy/tun/inet-diag、USB 存储/exFAT/NTFS3 等（如后续需要可再在 `full.config` 里加入）。

## 二、文件结构

| 路径 | 说明 |
|---|---|
| `.github/workflows/main.yml` / 根目录 `main.yml` | Actions 工作流（`REPO_URL=openwrt/openwrt`、`REPO_BRANCH=v25.12.7`） |
| `openwrt-mod/cudy-tr3000-512.mk` | 512MB 机型定义（`IMAGE_SIZE := 520000k`、`UBINIZE_OPTS := -E 5`、`SUPPORTED_DEVICES += R47`） |
| `openwrt-mod/mt7981b-cudy-tr3000-512mb-v1.dts` | 512MB 设备树（引用官方 `mt7981b-cudy-tr3000-v1.dtsi`，SPI NAND 校准 + NMBM） |
| `openwrt-mod/config/full.config` | 官方 v25.12.7 `make defconfig` 展开后的完整配置（830 项 `=y`，含内核 BTF 与 Honk 依赖） |
| `Actions-OpenWrt/diy-part1.sh` | 下载/拷贝 Argon v3.2.3 到 `package/extra/luci-theme-argon`；向 `feeds.conf.default` 追加 Honk feed（`kenzok8/openwrt-honk` 固定提交 `cc523f57`） |
| `Actions-OpenWrt/diy-part2.sh` | 写入 Argon 默认主题 + 北京时间/阿里 NTP/中文界面 uci-defaults |

无需上传 `extra-packages/`（`diy-part1.sh` 会自动下载 Argon 源码）。

## 三、本地校验记录

在官方 OpenWrt `v25.12.7` 干净源码上套用 512MB 补丁与 Argon 本地包后执行 `make defconfig`：

- exit 0，生成 **830 项 `=y`**；
- 内核 BTF：`CONFIG_KERNEL_DEBUG_INFO_BTF=y`、`CONFIG_KERNEL_DEBUG_INFO_BTF_MODULES=y`、`CONFIG_KERNEL_MODULE_ALLOW_BTF_MISMATCH=y`、`# CONFIG_KERNEL_DEBUG_INFO_REDUCED is not set`、`CONFIG_DWARVES=y`；
- Honk：`CONFIG_PACKAGE_honk=y`、`CONFIG_PACKAGE_luci-app-honk=y`、`v2ray-geoip/geosite`、`kmod-sched-core/sched-bpf/veth/nft-queue` 全部自动选中；预编译归档 `honk-core-...-aarch64.tar.gz` 与 `doona-...tar.gz` 已实际下载并通过 SHA256 校验；
- `CONFIG_TARGET_mediatek_filogic_DEVICE_cudy_tr3000-512mb-v1=y`；
- Argon、ttyd、中文翻译、USB 5G 驱动与协议包全部 `=y`；
- 已确认无 AdGuardHome / MosDNS / OpenClash / trafficctl / UPnP 等残留包；
- 完整编译由 Actions 实际执行验证。

## 四、GitHub 操作步骤

1. 新建空仓库（Public 最省 Actions 额度），上传 `openwrt-mod/`、`Actions-OpenWrt/`、`docs/`、`README.md`、`main.yml`。
2. `Add file → Create new file`，文件名输入 `.github/workflows/main.yml`，粘贴根目录 `main.yml` 内容并提交。
3. `Settings → Actions → General → Workflow permissions` 选 **Read and write permissions**。
4. `Actions → OpenWrt Builder Full (v25.12.7) → Run workflow`。
5. 成功后 Release 里下载 `openwrt-mediatek-filogic-cudy_tr3000-512mb-v1-squashfs-sysupgrade.bin`（另含 initramfs 与 kmod.tar.gz）。

## 五、刷机

1. 电脑接 LAN，访问 U-Boot `192.168.1.1`，布局选 **`maximum-490m`**。
2. 上传 `squashfs-sysupgrade.bin` 刷入，等待重启。
3. 进 `http://192.168.1.1` 设密码；默认已是中文 + Argon 主题。
4. 5G 模块插 USB 后，在 LuCI 网络 → 接口里添加 QMI/MBIM/NCM 协议接口（模组拨号所需工具已内置）。

> 仅限 512MB 硬改并刷了多分区 U-Boot 的机器，原装 128MB 严禁刷入。

## 六、vmlinux-btf（内核 BTF）说明与验证

OpenWrt 源码树里没有名为 `vmlinux-btf` 的普通软件包，`CONFIG_PACKAGE_vmlinux-btf=y` 不能编译（网上下的 `vmlinux-btf-*.apk` 是第三方针对固定官方内核生成的，换内核后不匹配）。正确做法是开启内核内置 BTF：

```ini
CONFIG_KERNEL_DEBUG_INFO=y
CONFIG_KERNEL_DEBUG_INFO_BTF=y
CONFIG_KERNEL_DEBUG_INFO_BTF_MODULES=y
CONFIG_KERNEL_MODULE_ALLOW_BTF_MISMATCH=y
# CONFIG_KERNEL_DEBUG_INFO_REDUCED is not set
```

开启 BTF 会自动 `select DWARVES`（宿主工具 `pahole`，构建时下载 `dwarves-1.31.tar.xz`），因此首次编译会多花一些时间，内核和模块体积也会增加。注意必须关闭 `CONFIG_KERNEL_DEBUG_INFO_REDUCED`，否则 `make defconfig` 会把 `CONFIG_KERNEL_DEBUG_INFO_BTF` 丢掉；工作流里已经加了这 5 项断言。

刷机后 SSH 验证：

```sh
# 应存在且非 0 字节（一般约 2–6 MB）
ls -lh /sys/kernel/btf/vmlinux

# 需要 bpftool 时（可选）
opkg update && opkg install bpftool
bpftool btf dump file /sys/kernel/btf/vmlinux format c | head
```

如果以后用 `dae` 等需要 BTF 的工具：本固件内核自带 BTF，直接使用即可，不要再装第三方 kmods 源里的 `vmlinux-btf` 包（会因内核/符号不匹配报 `breaks: vmlinux-btf`）。

## 七、Honk 透明代理插件

固件已内置 `honk` + `luci-app-honk`（含 Doona Web 界面），来源为 `https://github.com/kenzok8/openwrt-honk` 固定提交 `cc523f574ad42a40342e1d05905c3a33ae2fb0ff`；`v2ray-geoip` / `v2ray-geosite` 由 OpenWrt 官方 packages feed 提供。`diy-part1.sh` 会自动向 `feeds.conf.default` 追加：

```
src-git honk https://github.com/kenzok8/openwrt-honk^cc523f574ad42a40342e1d05905c3a33ae2fb0ff
```

`full.config` 中已选中 `CONFIG_PACKAGE_honk=y`、`CONFIG_PACKAGE_luci-app-honk=y`，并开启 Honk 所需内核项：`CONFIG_KERNEL_DEBUG_INFO_BTF=y`、`CONFIG_KERNEL_CGROUP_BPF=y`、`CONFIG_KERNEL_NET_NS=y`；为支持「原生 UDP 接收追踪」还开启了 `CONFIG_KERNEL_FTRACE=y`、`CONFIG_KERNEL_FUNCTION_TRACER=y`、`CONFIG_KERNEL_DYNAMIC_FTRACE=y`。内置 BTF 已存在，无需再安装外部 `vmlinux-btf`。

刷机后使用：

1. 进入 LuCI「**服务 → Honk**」，按向导初始化（默认 LAN 接口 `br-lan`，面板端口 `9527`）。
2. 点击「维护 → 系统检查」，确认 BTF、eBPF 和依赖模块 `sch_ingress`、`cls_bpf`、`veth`、`nft_queue` 检查通过。
3. 在配置页导入订阅/节点，或访问 `http://192.168.1.1:9527/` 使用 Doona 面板添加节点与路由；默认配置全部直连，配置好节点后再启动服务。
4. 命令行可验证：

```sh
uname -r
ls -lh /sys/kernel/btf/vmlinux
grep " /sys/fs/bpf " /proc/mounts || mount -t bpf bpf /sys/fs/bpf
lsmod | grep -E "sch_ingress|cls_bpf|veth|nft_queue"
```

> Honk 默认 `enabled=0`，首次刷机不会自动启动，需要先在 LuCI 中完成初始化和配置。`dae` 与 `honk` 不能同时运行；本固件只包含 `honk`。
