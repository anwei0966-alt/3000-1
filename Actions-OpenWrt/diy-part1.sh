#!/bin/bash
#
# OpenWrt 官方版 DIY script part 1（feeds update 之前执行）
#
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p package/extra

# 1) 外部 feed：sbwml/luci-app-mosdns v5（锁定 commit a8a6caf：luci-app-mosdns 1.7.15 + mosdns 5.3.4-r15）
#    官方 packages feed 里也有同名旧版 mosdns，diy-part2 会处理冲突
grep -q "luci-app-mosdns" feeds.conf.default || \
	echo 'src-git mosdnsui https://github.com/sbwml/luci-app-mosdns.git^a8a6caffe04167dbb17407a63463eb4ce7243873' >> feeds.conf.default

# 2) 外部 feed：vernesong/OpenClash（锁定 commit e553e82，v0.48.002）
grep -q "OpenClash" feeds.conf.default || \
	echo 'src-git openclash https://github.com/vernesong/OpenClash.git^e553e82e01c697aefbe1555261a503f425e00ccd' >> feeds.conf.default

# 3) 内置 Argon 主题 v3.2.3（jerrykuku/luci-theme-argon，主题与配置已合并为单包 luci-theme-argon）
#    仓库里有 extra-packages/luci-theme-argon 就用本地副本；否则云端下载固定 tag 的源码包
if [ -d "$REPO_ROOT/extra-packages/luci-theme-argon" ]; then
	cp -r "$REPO_ROOT/extra-packages/luci-theme-argon" package/extra/
else
	tmp="$(mktemp -d)"
	curl -fsSL "https://github.com/jerrykuku/luci-theme-argon/archive/refs/tags/v3.2.3.tar.gz" | tar -xz -C "$tmp"
	cp -r "$tmp"/*/ package/extra/luci-theme-argon
	rm -rf "$tmp"
fi

# 4) 内置 luci-app-trafficctl v2.4.1（YusDyr/luci-app-trafficctl，commit 7846e53）
#    前端 luci-app-trafficctl + 后端 trafficctl 两个包；官方 25.12 feeds 中没有此包
if [ -d "$REPO_ROOT/extra-packages/luci-app-trafficctl" ] && [ -d "$REPO_ROOT/extra-packages/trafficctl" ]; then
	cp -r "$REPO_ROOT/extra-packages/trafficctl" "$REPO_ROOT/extra-packages/luci-app-trafficctl" package/extra/
else
	tmp="$(mktemp -d)"
	curl -fsSL "https://github.com/YusDyr/luci-app-trafficctl/archive/7846e53ccfc5fac9527b002e400ef113c4566702.tar.gz" | tar -xz -C "$tmp"
	cp -r "$tmp"/*/trafficctl "$tmp"/*/luci-app-trafficctl package/extra/
	rm -rf "$tmp"
fi

# 5) GitHub 网页上传会丢失可执行位，这里补回 trafficctl 的脚本权限
for f in \
	trafficctl/files/usr/sbin/trafficctl \
	trafficctl/files/www/cgi-bin/trafficctl-metrics \
	trafficctl/files/etc/init.d/trafficctl-cut \
	trafficctl/files/etc/init.d/trafficctl-history \
	trafficctl/files/etc/init.d/trafficctl-notify \
	trafficctl/files/etc/uci-defaults/80_trafficctl-notify \
	trafficctl/files-telegram/usr/libexec/trafficctl/trafficctl-telegram.uc \
	trafficctl/files-telegram/etc/init.d/trafficctl-telegram; do
	if [ -f "package/extra/$f" ]; then chmod +x "package/extra/$f"; fi
done
