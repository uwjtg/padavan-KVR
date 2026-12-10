#!/bin/sh
# CF Web 备用入口：Cloudflare Quick Tunnel + VNT CF1 短码自动同步
# 默认开启：cfweb_enable 为空时按 1 处理

CFWEB_ENABLE="$(nvram get cfweb_enable 2>/dev/null)"
[ -z "$CFWEB_ENABLE" ] && CFWEB_ENABLE="1"
[ "$CFWEB_ENABLE" = "1" ] || exit 0

BIN_CLOUDFLARED="/usr/bin/cloudflared"
BIN_VNTCF="/usr/bin/vntcf"
LOG="/tmp/cloudflared.log"
CODE_FILE="/tmp/vnt_cf_code"
URL_FILE="/tmp/vnt_cf_url"
STATUS_FILE="/tmp/vnt_cf_status"
[ -x "$BIN_CLOUDFLARED" ] || exit 0

wait_cloudflared_url() {
	i=0
	while [ "$i" -lt 60 ]; do
		[ -f "$LOG" ] || { sleep 2; i=$((i+1)); continue; }
		url="$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' "$LOG" 2>/dev/null | tail -n 1)"
		if [ -n "$url" ]; then
			echo "$url" > "$URL_FILE"
			nvram set vnt_cf_url="$url" 2>/dev/null
			return 0
		fi
		sleep 2
		i=$((i+1))
	done
	return 1
}

sync_code() {
	[ -x "$BIN_VNTCF" ] || return 1
	code="$($BIN_VNTCF gen 2>/dev/null | tail -n 1)"
	[ -n "$code" ] || return 1
	echo "$code" > "$CODE_FILE"
	nvram set vnt_cf_code="$code" 2>/dev/null
	url="$(cat "$URL_FILE" 2>/dev/null)"
	[ -n "$url" ] && "$BIN_VNTCF" set "$code" "$url" "Cloudflare-Web" >/dev/null 2>&1
	"$BIN_VNTCF" apply "$code" >/dev/null 2>&1
	msg="CF1 短码已应用：$code"
	echo "$msg" > "$STATUS_FILE"
	nvram set vnt_cf_status="$msg" 2>/dev/null
	logger -t "CF Web" "$msg，URL $url"
	return 0
}

case "$1" in
	start)
		wait_cloudflared_url && sync_code || { echo "等待 Cloudflare URL 超时" > "$STATUS_FILE"; nvram set vnt_cf_status="等待 Cloudflare URL 超时" 2>/dev/null; }
		;;
	sync)
		wait_cloudflared_url && sync_code || { echo "同步失败" > "$STATUS_FILE"; nvram set vnt_cf_status="同步失败" 2>/dev/null; }
		;;
	*)
		echo "用法: $0 {start|sync}"
		;;
esac
