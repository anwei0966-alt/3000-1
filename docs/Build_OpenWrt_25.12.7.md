# Cudy TR3000 512MB 硬改版 · OpenWrt 官方 v25.12.7 云端编译说明

## 一、这个仓库是什么

- 源码：`https://github.com/openwrt/openwrt` 分支/tag `v25.12.7`（官方 25.12 稳定版，默认 apk 包管理器）
- 目标设备：`mediatek/filogic` → `cudy_tr3000-512mb-v1`（官方没有的设备定义，由 `openwrt-mod/` 补丁加入）
- 编译方式：GitHub Actions（`ubuntu-22.04` runner），首次 1.5–3 小时
- 安全提醒：**仅限已硬改 512MB Flash 并刷入多分区 U-Boot 的 TR3000**；原装 128MB 机器严禁刷入

## 二、文件结构

| 路径 | 说明 |
|---|---|
| `.github/workflows/main.yml` | Actions 工作流（网页无法上传 `.github` 目录时，用 `Add file → Create new file` 输入 `.github/workflows/main.yml` 创建并粘贴根目录 `main.yml`） |
| `openwrt-mod/cudy-tr3000-512.mk` | 512MB 机型定义：`IMAGE_SIZE := 520000k`、`UBINIZE_OPTS := -E 5`、`KERNEL_IN_UBI := 1`、`SUPPORTED_DEVICES += R47`、USB3/MT7915E/MT7981 固件/automount |
| `openwrt-mod/mt7981b-cudy-tr3000-512mb-v1.dts` | 512MB 设备树：引用官方 `mt7981b-cudy-tr3000-v1.dtsi`，启用 SPI NAND 校准与 NMBM |
| `openwrt-mod/config/full.config` | 在官方 v25.12.7 上 `make defconfig` 展开生成的完整配置（899 个 `=y` 项） |
| `Actions-OpenWrt/diy-part1.sh` | feeds update 前：追加 mosdnsui / openclash 外部 feed；下载 Argon v3.2.3、trafficctl v2.4.1 本地包源码；补可执行位 |
| `Actions-OpenWrt/diy-part2.sh` | feeds install 后：清理官方 packages 里的旧 mosdns、补 mosdnsui 链接；删除可能存在的旧 argon 包；写入默认 Argon 主题 + 国内时区/NTP/中文的 uci-defaults 脚本 |
| `docs/Build_OpenWrt_25.12.7.md` | 本说明 |

> `extra-packages/` 目录不需要上传到 GitHub：`diy-part1.sh` 会在云端下载固定版本源码（Argon `v3.2.3`、trafficctl `commit 7846e53`）；如果你本地已有 `extra-packages/luci-theme-argon`、`extra-packages/trafficctl`、`extra-packages/luci-app-trafficctl`，脚本会优先使用本地副本。

## 三、固件内置内容（已 defconfig 校验）

- **系统**：OpenWrt v25.12.7（apk）、`wpad-basic-mbedtls`、`dnsmasq-full`、`firewall4`、`dropbear`
- **界面**：`luci` + 简体中文（`CONFIG_LUCI_LANG_zh_Hans=y`，自动带入所有 `luci-i18n-*-zh-cn`）、默认主题 **Argon v3.2.3**（主题设置：系统 → Argon 主题设置）
- **流量控制**：`luci-app-trafficctl` v2.4.1 + 后端 `trafficctl` / `trafficctl-full` / `trafficctl-shaper` / `trafficctl-wifi` / `trafficctl-telegram`（菜单：状态 → Traffic Control）
- **DNS / 代理**：`luci-app-adguardhome` + `adguardhome`、`luci-app-mosdns`（sbwml 1.7.15）+ `mosdns 5.3.4-r15`（锁定 `a8a6caf`）+ `v2ray-geoip/geosite` + `geo2txt`、`luci-app-openclash` 0.48.002（锁定 `e553e82`，依赖 `ruby`、`ruby-yaml`、`dnsmasq-full`、`bash`、`curl`、`ca-bundle`、`ip-full`、`kmod-tun`、`unzip`）
- **USB 上网卡（MEIG 5G 等）**：`kmod-usb-net-cdc-ether/rndis/ipheth/cdc-ncm/cdc-mbim/qmi-wwan/huawei-cdc-ncm`、`kmod-usb-serial-option/wwan`、`kmod-usb-wdm`、`uqmi`、`umbim`、`usb-modeswitch`、`comgt`、`comgt-ncm`、`luci-proto-qmi/mbim/ncm`
- **USB 存储**：`kmod-usb-storage(-extras/-uas)`、`kmod-fs-vfat/exfat/ntfs3/ext4`、`block-mount`、`e2fsprogs`
- **工具/服务**：`bind-dig`、`curl`、`htop`、`bash`、`unzip`、`ip-full`、`tc-tiny`、`kmod-nft-tproxy`、`kmod-inet-diag`、`luci-app-ttyd`、`luci-app-upnp` + `miniupnpd-nftables`、`luci-app-attendedsysupgrade`
- **默认环境**：`diy-part2.sh` 写入 uci-defaults：时区 `Asia/Shanghai`、NTP `ntp.aliyun.com` 等、默认语言 `zh_cn`
- **Ruby YJIT**：已关闭 `# CONFIG_RUBY_ENABLE_YJIT is not set`，避免拉取 `rust/host` 导致编译失败

## 四、本地校验记录

在干净克隆的官方 OpenWrt `v25.12.7` 上：

1. 追加 `cudy-tr3000-512.mk` 到 `target/linux/mediatek/image/filogic.mk`，复制 `mt7981b-cudy-tr3000-512mb-v1.dts`；
2. 添加 mosdnsui、openclash 两个外部 feed，执行 `./scripts/feeds update -a && ./scripts/feeds install -a`；
3. 放入 Argon v3.2.3、trafficctl v2.4.1 本地包，执行 `diy-part2.sh`；
4. 用配置种子跑 `make defconfig`（exit 0，生成 899 个 `=y` 项），确认所有目标包（含 luci-app-adguardhome / mosdns / openclash / trafficctl 及全部中文语言包）均为 `=y`，设备符号 `CONFIG_TARGET_mediatek_filogic_DEVICE_cudy_tr3000-512mb-v1=y`。

说明：`make defconfig` 输出里有官方 feed 自身的 `knot-resolver` / `openappid` 递归依赖提示（与所选包无关，defconfig 正常退出）；完整编译由 Actions 实际执行验证。

## 五、GitHub 操作步骤

1. 新建空仓库（Public 最省 Actions 额度）。
2. 上传 `openwrt-mod/`、`Actions-OpenWrt/`、`docs/`、`README.md`（不要上传 `.github` 目录，网页拖拽会被跳过）。
3. 仓库页 `Add file → Create new file`，文件名输入 `.github/workflows/main.yml`，把根目录 `main.yml` 的内容粘贴进去，提交。
4. `Settings → Actions → General → Workflow permissions` 选择 **Read and write permissions**。
5. `Actions` → 左侧选择 **OpenWrt Builder Full (v25.12.7)** → `Run workflow`。
6. 首次约 1.5–3 小时；失败时下载日志包发来排查。成功后 Release 会出现 `openwrt-v25.12.7-<时间>`，包含：
   - `openwrt-mediatek-filogic-cudy_tr3000-512mb-v1-squashfs-sysupgrade.bin`（刷机用）
   - `openwrt-mediatek-filogic-cudy_tr3000-512mb-v1-initramfs-kernel.bin`
   - `kmod.tar.gz`

## 六、刷机

1. 电脑网线连 LAN，设静态 IP 同网段，访问 U-Boot 页面 `192.168.1.1`。
2. 布局选择 `maximum-490m`（512MB 硬改专用）。
3. 上传 `squashfs-sysupgrade.bin` 刷入，等待重启。
4. 首次进入 `http://192.168.1.1`，设置密码；系统 → Argon 主题设置可调整主题；状态 → Traffic Control 使用流量控制。

## 七、与 ImmortalWrt 版的区别

| 项目 | ImmortalWrt v25.12.2 版 | 本仓库（OpenWrt 官方 v25.12.7） |
|---|---|---|
| 源码 | `immortalwrt/immortalwrt` | `openwrt/openwrt` |
| 默认国内设置 | `default-settings-chn` 包 | `diy-part2.sh` 里 uci-defaults 脚本设置时区/NTP/中文 |
| 预置插件来源 | ImmortalWrt feeds 自带 adguardhome/openclash 等 | 官方 feed + 外部 feed（sbwml mosdnsui、vernesong OpenClash）+ 云端下载 Argon/trafficctl |
| 包管理器 | apk | apk（25.12 默认 `CONFIG_USE_APK=y`） |
| 512MB 补丁 | 同一套 `.mk`/`.dts` | 同一套 `.mk`/`.dts` |

## 八、常见问题

- **Actions 运行报某包源码下载失败**：重跑一次即可续传；`make download` 失败不会影响已下载的 `.tar.gz`。
- **openclash 编译失败**：确认 `CONFIG_RUBY_ENABLE_YJIT` 未开启（配置中已关闭）；`ruby` 3.4.13 只编 host 版，不拉 rust。
- **chromium/官方源访问慢**：Actions runner 在海外，通常比本机快；本机验证无需配置代理。
- **网页上传提示 "fewer than 100 files"**：本仓库无需上传 `extra-packages/`，只需传几个脚本和配置，不会触发数量限制。
- **刷机后旧配置兼容**：从 ImmortalWrt 跨系统刷入建议不保留配置；之后手工恢复 `/etc/config/*`、OpenClash 配置、AdGuardHome YAML、MosDNS 配置等。
