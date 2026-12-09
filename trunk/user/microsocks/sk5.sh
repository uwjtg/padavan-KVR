#!/bin/sh
# 最轻量 SOCKS5 服务器 microsocks 管理脚本
# 默认开启：未设置 sk5_enable 时按开启处理
# 默认端口：1080，可用 nvram set sk5_port=端口 修改

BIN="/usr/bin/microsocks"
LOG="/tmp/microsocks.log"
PORT="$(nvram get sk5_port 2>/dev/null)"
[ -n "$PORT" ] || PORT="1080"
ENABLE="$(nvram get sk5_enable 2>/dev/null)"
[ -n "$ENABLE" ] || ENABLE="1"

allow_proxy_clients() {
	lan_ip="$(nvram get lan_ipaddr 2>/dev/null)"
	lan_mask="$(nvram get lan_netmask 2>/dev/null)"
	wan_if="$(nvram get wan_ifname 2>/dev/null)"
	[ -n "$wan_if" ] || wan_if="$(nvram get wan0_ifname 2>/dev/null)"

	# 清理旧版本只放行 LAN 的规则，避免升级后 VNT 对端仍被 DROP
	if [ -n "$lan_ip" ] && [ -n "$lan_mask" ]; then
		iptables -C INPUT ! -s "$lan_ip/$lan_mask" -p tcp --dport "$PORT" -j DROP 2>/dev/null \
			&& iptables -D INPUT ! -s "$lan_ip/$lan_mask" -p tcp --dport "$PORT" -j DROP 2>/dev/null
	fi

	# WAN 不允许直接访问 SOCKS5，只接受 LAN 和 VNT 虚拟网
	if [ -n "$wan_if" ]; then
		iptables -C INPUT -i "$wan_if" -p tcp --dport "$PORT" -j DROP 2>/dev/null \
			|| iptables -I INPUT 1 -i "$wan_if" -p tcp --dport "$PORT" -j DROP 2>/dev/null
	fi
	iptables -C INPUT -i lo -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null \
		|| iptables -I INPUT 1 -i lo -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null
	iptables -C INPUT -i vnt+ -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null \
		|| iptables -I INPUT 2 -i vnt+ -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null
	if [ -n "$lan_ip" ] && [ -n "$lan_mask" ]; then
		iptables -C INPUT -s "$lan_ip/$lan_mask" -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null \
			|| iptables -I INPUT 3 -s "$lan_ip/$lan_mask" -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null
	fi
}

case "$1" in
	start)
		[ "$ENABLE" = "1" ] || exit 0
		[ -x "$BIN" ] || exit 0
		if pidof microsocks >/dev/null 2>&1; then
			exit 0
		fi
		"$BIN" -i 0.0.0.0 -p "$PORT" >"$LOG" 2>&1 &
		allow_proxy_clients
		logger -t "SK5服务器" "microsocks 已启动，端口 $PORT（LAN/VNT，禁止 WAN）"
		;;
	stop)
		killall microsocks 2>/dev/null
		logger -t "SK5服务器" "microsocks 已停止"
		;;
	restart)
		"$0" stop
		sleep 1
		"$0" start
		;;
	status)
		if pidof microsocks >/dev/null 2>&1; then
			echo "microsocks 正在运行，端口 $PORT"
			exit 0
		fi
		echo "microsocks 未运行"
		exit 1
		;;
	*)
		echo "用法: $0 {start|stop|restart|status}"
		exit 1
		;;
esac
