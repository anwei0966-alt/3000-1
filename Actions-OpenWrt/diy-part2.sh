#!/bin/bash
#
# OpenWrt 官方版 DIY script part 2（feeds install 之后、编译之前执行）
#
set -e

# 1) 使用 sbwml 版 mosdns（5.3.4-r15）：删除官方 packages feed 里的同名旧版，补上 mosdnsui 链接
rm -rf package/feeds/packages/mosdns feeds/packages/net/mosdns
if [ -d feeds/mosdnsui/mosdns ] && [ ! -e package/feeds/mosdnsui/mosdns ]; then
	mkdir -p package/feeds/mosdnsui
	ln -sfn ../../../feeds/mosdnsui/mosdns package/feeds/mosdnsui/mosdns
fi

# 2) 删除官方 luci feed 中可能存在的旧版 argon 同名包（官方一般没有，留作保险）
rm -rf package/feeds/luci/luci-theme-argon package/feeds/luci/luci-app-argon-config \
	feeds/luci/themes/luci-theme-argon feeds/luci/applications/luci-app-argon-config

# 3) 默认主题设为 Argon + 中文环境（北京时间 / 国内 NTP / 默认简体中文界面）
mkdir -p files/etc/uci-defaults
cat > files/etc/uci-defaults/99zz-argon-theme <<'THEME'
#!/bin/sh
uci get luci.themes.Argon >/dev/null 2>&1 || uci set luci.themes.Argon='/luci-static/argon'
uci set luci.main.mediaurlbase='/luci-static/argon'
uci commit luci
exit 0
THEME

cat > files/etc/uci-defaults/99zz-cn-defaults <<'CN'
#!/bin/sh
uci set system.@system[0].zonename='Asia/Shanghai'
uci set system.@system[0].timezone='CST-8'
uci -q delete system.ntp.server || true
uci add_list system.ntp.server='ntp.aliyun.com'
uci add_list system.ntp.server='ntp1.aliyun.com'
uci add_list system.ntp.server='time.apple.com'
uci set luci.main.lang='zh_cn' 2>/dev/null || true
uci commit system
uci commit luci 2>/dev/null || true
exit 0
CN

chmod +x files/etc/uci-defaults/99zz-argon-theme files/etc/uci-defaults/99zz-cn-defaults
