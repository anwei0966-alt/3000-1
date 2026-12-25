# Cudy TR3000 512MB 硬改版 · OpenWrt 官方源码 Actions 编译仓库

基于 **OpenWrt 官方 v25.12.7**（包管理器 apk）为硬改 512MB Flash 的 Cudy TR3000 云端编译自用固件。

- 机型：`cudy_tr3000-512mb-v1`（硬改 512MB Flash，仅适用于已刷多分区 U-Boot 的机器）
- 工作流：`.github/workflows/main.yml`（Actions 手动触发）
- 配置：`openwrt-mod/config/full.config`（已在官方 v25.12.7 上跑通 `make defconfig`，899 项 `=y`）
- 详细说明：[docs/Build_OpenWrt_25.12.7.md](docs/Build_OpenWrt_25.12.7.md)

## 快速使用

1. 新建 GitHub 仓库（Public 即可），把本目录所有非隐藏文件上传（`openwrt-mod/`、`Actions-OpenWrt/`、`docs/`、`README.md`）。
2. 网页 `Add file → Create new file`，文件名填 `.github/workflows/main.yml`，内容粘贴根目录下 `main.yml`（与工作流文件相同）并提交。
3. `Settings → Actions → General → Workflow permissions` 选 **Read and write permissions**。
4. `Actions → OpenWrt Builder Full (v25.12.7) → Run workflow`，等待 1.5–3 小时。
5. 下载 Release 里的 `openwrt-mediatek-filogic-cudy_tr3000-512mb-v1-squashfs-sysupgrade.bin`，进 U-Boot（192.168.1.1）选 `maximum-490m` 布局刷入。

> 不要在 GitHub 网页上传 `.github` 文件夹（网页会跳过以 `.` 开头的目录），按第 2 步手动新建即可。
