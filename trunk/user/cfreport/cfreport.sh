#!/bin/sh
# Cloudflare 临时隧道 URL -> 钉钉推送
# 不再上报 CF Receiver，也不再使用微信推送。
# Webhook/Secret 默认由构建注入；Web 页面保存后写入 /etc/storage（不回显）。

BUILD_DING_WEBHOOK="__DING_WEBHOOK__"
BUILD_DING_SECRET="__DING_SECRET__"
WEBHOOK_FILE="/etc/storage/cfreport_ding_webhook"
SECRET_FILE="/etc/storage/cfreport_ding_secret"
DING_WEBHOOK="$(cat "$WEBHOOK_FILE" 2>/dev/null | tr -d '\r\n')"
DING_SECRET="$(cat "$SECRET_FILE" 2>/dev/null | tr -d '\r\n')"

storage_creds_ok(){
	case "$1" in
		https://oapi.dingtalk.com/robot/send*) ;;
		*) return 1 ;;
	esac
	case "$2" in
		SEC*) ;;
		*) return 1 ;;
	esac
	return 0
}

STORAGE_CREDS_INVALID=0
if ! storage_creds_ok "$DING_WEBHOOK" "$DING_SECRET"; then
	STORAGE_CREDS_INVALID=1
	case "$BUILD_DING_WEBHOOK" in
		https://oapi.dingtalk.com/robot/send*) DING_WEBHOOK="$BUILD_DING_WEBHOOK" ;;
		*) : ;;
	esac
	case "$BUILD_DING_SECRET" in
		SEC*) DING_SECRET="$BUILD_DING_SECRET" ;;
		*) : ;;
	esac
fi

CREDS_INVALID=0
if ! storage_creds_ok "$DING_WEBHOOK" "$DING_SECRET"; then
	CREDS_INVALID=1
fi

CF_ENABLE_RAW="$(nvram get cfreport_enable 2>/dev/null)"
CF_ENABLE="$CF_ENABLE_RAW"
[ -z "$CF_ENABLE" ] && CF_ENABLE=1
if [ "$CREDS_INVALID" = "0" ] && [ "$1" != "stop" ] && [ "$CF_ENABLE_RAW" != "1" ]; then
	if [ "$STORAGE_CREDS_INVALID" = "1" ]; then
		[ -s "$WEBHOOK_FILE" ] || printf '%s\n' "$DING_WEBHOOK" > "$WEBHOOK_FILE"
		[ -s "$SECRET_FILE" ] || printf '%s\n' "$DING_SECRET" > "$SECRET_FILE"
	fi
	chmod 600 "$WEBHOOK_FILE" "$SECRET_FILE" 2>/dev/null
	nvram set cfreport_enable=1
	CF_ENABLE=1
	logger -t "【钉钉推送】" "已自动填写参数并开启"
fi

CF_LOG="/tmp/cloudflared.log"
LAST_FILE="/etc/storage/cfreport_ding_last_url"
LAST_NAME_FILE="/etc/storage/cfreport_ding_last_name"
STATUS_FILE="/tmp/cfreport.status"
RESP_FILE="/tmp/cfreport.response"
LOG="/tmp/cfreport.log"
LOCK_DIR="/var/lock/cfreport.lock"
scriptfilepath="$(cd "$(dirname "$0")"; pwd)/$(basename "$0")"

logg() {
	echo "$(date +'%Y-%m-%d %H:%M:%S'): $1" >> "$LOG"
	logger -t "【钉钉推送】" "$1"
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
	echo "$1" > "$STATUS_FILE"
	nvram set cfreport_status="$1" 2>/dev/null
}

public_ip() {
	ip="$(curl -k -sS -m 6 --interface eth2.2 http://ip.3322.net 2>/dev/null | grep -oE '([0-9]+\.){3}[0-9]+' | head -n 1)"
	[ -z "$ip" ] && ip="$(curl -k -sS -m 6 --interface eth2.2 https://ifconfig.me/ip 2>/dev/null | grep -oE '([0-9]+\.){3}[0-9]+' | head -n 1)"
	[ -z "$ip" ] && ip="未知"
	echo "$ip"
}

lan_ip() {
	ip="$(nvram get lan_ipaddr 2>/dev/null)"
	[ -z "$ip" ] && ip="未知"
	echo "$ip"
}

router_ip() {
	ip="$(nvram get wan_ipaddr 2>/dev/null)"
	case "$ip" in ''|0.0.0.0) ip="$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}')" ;; esac
	[ -z "$ip" ] && ip="$(nvram get lan_ipaddr 2>/dev/null)"
	[ -z "$ip" ] && ip="未知"
	echo "$ip"
}

find_cf_url() {
	for f in "$CF_LOG" /tmp/cloudflared.1.log /tmp/cloudflared.2.log /tmp/cloudflared_cmd.log; do
		[ -f "$f" ] || continue
		url="$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' "$f" 2>/dev/null | tail -n 1)"
		[ -n "$url" ] && { echo "$url"; return 0; }
	done
	return 1
}

device_name() {
	model="$(nvram get productid 2>/dev/null)"
	[ -z "$model" ] && model="$(nvram get computer_name 2>/dev/null)"
	[ -z "$model" ] && model="Padavan"

	# 没有启动 VNT2 Web：只用路由器型号
	pidof vnt2_web >/dev/null 2>&1 || { echo "$model"; return; }

	conf=""
	if [ -s /etc/storage/vnt2.toml ]; then
		conf="/etc/storage/vnt2.toml"
	else
		conf="$(ls -t /etc/storage/vnt2/vnt_config/*.toml 2>/dev/null | head -n 1)"
	fi
	[ -n "$conf" ] && [ -s "$conf" ] || { echo "$model"; return; }

	net="$(sed -n 's/^[[:space:]]*network_code[[:space:]]*=[[:space:]]*"\(.*\)".*/\1/p' "$conf" | head -n 1)"
	dev="$(sed -n 's/^[[:space:]]*device_name[[:space:]]*=[[:space:]]*"\(.*\)".*/\1/p' "$conf" | head -n 1)"

	name="$model"
	[ -n "$net" ] && name="$name-$net"
	[ -n "$dev" ] && name="$name-$dev"
	echo "$name"
}

send_ding() {
	content="$1"
	case "$DING_WEBHOOK" in
		https://oapi.dingtalk.com/robot/send*) ;;
		*) status_set "未配置钉钉 Webhook"; return 1 ;;
	esac
	case "$DING_SECRET" in
		SEC*) ;;
		*) status_set "未配置钉钉 Secret"; return 1 ;;
	esac
	[ "$(nvram get ntp_ready 2>/dev/null)" = "1" ] || { status_set "等待时间同步"; return 1; }
	which openssl >/dev/null 2>&1 || { status_set "缺少 openssl"; return 1; }
	which base64 >/dev/null 2>&1 || { status_set "缺少 base64"; return 1; }
	which curl >/dev/null 2>&1 || { status_set "缺少 curl"; return 1; }

	# 32 位 mipsel 不能做 $(date +%s)*1000，直接拼字符串避免溢出
	ts="$(date +%s)000"
	sign="$(printf '%s\n%s' "$ts" "$DING_SECRET" | openssl dgst -sha256 -hmac "$DING_SECRET" -binary | base64 | tr -d '\n' | sed 's/+/%2B/g; s#/#%2F#g; s/=/%3D/g')"
	payload="$(printf '{"msgtype":"text","text":{"content":"%s"}}' "$(json_escape "$content")")"

	case "$DING_WEBHOOK" in
		*\?*) sep='&' ;;
		*) sep='?' ;;
	esac
	code="$(curl -k -sS -m 15 -o "$RESP_FILE" -w '%{http_code}' \
		-H 'Content-Type: application/json' \
		--data "$payload" \
		"${DING_WEBHOOK}${sep}timestamp=${ts}&sign=${sign}" 2>/dev/null)"

	body_ok=0
	[ -s "$RESP_FILE" ] && grep -q '"errcode"[[:space:]]*:[[:space:]]*0' "$RESP_FILE" 2>/dev/null && body_ok=1
	if [ "$code" = "200" ] && [ "$body_ok" = "1" ]; then
		logg "钉钉推送成功"
		return 0
	fi

	detail="$(head -c 160 "$RESP_FILE" 2>/dev/null)"
	logg "钉钉推送失败，HTTP ${code:-000}，响应：${detail}"
	return 1
}

report_once() {
	force="$1"
	url="$(find_cf_url)"
	if [ -z "$url" ]; then
		status_set "等待 Cloudflare 临时 URL"
		return 1
	fi

	name="$(device_name)"
	nvram set cfreport_device_name="$name" 2>/dev/null
	last="$(cat "$LAST_FILE" 2>/dev/null | tr -d '\r\n')"
	last_name="$(cat "$LAST_NAME_FILE" 2>/dev/null | tr -d '\r\n')"

	if [ "$force" != "1" ] && [ "$url" = "$last" ] && [ "$name" = "$last_name" ]; then
		nvram set cfreport_url="$url" 2>/dev/null
		status_set "已推送（URL 未变化）"
		return 0
	fi

	content="【$name】Cloudflare URL: $url | 出口IP=$(public_ip) | 内网IP=$(lan_ip) | 上联IP=$(router_ip) | $(date '+%Y-%m-%d %H:%M:%S')"
	if send_ding "$content"; then
		echo "$url" > "$LAST_FILE"
		echo "$name" > "$LAST_NAME_FILE"
		nvram set cfreport_url="$url" 2>/dev/null
		nvram set cfreport_time="$(date '+%Y-%m-%d %H:%M:%S')" 2>/dev/null
		status_set "已推送：$url"
		return 0
	fi

	status_set "推送失败（钉钉返回错误）"
	return 1
}

test_ding() {
	name="$(device_name)"
	nvram set cfreport_device_name="$name" 2>/dev/null
	if send_ding "【$name】钉钉推送测试 $(date '+%Y-%m-%d %H:%M:%S')"; then
		status_set "测试推送成功"
		return 0
	fi
	status_set "测试推送失败"
	return 1
}

daemon() {
	[ "$CF_ENABLE" = "1" ] || { logg "cfreport_enable 未开启"; return 0; }
	if ! mkdir "$LOCK_DIR" 2>/dev/null; then
		logg "已有 cfreport 实例在运行"
		return 0
	fi
	trap 'rmdir "$LOCK_DIR" 2>/dev/null' EXIT INT TERM
	while :; do
		report_once
		sleep 60
	done
}

stop_daemon() {
	pids="$(ps -w 2>/dev/null | grep "$scriptfilepath" | grep -v grep | awk '{print $1}')"
	for pid in $pids; do
		[ "$pid" = "$$" ] && continue
		kill "$pid" 2>/dev/null
	done
	sleep 1
	pids="$(ps -w 2>/dev/null | grep "$scriptfilepath" | grep -v grep | awk '{print $1}')"
	for pid in $pids; do
		[ "$pid" = "$$" ] && continue
		kill -9 "$pid" 2>/dev/null
	done
	rmdir "$LOCK_DIR" 2>/dev/null
	logg "钉钉推送守护已停止"
}

	case "$1" in
	start)
		rm -f "$LOG.lock" 2>/dev/null
		stop_daemon
		daemon >/dev/null 2>&1 &
		;;
	once)
		report_once 1
		;;
	test)
		test_ding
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
		cat "$STATUS_FILE" 2>/dev/null
		echo "device=$(device_name)"
		;;
	*)
		echo "用法: $0 {start|once|test|stop|restart|status}"
		;;
esac
