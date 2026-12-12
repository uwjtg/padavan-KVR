#!/bin/sh
# VNT2 Web 调用的 CLI 入口。
# 真正的 vnt2_cli 下载到 /etc/storage/bin/vnt2/，避免占用 rootfs。
BIN="/etc/storage/bin/vnt2/vnt2_cli"
[ -x "$BIN" ] || /usr/bin/vnt2.sh ensure-cli >/dev/null 2>&1
[ -x "$BIN" ] || {
	echo "vnt2_cli 不存在，请先运行: vnt2.sh ensure-cli" >&2
	exit 1
}
exec "$BIN" "$@"
