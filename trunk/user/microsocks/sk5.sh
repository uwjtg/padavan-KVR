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

allow_lan_only() {
	lan_ip="$(nvram get lan_ipaddr 2>/dev/null)"
	lan_mask="$(nvram get lan_netmask 2>/dev/null)"
	[ -n "$lan_ip" ] && [ -n "$lan_mask" ] || return 0

	iptables -C INPUT -i lo -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null \
		|| iptables -I INPUT 1 -i lo -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null
	iptables -C INPUT -s "$lan_ip/$lan_mask" -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null \
		|| iptables -I INPUT 2 -s "$lan_ip/$lan_mask" -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null
	iptables -C INPUT ! -s "$lan_ip/$lan_mask" -p tcp --dport "$PORT" -j DROP 2>/dev/null \
		|| iptables -I INPUT 3 ! -s "$lan_ip/$lan_mask" -p tcp --dport "$PORT" -j DROP 2>/dev/null
}

case "$1" in
	start)
		[ "$ENABLE" = "1" ] || exit 0
		[ -x "$BIN" ] || exit 0
		if pidof microsocks >/dev/null 2>&1; then
			exit 0
		fi
		"$BIN" -i 0.0.0.0 -p "$PORT" >"$LOG" 2>&1 &
		allow_lan_only
		logger -t "SK5服务器" "microsocks 已启动，端口 $PORT（仅 LAN）"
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
