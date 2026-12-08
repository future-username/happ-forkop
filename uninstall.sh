#!/bin/sh
set -eu
umask 077

[ "$(id -u)" = 0 ] || { echo 'Запускайте от root.'; exit 1; }
[ -f /etc/openwrt_release ] || { echo 'Запускайте на OpenWrt.'; exit 1; }

tmp=$(mktemp -d /tmp/happ-uninstall.XXXXXX)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM

if command -v crontab >/dev/null && crontab -l > "$tmp/cron" 2>/dev/null; then
 sed '\| /usr/libexec/happ-forkop refresh >/dev/null 2>&1 # happ-forkop$|d' "$tmp/cron" > "$tmp/cron.new"
 if ! cmp -s "$tmp/cron" "$tmp/cron.new"; then
  crontab "$tmp/cron.new"
 fi
fi

if command -v uci >/dev/null && [ "$(uci -q get forkop.happ_bridge.happ_bridge_managed || true)" = 1 ]; then
 uci delete forkop.happ_bridge
 uci commit forkop
fi

if [ -f /etc/sysupgrade.conf ]; then
 sed -i '\|^/etc/happ-forkop/$|d' /etc/sysupgrade.conf
fi

rm -rf /etc/happ-forkop
rm -f /usr/bin/hpwnr \
 /usr/libexec/happ-forkop \
 /www/luci-static/resources/view/happ-forkop.js \
 /usr/share/luci/menu.d/luci-app-happ-forkop.json \
 /usr/share/rpcd/acl.d/luci-app-happ-forkop.json \
 /tmp/happ-forkop.tar.gz \
 /tmp/happ-forkop-install.sh \
 /tmp/hpwnr-linux-arm64 \
 /tmp/luci-indexcache

/etc/init.d/rpcd restart
echo 'Happ → Forkop удалён.'
