#!/bin/bash
#
# OpenWrt 官方精简版 DIY script part 1（feeds update 之前执行）
# 仅内置：Argon 主题（中文翻译由 LUCI_LANG_zh_Hans 自动带入）
#
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p package/extra

# 追加 Honk 透明代理 feed（提供 honk 与 luci-app-honk，Doona Web 界面随 luci-app-honk 安装）
# v2ray-geoip / v2ray-geosite 由 OpenWrt 官方 packages feed 提供，不需要额外挂 kenzok8/small
if ! grep -q '^src-git honk ' feeds.conf.default 2>/dev/null; then
	echo 'src-git honk https://github.com/kenzok8/openwrt-honk^cc523f574ad42a40342e1d05905c3a33ae2fb0ff' >> feeds.conf.default
fi

# 内置 Argon 主题 v3.2.3（jerrykuku/luci-theme-argon，主题与配置已合并为单包 luci-theme-argon）
# 仓库里有 extra-packages/luci-theme-argon 就用本地副本；否则云端下载固定 tag 的源码包
if [ -d "$REPO_ROOT/extra-packages/luci-theme-argon" ]; then
	cp -r "$REPO_ROOT/extra-packages/luci-theme-argon" package/extra/
else
	tmp="$(mktemp -d)"
	curl -fsSL "https://github.com/jerrykuku/luci-theme-argon/archive/refs/tags/v3.2.3.tar.gz" | tar -xz -C "$tmp"
	cp -r "$tmp"/*/ package/extra/luci-theme-argon
	rm -rf "$tmp"
fi
