#!/bin/bash
#
# OpenWrt 官方精简版 DIY script part 1（feeds update 之前执行）
# 仅内置：Argon 主题（中文翻译由 LUCI_LANG_zh_Hans 自动带入）
#
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p package/extra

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
