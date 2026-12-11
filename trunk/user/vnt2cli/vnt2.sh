#!/bin/sh
#
# VNT2 (vnt2_cli / vnt2_cli_mini / vnt2_web_mini / vnt2_web) 客户端管理脚本
# 配置文件: /etc/storage/vnt2.toml
# 二进制下载: vnt-dev/vnt 官方 release zip
#

VNT2_ENABLE="$(nvram get vnt2_enable)"
VNT2_BIN="$(nvram get vnt2_bin)"
VNT2_RUN_MODE="$(nvram get vnt2_run_mode)"
[ -z "$VNT2_RUN_MODE" ] && VNT2_RUN_MODE="cli"
VNT2_CLI_VARIANT="$(nvram get vnt2_cli_variant)"
[ -z "$VNT2_CLI_VARIANT" ] && VNT2_CLI_VARIANT="mini"
VNT2_WEB_VARIANT="$(nvram get vnt2_web_variant)"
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

# rc/autostart.sh 存在裸调用 /usr/bin/vnt2.sh，旧行为只打印用法导致不自启
[ -z "$1" ] && set -- start

logg() {
	echo "$(date +'%Y-%m-%d %H:%M:%S'): $1" >> "$VNT2_LOG"
	logger -t "【VNT2】" "$1"
}

conf_get() {
	[ -f "$VNT2_CONF" ] || return
	sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*//p" "$VNT2_CONF" | head -1 \
		| sed 's/[[:space:]]*#.*$//; s/^"//; s/"$//; s/[[:space:]]*$//'
}

cli_version() {
	[ -x "$1" ] || return
	"$1" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1
}

find_cli() {
	case "$VNT2_CLI_VARIANT" in
		mini) set -- "$VNT2_BIN" /etc/storage/bin/vnt2/vnt2_cli_mini /usr/bin/vnt2_cli_mini /etc/storage/bin/vnt2/vnt2_cli /usr/bin/vnt2_cli /tmp/vnt2/vnt2_cli_mini /tmp/vnt2/vnt2_cli ;;
		*) set -- "$VNT2_BIN" /etc/storage/bin/vnt2/vnt2_cli /usr/bin/vnt2_cli /etc/storage/bin/vnt2/vnt2_cli_mini /usr/bin/vnt2_cli_mini /tmp/vnt2/vnt2_cli /tmp/vnt2/vnt2_cli_mini ;;
	esac
	for p in "$@"; do
		[ -n "$p" ] && [ -x "$p" ] && { echo "$p"; return; }
	done
}

find_ctrl() {
	cli="$(find_cli)"
	[ -n "$cli" ] || return
	d="$(dirname "$cli")"
	if [ -x "$d/vnt2_ctrl" ]; then echo "$d/vnt2_ctrl"
	elif [ -x /usr/bin/vnt2_ctrl ]; then echo /usr/bin/vnt2_ctrl
	elif [ -x /etc/storage/bin/vnt2/vnt2_ctrl ]; then echo /etc/storage/bin/vnt2/vnt2_ctrl
	fi
}

find_web() {
	case "$VNT2_WEB_VARIANT" in
		full) set -- /etc/storage/bin/vnt2/vnt2_web /usr/bin/vnt2_web /etc/storage/bin/vnt2/vnt2_web_mini /usr/bin/vnt2_web_mini ;;
		*) set -- /etc/storage/bin/vnt2/vnt2_web_mini /usr/bin/vnt2_web_mini /etc/storage/bin/vnt2/vnt2_web /usr/bin/vnt2_web ;;
	esac
	for p in "$@"; do
		[ -n "$p" ] && [ -x "$p" ] && { echo "$p"; return; }
	done
}

tag_now() {
	tag="$(curl -sIL -o /dev/null -w '%{url_effective}' "https://github.com/$VNT2_REPO/releases/latest" 2>/dev/null | sed 's|.*/tag/||')"
	case "$tag" in v[0-9]*) ;; *) tag="" ;; esac
	if [ -z "$tag" ]; then
		tag="$(wget -qO- --no-check-certificate -T 5 -t 2 --user-agent "$VNT2_UA" "https://api.github.com/repos/$VNT2_REPO/releases/latest" 2>/dev/null | grep '"tag_name"' | head -1 | sed 's/.*"tag_name": *"//; s/".*//')"
	fi
}

download_vnt2_files() {
	tag="$1"; shift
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
		curl -fLk --connect-timeout 10 --max-time 60 -o "$zip" "${proxy}${url}" && break
		wget --no-check-certificate -T 10 -t 2 -O "$zip" "${proxy}${url}" && break
		rm -f "$zip"
	done
	[ -s "$zip" ] || { logg "下载失败，请手动下载 $url"; return 1; }
	for name in "$@"; do
		if unzip -o -j "$zip" "$name" -d /tmp/vnt2bin >/dev/null 2>&1; then
			chmod +x "/tmp/vnt2bin/$name" 2>/dev/null
			mv -f "/tmp/vnt2bin/$name" "$dir/$name"
			logg "已安装 $name 到 $dir"
		else
			logg "解压 $name 失败"
		fi
	done
	rm -f "$zip"
	nvram set vnt2_bin="$dir/$(find_cli | xargs basename 2>/dev/null)"
	return 0
}

vnt2_rules() {
	[ "$(conf_get device_mode)" = "no" ] && return
	tun="$(conf_get tun_name)"
	[ -z "$tun" ] && tun="vnt2-tun"
	iptables -C INPUT -i "$tun" -j ACCEPT 2>/dev/null || iptables -I INPUT -i "$tun" -j ACCEPT 2>/dev/null
	if [ "$(conf_get no_nat)" != "true" ]; then
		iptables -C FORWARD -i "$tun" -o "$tun" -j ACCEPT 2>/dev/null || iptables -I FORWARD -i "$tun" -o "$tun" -j ACCEPT 2>/dev/null
		iptables -C FORWARD -i "$tun" -j ACCEPT 2>/dev/null || iptables -I FORWARD -i "$tun" -j ACCEPT 2>/dev/null
		iptables -t nat -C POSTROUTING -o "$tun" -j MASQUERADE 2>/dev/null || iptables -t nat -I POSTROUTING -o "$tun" -j MASQUERADE 2>/dev/null
	fi
}

vnt2_web_rules() {
	iptables -C INPUT -p tcp --dport "$VNT2_WEB_PORT" -j ACCEPT 2>/dev/null || iptables -I INPUT -p tcp --dport "$VNT2_WEB_PORT" -j ACCEPT 2>/dev/null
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
	[ -z "\`pidof vnt2_cli vnt2_cli_mini\`" ] && logger -t "进程守护" "VNT2客户端 进程掉线" && eval "$scriptfilepath start &" && sed -Ei '/【VNT2】|^$/d' /tmp/script/_opt_script_check #【VNT2】
	OSC
}

vnt2_restart_delay() {
	sleep 10
	[ "$(nvram get vnt2_enable)" = "1" ] || exit 0
	renum="$(nvram get vnt2_renum)"
	case "$renum" in ''|*[!0-9]*) renum=0 ;; esac
	renum=`expr $renum + 1`
	nvram set vnt2_renum="$renum"
	if [ "$renum" -gt 3 ] ; then
		logg "连续启动失败 ${renum} 次，停止自动重试，请检查配置"
		exit 0
	fi
	"$scriptfilepath" start &
}

web_running() { [ -n "$(pidof vnt2_web_mini vnt2_web 2>/dev/null)" ]; }

start_vnt2() {
	[ "$VNT2_ENABLE" = "1" ] || exit 1
	if web_running; then logg "Web 管理模式正在运行，CLI 模式与 Web 模式互斥"; exit 1; fi
	if [ ! -s "$VNT2_CONF" ]; then
		logg "配置文件 $VNT2_CONF 不存在，请先在 VNT2 页面保存配置"
		exit 1
	fi
	cli="$(find_cli)"
	if [ -z "$cli" ]; then
		logg "未找到 ${VNT2_CLI_VARIANT} CLI，开始在线下载..."
		tag_now
		[ -z "$tag" ] && tag="$VNT2_FALLBACK_TAG"
		case "$VNT2_CLI_VARIANT" in mini) download_vnt2_files "$tag" vnt2_cli_mini || exit 1 ;; *) download_vnt2_files "$tag" vnt2_cli || exit 1 ;; esac
		cli="$(find_cli)"
		[ -z "$cli" ] && exit 1
	fi
	killall vnt2_cli vnt2_cli_mini 2>/dev/null
	sleep 1
	conf="$VNT2_CONF"
	outif="$(conf_get outbound_interface)"
	if [ -n "$outif" ] ; then
		if [ "$(nvram get sw_mode)" = "3" ] || [ ! -d "/sys/class/net/${outif}" ] ; then
			conf=/tmp/vnt2-effective.toml
			sed 's|^[[:space:]]*outbound_interface[[:space:]]*=.*|# &  # AP/网卡无效，已忽略|' "$VNT2_CONF" > "$conf"
			logg "AP 模式或网卡 ${outif} 不可用，已忽略 outbound_interface"
		fi
	fi
	logg "启动 ${cli} --conf ${conf}"
	echo "${cli} --conf ${conf}" > /tmp/vnt2.cmd
	mkdir -p /tmp/.config
	( cd /tmp && HOME=/tmp XDG_CONFIG_HOME=/tmp/.config "$cli" --conf "$conf" >>"$VNT2_LOG" 2>&1 & )
	sleep 4
	if [ -n "$(pidof vnt2_cli vnt2_cli_mini 2>/dev/null)" ]; then
		nvram set vnt2_ver="$(cli_version "$cli")"
		nvram set vnt2_renum=0
		date +%s > "$VNT2_TIME"
		logg "运行成功，版本 $(nvram get vnt2_ver)"
		vnt2_rules
		vnt2_keep
	else
		logg "运行失败，请检查 $VNT2_LOG 和配置内容，10 秒后自动重试"
		vnt2_restart_delay &
	fi
	exit 0
}

stop_vnt2() {
	logg "正在关闭 vnt2_cli..."
	sed -Ei '/【VNT2】|^$/d' /tmp/script/_opt_script_check 2>/dev/null
	killall vnt2_cli vnt2_cli_mini 2>/dev/null
	sleep 1
	[ -n "$(pidof vnt2_cli vnt2_cli_mini 2>/dev/null)" ] && killall -9 vnt2_cli vnt2_cli_mini 2>/dev/null
	tun="$(conf_get tun_name)"
	[ -z "$tun" ] && tun="vnt2-tun"
	for t in "$tun" vnt2-tun; do
		iptables -D INPUT -i "$t" -j ACCEPT 2>/dev/null
		iptables -D FORWARD -i "$t" -o "$t" -j ACCEPT 2>/dev/null
		iptables -D FORWARD -i "$t" -j ACCEPT 2>/dev/null
		iptables -t nat -D POSTROUTING -o "$t" -j MASQUERADE 2>/dev/null
	done
	[ -z "$(pidof vnt2_cli vnt2_cli_mini 2>/dev/null)" ] && logg "已关闭"
	return 0
}

update_vnt2() {
	tag_now
	[ -z "$tag" ] && { logg "无法获取最新版本"; exit 1; }
	case "$VNT2_CLI_VARIANT" in mini) name=vnt2_cli_mini ;; *) name=vnt2_cli ;; esac
	download_vnt2_files "$tag" "$name" vnt2_ctrl || exit 1
	"$scriptfilepath" restart &
	exit 0
}

start_web() {
	if [ -n "$(pidof vnt2_cli vnt2_cli_mini 2>/dev/null)" ]; then echo "CLI 模式正在运行，请先停止 CLI"; exit 1; fi
	web="$(find_web)"
	if [ -z "$web" ]; then
		tag_now; [ -z "$tag" ] && tag="$VNT2_FALLBACK_TAG"
		case "$VNT2_WEB_VARIANT" in full) name=vnt2_web ;; *) name=vnt2_web_mini ;; esac
		download_vnt2_files "$tag" "$name" || exit 1
		web="$(find_web)"
	fi
	[ -z "$web" ] && { echo "未找到 Web 程序"; exit 1; }
	killall vnt2_web_mini vnt2_web 2>/dev/null; sleep 1
	mkdir -p /tmp/.config
	( cd /tmp && HOME=/tmp XDG_CONFIG_HOME=/tmp/.config "$web" --addr "0.0.0.0:$VNT2_WEB_PORT" --token "$VNT2_WEB_TOKEN" --conf "$VNT2_CONF" >>"$VNT2_WEB_LOG" 2>&1 & )
	vnt2_web_rules
	sleep 3
	echo "Web UI: http://$(nvram get lan_ipaddr):$VNT2_WEB_PORT/?token=$VNT2_WEB_TOKEN" > "$VNT2_WEB_URL"
	logg "VNT2 Web 已启动：$web"
	cat "$VNT2_WEB_URL"
}

stop_web() {
	killall vnt2_web_mini vnt2_web 2>/dev/null
	sleep 1
	vnt2_web_rules_del
	rm -f "$VNT2_WEB_URL"
	logg "VNT2 Web 已停止"
}

web_info() {
	if web_running; then
		echo "状态: 运行中"
		cat "$VNT2_WEB_URL" 2>/dev/null
		tail -20 "$VNT2_WEB_LOG" 2>/dev/null
	else
		echo "状态: 未运行"
	fi
}

versions() {
	echo "VNT2 CLI Full:  $(cli_version /usr/bin/vnt2_cli 2>/dev/null || echo 未安装)"
	echo "VNT2 CLI Mini:  $(cli_version /usr/bin/vnt2_cli_mini 2>/dev/null || echo 未安装)"
	echo "VNT2 CTRL:      $(cli_version /usr/bin/vnt2_ctrl 2>/dev/null || echo 未安装)"
	echo "VNT2 WEB MINI:  $(cli_version /usr/bin/vnt2_web_mini 2>/dev/null || echo 未安装)"
	echo "VNT2 WEB FULL:  $(cli_version /usr/bin/vnt2_web 2>/dev/null || echo 未安装)"
}

cli_help() {
	case "$1" in mini) bin="$(find_cli)"; [ -x /usr/bin/vnt2_cli_mini ] && bin=/usr/bin/vnt2_cli_mini ;; *) bin=/usr/bin/vnt2_cli ;; esac
	[ -x "$bin" ] && "$bin" --help 2>&1 || echo "未安装：$bin"
}

web_help() {
	case "$1" in full) bin=/usr/bin/vnt2_web ;; *) bin=/usr/bin/vnt2_web_mini ;; esac
	[ -x "$bin" ] && "$bin" --help 2>&1 || echo "未安装：$bin"
}

vnt2_info() {
	: > "$VNT2_CMD"
	if [ -z "$(pidof vnt2_cli vnt2_cli_mini 2>/dev/null)" ]; then
		echo "vnt2_cli 未运行" >> "$VNT2_CMD"
		exit 0
	fi
	echo "版本: $(cli_version "$(find_cli)")" >> "$VNT2_CMD"
	echo "启动参数: $(cat /tmp/vnt2.cmd 2>/dev/null)" >> "$VNT2_CMD"
	now="$(date +%s)"; start="$(cat "$VNT2_TIME" 2>/dev/null || echo 0)"; sec=$((now-start)); [ "$sec" -lt 0 ] && sec=0
	echo "已运行: $((sec/86400))天 $(printf '%02d:%02d:%02d' $((sec%86400/3600)) $((sec%3600/60)) $((sec%60)))" >> "$VNT2_CMD"
	ctrl="$(find_ctrl)"
	if [ -n "$ctrl" ]; then
		echo "--- vnt2_ctrl info ---" >> "$VNT2_CMD"
		ctrl_port="$(conf_get ctrl_port)"
		case "$ctrl_port" in ''|*[!0-9]*) ctrl_port="" ;; esac
		{ if [ -n "$ctrl_port" ]; then cd /tmp && "$ctrl" -p "$ctrl_port" info; else cd /tmp && "$ctrl" info; fi; } >> "$VNT2_CMD" 2>&1
	else
		echo "未找到 vnt2_ctrl，无法获取组网详情" >> "$VNT2_CMD"
	fi
}

case "$1" in
	start) [ "$VNT2_RUN_MODE" = "web" ] && start_web || start_vnt2 ;;
	stop) stop_vnt2 ;;
	restart) stop_vnt2; stop_web; sleep 1; [ "$VNT2_RUN_MODE" = "web" ] && start_web || start_vnt2 ;;
	update) update_vnt2 ;;
	info) vnt2_info ;;
	web-start) start_web ;;
	web-stop) stop_web ;;
	web-restart) stop_web; start_web ;;
	web-update) tag_now; [ -z "$tag" ] && tag="$VNT2_FALLBACK_TAG"; case "$2" in full) download_vnt2_files "$tag" vnt2_web ;; *) download_vnt2_files "$tag" vnt2_web_mini ;; esac ;;
	web-info) web_info ;;
	versions) versions ;;
	cli-help) cli_help "$2" ;;
	web-help) web_help "$2" ;;
	*) echo "用法: $0 {start|stop|restart|update|info|web-start|web-stop|web-restart|web-update|web-info|versions|cli-help full|mini|web-help mini|full}" ;;
esac
