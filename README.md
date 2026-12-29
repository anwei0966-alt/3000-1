# Cudy TR3000 512MB 硬改版 · OpenWrt 官方精简版（Actions 编译仓库）

基于 **OpenWrt 官方 v25.12.7**（apk），只保留：**简体中文翻译、Argon 主题、USB 5G 网卡驱动、ttyd、Honk 透明代理插件（honk + luci-app-honk + Doona）**；内核内置 BTF（`/sys/kernel/btf/vmlinux`，即所谓 vmlinux-btf）。

- 机型：`cudy_tr3000-512mb-v1`（硬改 512MB Flash，仅适用于已刷多分区 U-Boot 的机器）
- 配置：`openwrt-mod/config/full.config`（已在官方 v25.12.7 上跑通 `make defconfig`，830 项 `=y`，含内核 BTF 与 Honk 依赖）
- 详细说明：[docs/Build_OpenWrt_25.12.7.md](docs/Build_OpenWrt_25.12.7.md)

## 快速使用

1. 新建 GitHub 仓库（Public 即可），上传 `openwrt-mod/`、`Actions-OpenWrt/`、`docs/`、`README.md`、`main.yml`。
2. 网页 `Add file → Create new file`，文件名填 `.github/workflows/main.yml`，粘贴根目录 `main.yml` 内容提交（网页不能拖拽上传 `.github` 隐藏目录）。
3. `Settings → Actions → General → Workflow permissions` 选 **Read and write permissions**。
4. `Actions → OpenWrt Builder Full (v25.12.7) → Run workflow`，等待 1.5–3 小时。
6. 刷机后进入 LuCI「服务 → Honk」，按提示初始化并运行系统检查后启动；Doona 面板端口默认 `9527`。
5. 下载 Release 里的 `openwrt-mediatek-filogic-cudy_tr3000-512mb-v1-squashfs-sysupgrade.bin`，U-Boot（192.168.1.1）选 `maximum-490m` 刷入。
