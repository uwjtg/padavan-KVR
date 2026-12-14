#!/bin/sh
# Cloudflare 临时隧道 URL 上报工具
# 上报目标：公网域名 vnts.770710712.xyz:18089，由主路由端口映射转发到本机 CF Receiver
# 不修改 VNT1/VNT2 设备 ID。

CF_ENABLE="$(nvram get cfreport_enable 2>/dev/null)"
[ -z "$CF_ENABLE" ] && CF_ENABLE=1
SERVER="$(nvram get cfreport_server 2>/dev/null)"
[ -z "$SERVER" ] && SERVER="http://vnts.770710712.xyz:18089"
TOKEN="$(nvram get cfreport_token 2>/dev/null)"
[ -z "$TOKEN" ] && TOKEN="dfa44fff14a42cb9096d8f749079b465d22e1b05eb6904beb57f410dd07db33f"
DEVICE="$(nvram get cfreport_device 2>/dev/null)"
[ -z "$DEVICE" ] && DEVICE="YK-L1"
ROUTER="$(nvram get wan_ipaddr 2>/dev/null)"
case "$ROUTER" in ''|0.0.0.0) ROUTER="$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}')" ;; esac
[ -z "$ROUTER" ] && ROUTER="$(nvram get lan_ipaddr 2>/dev/null)"
[ -z "$ROUTER" ] && ROUTER="192.168.31.1"

LOG="/tmp/cfreport.log"
STATUS="/tmp/cfreport.status"
CF_LOG="/tmp/cloudflared.log"
CF_RESPONSE="/tmp/cfreport.response"
LOCK_DIR="/var/lock/cfreport.lock"
scriptfilepath="$(cd "$(dirname "$0")"; pwd)/$(basename "$0")"

logg() {
	echo "$(date +'%Y-%m-%d %H:%M:%S'): $1" >> "$LOG"
	logger -t "【CF上报】" "$1"
}

json_escape() {
	printf '%s' "$1" | awk 'BEGIN{ORS=""} {
		gsub(/\\/, "\\\\")
		gsub(/"/, "\\\"")
		gsub(/\r/, "")
		gsub(/\t/, " ")
		print
	}'
}

status_set() {
	echo "$1" > "$STATUS"
	nvram set cfreport_status="$1" 2>/dev/null
}

find_cf_url() {
	for f in "$CF_LOG" /tmp/cloudflared.1.log /tmp/cloudflared.2.log /tmp/cloudflared_cmd.log; do
		[ -f "$f" ] || continue
		url="$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' "$f" 2>/dev/null | tail -n 1)"
		[ -n "$url" ] && { echo "$url"; return 0; }
	done
	return 1
}

ensure_cloudflared() {
	cf_en="$(nvram get cloudflared_enable 2>/dev/null)"
	[ -z "$cf_en" ] && { nvram set cloudflared_enable=1 2>/dev/null; cf_en=1; }
	if [ "$cf_en" = "1" ] && [ -z "$(pidof cloudflared 2>/dev/null)" ] && [ -x /usr/bin/cloudflared.sh ]; then
		logg "cloudflared 未运行，尝试启动"
		/usr/bin/cloudflared.sh start >/dev/null 2>&1
	fi
}

report_once() {
	url="$(find_cf_url)"
	if [ -z "$url" ]; then
		status_set "等待 Cloudflare 临时 URL"
		return 1
	fi

	payload="$(printf '{"device":"%s","url":"%s","router":"%s"}' \
		"$(json_escape "$DEVICE")" "$(json_escape "$url")" "$(json_escape "$ROUTER")")"
	rm -f "$CF_RESPONSE"
	code=""
	if command -v curl >/dev/null 2>&1; then
		code="$(curl -sS -m 15 -o "$CF_RESPONSE" -w '%{http_code}' \
			-H "Authorization: Bearer $TOKEN" \
			-H 'Content-Type: application/json' \
			--data "$payload" "$SERVER/api/report" 2>/dev/null)"
	else
		wget -q -O "$CF_RESPONSE" \
			--header="Authorization: Bearer $TOKEN" \
			--header='Content-Type: application/json' \
			--post-data="$payload" "$SERVER/api/report" >/dev/null 2>&1
		[ "$?" = "0" ] && code=200
	fi

	body_ok=0
	[ -s "$CF_RESPONSE" ] && grep -q '"status"[[:space:]]*:[[:space:]]*"ok"' "$CF_RESPONSE" 2>/dev/null && body_ok=1
	case "$code" in
		200|201|202|204) ;;
		*) [ "$body_ok" = "1" ] && code=200 ;;
	esac
	case "$code" in
		200|201|202|204)
			nvram set cfreport_url="$url" 2>/dev/null
			nvram set cfreport_time="$(date '+%Y-%m-%d %H:%M:%S')" 2>/dev/null
			status_set "已上报：$url"
			logg "上报成功：$url"
			return 0
			;;
		*)
			detail="$(head -c 160 "$CF_RESPONSE" 2>/dev/null)"
			status_set "上报失败（HTTP ${code:-000}）"
			logg "上报失败，HTTP ${code:-000}，响应：${detail}"
			return 1
			;;
	esac
}

wait_and_report() {
	ensure_cloudflared
	i=0
	while [ "$i" -lt 120 ]; do
		report_once && return 0
		sleep 2
		i=$((i + 1))
	done
	logg "等待 Cloudflare URL 超时"
	return 1
}

daemon() {
	mkdir -p "$LOCK_DIR" 2>/dev/null || {
		logg "已有 cfreport 实例在运行"
		return 0
	}
	trap 'rmdir "$LOCK_DIR" 2>/dev/null' EXIT INT TERM
	while :; do
		wait_and_report
		sleep 300
	done
}

stop_daemon() {
	pids="$(ps -w 2>/dev/null | grep "$scriptfilepath" | grep -v grep | awk '{print $1}')"
	for pid in $pids; do
		[ "$pid" = "$$" ] && continue
		kill "$pid" 2>/dev/null
	done
	rmdir "$LOCK_DIR" 2>/dev/null
	logg "cfreport 守护已停止"
}

case "$1" in
	start)
		rm -f "$LOG.lock" 2>/dev/null
		daemon >/dev/null 2>&1 &
		;;
	once)
		wait_and_report
		;;
	stop)
		stop_daemon
		;;
	restart)
		stop_daemon
		sleep 1
		daemon >/dev/null 2>&1 &
		;;
	status)
		find_cf_url || echo "未发现 Cloudflare URL"
		cat "$STATUS" 2>/dev/null
		;;
	*)
		echo "用法: $0 {start|once|stop|restart|status}"
		;;
esac
