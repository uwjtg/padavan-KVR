#!/bin/sh
# VNT2 Web 调用的 CLI 入口。
# 内置压缩版 vnt2_cli_mini，首次调用解压到 /tmp，不依赖网络和 storage。
BIN="/tmp/vnt2_cli"
if [ ! -x "$BIN" ]; then
	gzip -dc /usr/bin/vnt2_cli_mini.gz > "$BIN" 2>/dev/null && chmod +x "$BIN"
fi
if [ ! -x "$BIN" ]; then
	BIN="/etc/storage/bin/vnt2/vnt2_cli"
	[ -x "$BIN" ] || /usr/bin/vnt2.sh ensure-cli >/dev/null 2>&1
fi
[ -x "$BIN" ] || {
	echo "vnt2_cli 不存在，请检查固件内置 vnt2_cli_mini.gz" >&2
	exit 1
}
exec "$BIN" "$@"
