#!/bin/bash
#
# OpenWrt 官方精简版 DIY script part 2（feeds install 之后、编译之前执行）
# 写入默认 Argon 主题 + 国内时区/NTP/中文界面
#
set -e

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
