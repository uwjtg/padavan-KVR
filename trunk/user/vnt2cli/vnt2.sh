#!/bin/sh
#
# VNT2 WEB 模式管理脚本（完整版 vnt2_web 独占）
# 配置文件: /etc/storage/vnt2.toml
# 二进制下载: vnt-dev/vnt 官方 release zip（不 UPX）
#

VNT2_ENABLE="$(nvram get vnt2_enable)"
VNT2_CONF="/etc/storage/vnt2.toml"
VNT2_LOG="/tmp/vnt2.log"
VNT2_CMD="/tmp/vnt2_cmd.log"
VNT2_TIME="/tmp/vnt2_time"
VNT2_WEB_LOG="/tmp/vnt2_web.log"
VNT2_WEB_URL="/tmp/vnt2_web.url"
VNT2_WEB_PORT="$(nvram get vnt2_web_port)"
[ -z "$VNT2_WEB_PORT" ] && VNT2_WEB_PORT=19099
VNT2_WEB_TOKEN="$(nvram get vnt2_web_token)"
[ -z "$VNT2_WEB_TOKEN" ] && VNT2_WEB_TOKEN="a147258369"
VNT2_REPO="vnt-dev/vnt"
VNT2_ASSET="vnt2-mipsel-unknown-linux-musl"
VNT2_FALLBACK_TAG="v2.0.13"
VNT2_UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36"
VNT2_PROXYS="$(nvram get github_proxy)"
[ -z "$VNT2_PROXYS" ] && VNT2_PROXYS=" "
scriptfilepath="$(cd "$(dirname "$0")"; pwd)/$(basename "$0")"

# rc/autostart.sh 存在裸调用 /usr/bin/vnt2.sh，空参数等价 start
[ -z "$1" ] && set -- start

logg() {
	echo "$(date +'%Y-%m-%d %H:%M:%S'): $1" >> "$VNT2_LOG"
	logger -t "【VNT2】" "$1"
}

web_access_ip() {
	ip="$(nvram get wan_ipaddr 2>/dev/null)"
	case "$ip" in ''|0.0.0.0) ip="$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}')" ;; esac
	case "$ip" in ''|0.0.0.0) ip="$(nvram get lan_ipaddr 2>/dev/null)" ;; esac
	echo "$ip"
}

web_version() {
	[ -x "$1" ] || return
	HOME=/tmp XDG_CONFIG_HOME=/tmp/.config "$1" --version 2>/dev/null \
		| grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1
}

find_web() {
	for p in /usr/bin/vnt2_web /etc/storage/bin/vnt2/vnt2_web /tmp/vnt2/vnt2_web; do
		[ -x "$p" ] && { echo "$p"; return; }
	done
}

tag_now() {
	tag="$(curl -sIL -o /dev/null -w '%{url_effective}' "https://github.com/$VNT2_REPO/releases/latest" 2>/dev/null | sed 's|.*/tag/||')"
	case "$tag" in v2.*) ;; *) tag="" ;; esac
	if [ -z "$tag" ]; then
		tag="$(wget -qO- --no-check-certificate -T 5 -t 2 --user-agent "$VNT2_UA" "https://api.github.com/repos/$VNT2_REPO/releases/latest" 2>/dev/null \
			| grep '"tag_name"' | head -1 | sed 's/.*"tag_name": *"//; s/".*//')"
	fi
	case "$tag" in v2.*) ;; *) tag="" ;; esac
}

download_web() {
	tag="$1"
	[ -n "$tag" ] || tag="$VNT2_FALLBACK_TAG"
	dir="/etc/storage/bin/vnt2"
	avail="$(check_disk_size /etc/storage 2>/dev/null)"
	case "$avail" in ''|*[!0-9]*) avail=0 ;; esac
	if [ "$avail" -lt 7 ]; then
		dir="/tmp/vnt2"
		logg "/etc/storage 可用空间 ${avail}M，程序改放 ${dir}（重启后需重新下载）"
	fi
	mkdir -p "$dir" /tmp/vnt2bin
	zip="/tmp/vnt2.zip"
	url="https://github.com/$VNT2_REPO/releases/download/$tag/$VNT2_ASSET-$tag.zip"
	for proxy in $VNT2_PROXYS; do
		logg "下载 ${proxy}${url}"
		curl -fLk --connect-timeout 10 -o "$zip" "${proxy}${url}" && break
		wget --no-check-certificate -T 10 -t 2 -O "$zip" "${proxy}${url}" && break
		rm -f "$zip"
	done
	[ -s "$zip" ] || { logg "下载失败，请手动下载 $url"; return 1; }
	if unzip -o -j "$zip" vnt2_web -d /tmp/vnt2bin >/dev/null 2>&1; then
		chmod +x /tmp/vnt2bin/vnt2_web
		mv -f /tmp/vnt2bin/vnt2_web "$dir/vnt2_web"
		logg "已安装 vnt2_web 到 $dir"
	else
		logg "解压 vnt2_web 失败"
	fi
	rm -f "$zip"
	[ -x "$dir/vnt2_web" ]
}

download_cli() {
	tag="$1"
	[ -n "$tag" ] || tag="$VNT2_FALLBACK_TAG"
	dir="/etc/storage/bin/vnt2"
	avail="$(check_disk_size /etc/storage 2>/dev/null)"
	case "$avail" in ''|*[!0-9]*) avail=0 ;; esac
	[ "$avail" -ge 7 ] || { logg "/etc/storage 空间不足（${avail}M），无法下载 vnt2_cli"; return 1; }
	mkdir -p "$dir" /tmp/vnt2bin
	zip="/tmp/vnt2.zip"
	url="https://github.com/$VNT2_REPO/releases/download/$tag/$VNT2_ASSET-$tag.zip"
	for proxy in $VNT2_PROXYS; do
		logg "下载 vnt2_cli：${proxy}${url}"
		curl -fLk --connect-timeout 10 -o "$zip" "${proxy}${url}" && break
		wget --no-check-certificate -T 10 -t 2 -O "$zip" "${proxy}${url}" && break
		rm -f "$zip"
	done
	[ -s "$zip" ] || { logg "vnt2_cli 下载失败"; return 1; }
	if unzip -o -j "$zip" vnt2_cli -d /tmp/vnt2bin >/dev/null 2>&1; then
		chmod +x /tmp/vnt2bin/vnt2_cli
		mv -f /tmp/vnt2bin/vnt2_cli "$dir/vnt2_cli"
		logg "已安装 vnt2_cli 到 $dir"
	else
		logg "解压 vnt2_cli 失败"
	fi
	rm -f "$zip"
	[ -x "$dir/vnt2_cli" ]
}

ensure_cli() {
	[ -x /etc/storage/bin/vnt2/vnt2_cli ] && return 0
	[ -f /usr/bin/vnt2_cli_mini.gz ] && return 0
	tag_now
	download_cli "$tag"
}

web_running() {
	[ -n "$(pidof vnt2_web 2>/dev/null)" ]
}

vnt2_web_rules() {
	iptables -C INPUT -p tcp --dport "$VNT2_WEB_PORT" -j ACCEPT 2>/dev/null \
		|| iptables -I INPUT -p tcp --dport "$VNT2_WEB_PORT" -j ACCEPT 2>/dev/null
}

vnt2_web_rules_del() {
	while iptables -C INPUT -p tcp --dport "$VNT2_WEB_PORT" -j ACCEPT 2>/dev/null; do
		iptables -D INPUT -p tcp --dport "$VNT2_WEB_PORT" -j ACCEPT 2>/dev/null
	done
}

vnt2_keep() {
	[ -s /tmp/script/_opt_script_check ] || return
	sed -Ei '/【VNT2】|^$/d' /tmp/script/_opt_script_check
	cat >> "/tmp/script/_opt_script_check" <<-OSC
	[ -z "\`pidof vnt2_web\`" ] && logger -t "进程守护" "VNT2 Web 掉线" && eval "$scriptfilepath start &" && sed -Ei '/【VNT2】|^$/d' /tmp/script/_opt_script_check #【VNT2】
	iptables -C INPUT -p tcp --dport $VNT2_WEB_PORT -j ACCEPT 2>/dev/null || iptables -I INPUT -p tcp --dport $VNT2_WEB_PORT -j ACCEPT 2>/dev/null #【VNT2】
	OSC
}

start_web() {
	[ "$VNT2_ENABLE" = "1" ] || { logg "vnt2_enable 未开启"; exit 1; }
	web="$(find_web)"
	if [ -z "$web" ]; then
		logg "未找到完整版 vnt2_web，开始在线下载..."
		tag_now
		download_web "$tag" || exit 1
		web="$(find_web)"
	fi
	[ -n "$web" ] || { logg "未找到 Web 程序"; exit 1; }
	ensure_cli || exit 1
	[ -s "$VNT2_CONF" ] || logg "警告：$VNT2_CONF 不存在，Web 可能无法组网"
	killall vnt2_web 2>/dev/null
	sleep 1
	vnt2_web_rules
	mkdir -p /tmp/.config
	( cd /tmp && HOME=/tmp XDG_CONFIG_HOME=/tmp/.config "$web" \
		--addr "0.0.0.0:$VNT2_WEB_PORT" \
		--token "$VNT2_WEB_TOKEN" \
		--conf "$VNT2_CONF" >>"$VNT2_WEB_LOG" 2>&1 & )
	sleep 4
	if web_running; then
		nvram set vnt2_ver="$(web_version "$web")"
		date +%s > "$VNT2_TIME"
		echo "Web UI: http://$(web_access_ip):$VNT2_WEB_PORT/?token=$VNT2_WEB_TOKEN" > "$VNT2_WEB_URL"
		logg "VNT2 Web 已启动：$web，端口 $VNT2_WEB_PORT"
		vnt2_keep
		cat "$VNT2_WEB_URL"
	else
		logg "VNT2 Web 启动失败，请检查 $VNT2_WEB_LOG"
		exit 1
	fi
}

stop_web() {
	logg "正在关闭 vnt2_web..."
	sed -Ei '/【VNT2】|^$/d' /tmp/script/_opt_script_check 2>/dev/null
	killall vnt2_web 2>/dev/null
	sleep 1
	[ -n "$(pidof vnt2_web 2>/dev/null)" ] && killall -9 vnt2_web 2>/dev/null
	vnt2_web_rules_del
	rm -f "$VNT2_WEB_URL"
	logg "VNT2 Web 已停止"
}

update_web() {
	tag_now
	[ -z "$tag" ] && { logg "无法获取最新版本"; exit 1; }
	download_web "$tag" || exit 1
	"$scriptfilepath" restart &
}

web_info() {
	: > "$VNT2_CMD"
	if web_running; then
		echo "状态: 运行中" >> "$VNT2_CMD"
		echo "PID: $(pidof vnt2_web)" >> "$VNT2_CMD"
		now="$(date +%s)"; start="$(cat "$VNT2_TIME" 2>/dev/null || echo 0)"; sec=$((now-start))
		[ "$sec" -lt 0 ] && sec=0
		echo "已运行: $((sec/86400))天 $(printf '%02d:%02d:%02d' $((sec%86400/3600)) $((sec%3600/60)) $((sec%60)))" >> "$VNT2_CMD"
	else
		echo "状态: 未运行" >> "$VNT2_CMD"
	fi
	web="$(find_web)"
	echo "程序: ${web:-未安装}" >> "$VNT2_CMD"
	echo "版本: $(web_version "$web" 2>/dev/null)" >> "$VNT2_CMD"
	echo "端口: $VNT2_WEB_PORT" >> "$VNT2_CMD"
	echo "配置文件: $VNT2_CONF" >> "$VNT2_CMD"
	cat "$VNT2_WEB_URL" 2>/dev/null >> "$VNT2_CMD"
	tail -20 "$VNT2_WEB_LOG" 2>/dev/null >> "$VNT2_CMD"
}

case "$1" in
	start) start_web ;;
	stop) stop_web ;;
	restart) stop_web; sleep 1; start_web ;;
	update) update_web ;;
	info) web_info ;;
	ensure-cli) ensure_cli ;;
	*) echo "用法: $0 {start|stop|restart|update|info|ensure-cli}" ;;
esac
