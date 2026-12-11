<!DOCTYPE html>
<html>
<head>
<title><#Web_Title#> - VNT2客户端</title>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8">
<meta http-equiv="Pragma" content="no-cache">
<meta http-equiv="Expires" content="-1">

<link rel="shortcut icon" href="images/favicon.ico">
<link rel="icon" href="images/favicon.png">
<link rel="stylesheet" type="text/css" href="/bootstrap/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="/bootstrap/css/main.css">
<link rel="stylesheet" type="text/css" href="/bootstrap/css/engage.itoggle.css">

<script type="text/javascript" src="/jquery.js"></script>
<script type="text/javascript" src="/bootstrap/js/bootstrap.min.js"></script>
<script type="text/javascript" src="/bootstrap/js/engage.itoggle.min.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/itoggle.js"></script>
<script type="text/javascript" src="/client_function.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/help.js"></script>
<script type="text/javascript" src="/help_b.js"></script>
<style>
	.vnt2-sec { background:#e6e6e6 !important; color:#222 !important; text-align:left !important; font-weight:700; }
	.vnt2-pane { display:none; }
	.vnt2-pane textarea { height:116px !important; }
	.vnt2-pane.active { display:block; }
	.vnt2-tabs > li > a { cursor:pointer; }
	.vnt2-hint { color:#888; font-weight:400; }
</style>
<script>
var $j = jQuery.noConflict();
<% login_state_hook(); %>
$j(document).ready(function() {
	init_itoggle('vnt2_enable');
});
var VNT2_FIELDS = [
	{key:'subscription', type:'str'},
	{key:'config_name', type:'str'},
	{key:'network_code', type:'str'},
	{key:'server', type:'arr'},
	{key:'peer_address', type:'arr'},
	{key:'turn', type:'arr'},
	{key:'ip', type:'str'},
	{key:'password', type:'str'},
	{key:'device_name', type:'str'},
	{key:'device_id', type:'str'},
	{key:'tun_name', type:'str'},
	{key:'device_mode', type:'str'},
	{key:'mtu', type:'num'},
	{key:'outbound_interface', type:'str'},
	{key:'cert_mode', type:'str'},
	{key:'fingerprint', type:'str'},
	{key:'punch_model', type:'arr'},
	{key:'udp_stun', type:'arr'},
	{key:'tcp_stun', type:'arr'},
	{key:'compress', type:'bool'},
	{key:'fec', type:'bool'},
	{key:'rtx', type:'bool'},
	{key:'no_broadcast', type:'bool'},
	{key:'input', type:'arr'},
	{key:'output', type:'arr'},
	{key:'subnet_mapping', type:'arr'},
	{key:'auto_sync_subnet', type:'bool'},
	{key:'no_nat', type:'bool'},
	{key:'port_mapping', type:'arr'},
	{key:'allow_mapping', type:'bool'},
	{key:'allow_reverse_proxy', type:'bool'},
	{key:'dns', type:'arr'},
	{key:'tunnel_addr', type:'arr'},
	{key:'ctrl_port', type:'num'},
	{key:'allow_ikev2', type:'bool'},
	{key:'allow_wireguard', type:'bool'},
	{key:'event_script', type:'str'},
	{key:'no_punch', type:'bool'}
];

function vnt2_toml_get(key, type){
	var ta = document.form['scripts.vnt2.toml'];
	var text = ta ? ta.value : '';
	var re = new RegExp('^\\s*' + key + '\\s*=\\s*(.+)$', 'm');
	var m = text.match(re);
	if(!m) return (type === 'bool') ? false : (type === 'arr' ? [] : '');
	var val = m[1].replace(/\s*#.*$/, '').trim();
	if(type === 'bool') return val === 'true';
	if(type === 'str') return val.replace(/^["\']|["\']$/g, '');
	if(type === 'num') return val.replace(/[^\d.-]/g, '');
	if(type === 'arr'){
		var inner = val.replace(/^\[|\]$/g, '');
		var parts = [], cur = '', q = false;
		for(var i=0; i<inner.length; i++){
			var ch = inner.charAt(i);
			if(ch === '"' || ch === "'"){ q = !q; continue; }
			if(ch === ',' && !q){ parts.push(cur); cur = ''; continue; }
			cur += ch;
		}
		parts.push(cur);
		var out = [];
		for(var j=0; j<parts.length; j++){
			var p = parts[j].trim().replace(/^["\']|["\']$/g, '');
			if(p) out.push(p);
		}
		return out;
	}
	return '';
}

function vnt2_toml_set(key, type, value){
	var lines = [];
	var text = document.form['scripts.vnt2.toml'].value;
	var arr = text.split('\n');
	var re = new RegExp('^\\s*' + key + '\\s*=');
	var found = false;
	for(var i=0; i<arr.length; i++){
		if(re.test(arr[i])){
			if(!found){
				if(type === 'bool') lines.push(key + ' = ' + (value ? 'true' : 'false'));
				else if(type === 'arr'){
					var vs = [];
					for(var j=0; j<value.length; j++) vs.push('"' + value[j].replace(/"/g, '\\"') + '"');
					lines.push(key + ' = [' + vs.join(', ') + ']');
				}
				else if(type === 'num') lines.push(key + ' = ' + (value === '' ? '0' : value));
				else lines.push(key + ' = "' + String(value).replace(/"/g, '\\"') + '"');
				found = true;
			}
		} else lines.push(arr[i]);
	}
	if(!found && value !== '' && value !== false && !(type === 'arr' && value.length === 0)){
		if(type === 'bool') lines.push(key + ' = ' + (value ? 'true' : 'false'));
		else if(type === 'arr'){
			var vs2 = [];
			for(var k=0; k<value.length; k++) vs2.push('"' + value[k].replace(/"/g, '\\"') + '"');
			lines.push(key + ' = [' + vs2.join(', ') + ']');
		}
		else if(type === 'num') lines.push(key + ' = ' + value);
		else lines.push(key + ' = "' + String(value).replace(/"/g, '\\"') + '"');
	}
	document.form['scripts.vnt2.toml'].value = lines.join('\n');
}

function vnt2_fill_form(){
	for(var i=0; i<VNT2_FIELDS.length; i++){
		var f = VNT2_FIELDS[i];
		var el = document.form['v2_' + f.key];
		if(!el) continue;
		var v = vnt2_toml_get(f.key, f.type);
		if(f.type === 'arr') el.value = v.join('\n');
		else if(f.type === 'bool') el.checked = v;
		else el.value = v;
	}
}

function vnt2_gen_toml(){
	for(var i=0; i<VNT2_FIELDS.length; i++){
		var f = VNT2_FIELDS[i];
		var el = document.form['v2_' + f.key];
		if(!el) continue;
		var v;
		if(f.type === 'arr'){
			v = el.value.split('\n').map(function(s){return s.trim();}).filter(Boolean);
			if(v.length === 0) continue;
		}
		else if(f.type === 'bool'){ v = el.checked; }
		else {
			v = el.value.trim();
			if(v === '') continue;
		}
		vnt2_toml_set(f.key, f.type, v);
	}
}

function vnt2_tab(id){
	$j('.vnt2-pane').removeClass('active');
	$j('#' + id).addClass('active');
	$j('.vnt2-tabs > li').removeClass('active');
	$j('.vnt2-tabs > li[data-pane="' + id + '"]').addClass('active');
	try { sessionStorage.setItem('vnt2_tab', id); } catch(e) {}
}

function initial(){
	show_banner(2);
	show_menu(5, 36, 0);
	showmenu();
	show_footer();
	vnt2_fill_form();
	if (!login_safe())
		textarea_scripts_enabled(0);
	if (!document.form['scripts.vnt2.toml'].value)
		document.form['scripts.vnt2.toml'].value = '';
	trim_area('ta_log', 40000);
	trim_area('ta_weblog', 40000);
	auto_restart_if_needed();
	try {
		var t = sessionStorage.getItem('vnt2_tab');
		if (t) vnt2_tab(t);
	} catch(e) {}
}

function showmenu(){
	showhide_div('vntlink', found_app_vntcli());
}

function textarea_scripts_enabled(v){
	inputCtrl(document.form['scripts.vnt2.toml'], v);
}

function trim_area(id, max){
	var ta = document.getElementById(id);
	if (ta && ta.value.length > max)
		ta.value = ta.value.substring(ta.value.length - max);
}

function changeVnt2RunMode(){
	var mode = document.form.vnt2_run_mode.value;
	var cli = document.getElementsByName('vnt2_cli_variant')[0];
	var web = document.getElementsByName('vnt2_web_variant')[0];
	if(cli) cli.disabled = (mode === 'web');
	if(web) web.disabled = (mode !== 'web');
}

function applyRule(){
	try { sessionStorage.setItem('vnt2_need_restart', '1'); } catch (e) {}
	vnt2_gen_toml();
	showLoading();
	document.form.action_mode.value = " Apply ";
	document.form.current_page.value = "/Advanced_vnt2.asp";
	document.form.next_page.value = "";
	document.form.submit();
}

function auto_restart_if_needed(){
	try {
		if (sessionStorage.getItem('vnt2_need_restart') == '1') {
			sessionStorage.removeItem('vnt2_need_restart');
			$j.post('/apply.cgi', { 'action_mode': ' Restartvnt2 ' });
		}
	} catch (e) {}
}

function button_restartvnt2(){
	$j.post('/apply.cgi', { 'action_mode': ' Restartvnt2 ' });
	setTimeout(function(){ location.reload(); }, 5000);
}

function button_updatevnt2(){
	$j.post('/apply.cgi', { 'action_mode': ' Updatevnt2 ' });
	setTimeout(function(){ location.reload(); }, 15000);
}

function button_vnt2info(){
	$j.post('/apply.cgi', { 'action_mode': ' CMDvnt2info ' });
	setTimeout(function(){ location.reload(); }, 3500);
}

function clear_vnt2info(){
	$j.post('/apply.cgi', { 'action_mode': ' Clearvnt2Cmd ' });
	setTimeout(function(){ location.reload(); }, 1200);
}

function done_validating(action){
	refreshpage();
}
</script>
</head>

<body onload="initial();" onunLoad="return unload_body();">

<div class="wrapper">
	<div class="container-fluid" style="padding-right: 0px">
		<div class="row-fluid">
			<div class="span3"><center><div id="logo"></div></center></div>
			<div class="span9"><div id="TopBanner"></div></div>
		</div>
	</div>

	<div id="Loading" class="popup_bg"></div>
	<iframe name="hidden_frame" id="hidden_frame" src="" width="0" height="0" frameborder="0"></iframe>

	<form method="post" name="form" id="ruleForm" action="/start_apply.htm" target="hidden_frame">

	<input type="hidden" name="current_page" value="Advanced_vnt2.asp">
	<input type="hidden" name="next_page" value="">
	<input type="hidden" name="next_host" value="">
	<input type="hidden" name="sid_list" value="VNT2CLI;">
	<input type="hidden" name="group_id" value="">
	<input type="hidden" name="action_mode" value="">
	<input type="hidden" name="action_script" value="">

	<div class="container-fluid">
		<div class="row-fluid">
			<div class="span3">
				<div class="well sidebar-nav side_nav" style="padding: 0px;">
					<ul id="mainMenu" class="clearfix"></ul>
					<ul class="clearfix"><li><div id="subMenu" class="accordion"></div></li></ul>
				</div>
			</div>

			<div class="span9">
				<div class="row-fluid">
					<div class="span12">
						<div class="box well grad_colour_dark_blue">
							<h2 class="box_head round_top">VNT2客户端</h2>
							<div class="round_bottom">
							<div>
								<ul class="nav nav-tabs" style="margin-bottom: 10px;">
									<li id="vntlink" style="display:none"><a href="Advanced_vnt.asp">VNT客户端</a></li>
									<li class="active"><a href="Advanced_vnt2.asp">VNT2客户端</a></li>
								</ul>
							</div>
							<div class="row-fluid">
							<div id="tabMenu" class="submenuBlock"></div>

							<table width="100%" align="center" cellpadding="4" cellspacing="0" class="table">
								<tr>
									<th width="30%" style="border-top: 0 none;">启用 VNT2</th>
									<td style="border-top: 0 none;">
										<div class="main_itoggle">
										<div id="vnt2_enable_on_of">
											<input type="checkbox" id="vnt2_enable_fake" <% nvram_match_x("", "vnt2_enable", "1", "value=1 checked"); %><% nvram_match_x("", "vnt2_enable", "0", "value=0"); %> />
										</div>
										</div>
										<div style="position: absolute; margin-left: -10000px;">
											<input type="radio" value="1" name="vnt2_enable" id="vnt2_enable_1" class="input" <% nvram_match_x("", "vnt2_enable", "1", "checked"); %> /><#checkbox_Yes#>
											<input type="radio" value="0" name="vnt2_enable" id="vnt2_enable_0" class="input" <% nvram_match_x("", "vnt2_enable", "0", "checked"); %> /><#checkbox_No#>
										</div>
									</td>
									<td style="border-top: 0 none;">
										<input class="btn btn-success" style="width:100px" type="button" value="重启" onclick="button_restartvnt2()" />
										<input class="btn btn-info" style="width:100px" type="button" value="更新程序" onclick="button_updatevnt2()" />
									</td>
								</tr>
								<tr>
									<th style="border-top: 0 none;">当前版本</th>
									<td colspan="2" style="border-top: 0 none;"><% nvram_get_x("","vnt2_ver"); %>&nbsp;<span class="vnt2-hint">（内置 mini 版；更新程序会写入 /etc/storage/bin/vnt2）</span></td>
								</tr>
							</table>

							<ul class="nav nav-tabs vnt2-tabs">
								<li class="active" data-pane="pane-basic"><a onclick="vnt2_tab('pane-basic')">基本设置</a></li>
								<li data-pane="pane-adv"><a onclick="vnt2_tab('pane-adv')">高级设置</a></li>
								<li data-pane="pane-status"><a onclick="vnt2_tab('pane-status')">运行状态</a></li>
								<li data-pane="pane-log"><a onclick="vnt2_tab('pane-log')">运行日志</a></li>
								<li data-pane="pane-help"><a onclick="vnt2_tab('pane-help')">帮助说明</a></li>
							</ul>

							<!-- ================= 基本设置 ================= -->
							<div id="pane-basic" class="vnt2-pane active">
							<table width="100%" align="center" cellpadding="4" cellspacing="0" class="table">
								<tr><th colspan="2" class="vnt2-sec">运行模式与版本（先选择，再启用）</th></tr>
								<tr><th width="30%">运行模式</th><td>
									<select name="vnt2_run_mode" class="input-medium" onChange="changeVnt2RunMode();">
										<option value="cli" <% nvram_match_x("","vnt2_run_mode", "cli","selected"); %>>CLI 客户端（组网）</option>
										<option value="web" <% nvram_match_x("","vnt2_run_mode", "web","selected"); %>>Web 管理（vnt2_web）</option>
									</select>
									<span class="vnt2-hint">CLI/Web 互斥</span>
								</td></tr>
								<tr><th>CLI 版本</th><td>
									<select name="vnt2_cli_variant" class="input-medium">
										<option value="mini" <% nvram_match_x("","vnt2_cli_variant", "mini","selected"); %>>Mini 版（内置）</option>
										<option value="full" <% nvram_match_x("","vnt2_cli_variant", "full","selected"); %>>完整版（按需下载）</option>
									</select>
								</td></tr>
								<tr><th>Web 版本</th><td>
									<select name="vnt2_web_variant" class="input-medium">
										<option value="mini" <% nvram_match_x("","vnt2_web_variant", "mini","selected"); %>>Mini 版（内置）</option>
										<option value="full" <% nvram_match_x("","vnt2_web_variant", "full","selected"); %>>完整版（按需下载）</option>
									</select>
								</td></tr>
								<tr><th>Web 监听端口</th><td><input type="text" class="input-small" name="vnt2_web_port" value="<% nvram_get_x("","vnt2_web_port"); %>" /> 默认 19099</td></tr>
								<tr><th>Web 访问令牌</th><td><input type="text" class="input-xlarge" name="vnt2_web_token" value="<% nvram_get_x("","vnt2_web_token"); %>" /></td></tr>

								<tr><th colspan="2" class="vnt2-sec">订阅与网络标识</th></tr>
								<tr><th>订阅链接 subscription</th><td><input type="text" class="span12" name="v2_subscription" placeholder="vnt2://join/2/..." /></td></tr>
								<tr><th>配置名称 config_name</th><td><input type="text" class="input-xlarge" name="v2_config_name" /></td></tr>
								<tr><th>组网名称 * network_code</th><td><input type="text" class="input-xlarge" name="v2_network_code" /></td></tr>

								<tr><th colspan="2" class="vnt2-sec">服务器与直连节点</th></tr>
								<tr><th>服务器地址 * server<br><small>每行一个，如 quic://1.2.3.4:29872</small></th><td><textarea rows="2" class="span12" name="v2_server"></textarea></td></tr>
								<tr><th>直连节点 peer_address<br><small>每行一个</small></th><td><textarea rows="2" class="span12" name="v2_peer_address"></textarea></td></tr>
								<tr><th>指定中转 turn<br><small>每行一条：目标,中转虚拟IP</small></th><td><textarea rows="2" class="span12" name="v2_turn"></textarea></td></tr>

								<tr><th colspan="2" class="vnt2-sec">本机虚拟 IP 与网卡</th></tr>
								<tr><th>虚拟 IP ip<br><small>CIDR；纯 IP 默认 /24</small></th><td><input type="text" class="input-xlarge" name="v2_ip" placeholder="20.26.0.2/24" /></td></tr>
								<tr><th>设备名称 device_name</th><td><input type="text" class="input-xlarge" name="v2_device_name" /></td></tr>
								<tr><th>设备 ID device_id<br><small>留空自动生成</small></th><td><input type="text" class="input-xlarge" name="v2_device_id" /></td></tr>
								<tr><th>虚拟网卡名 tun_name</th><td><input type="text" class="input-xlarge" name="v2_tun_name" placeholder="vnt2-tun" /></td></tr>
								<tr><th>网卡模式 device_mode</th><td><select name="v2_device_mode" class="input-xlarge"><option value="">默认(tun)</option><option value="tun">tun</option><option value="tap">tap</option><option value="no">no</option></select></td></tr>
								<tr><th>MTU mtu</th><td><input type="text" class="input-small" name="v2_mtu" placeholder="1380" /></td></tr>

								<tr><th colspan="2" class="vnt2-sec">安全 / 加密</th></tr>
								<tr><th>组网密码 password</th><td><input type="text" class="input-xlarge" name="v2_password" /></td></tr>
								<tr><th>证书校验 cert_mode<br><small>skip / standard</small></th><td><input type="text" class="input-xlarge" name="v2_cert_mode" placeholder="skip" /></td></tr>
								<tr><th>证书指纹 fingerprint<br><small>仅 finger 模式</small></th><td><input type="text" class="input-xlarge" name="v2_fingerprint" /></td></tr>
							</table>
							<center><input class="btn btn-primary" style="width: 219px" type="button" value="<#CTL_apply#>" onclick="applyRule()" /></center>
							</div>

							<!-- ================= 高级设置 ================= -->
							<div id="pane-adv" class="vnt2-pane">
							<table width="100%" align="center" cellpadding="4" cellspacing="0" class="table">
								<tr><th colspan="2" class="vnt2-sec">P2P 打洞控制</th></tr>
								<tr><th width="30%">打洞模式 punch_model<br><small>每行一条：目标,IPv4Udp/IPv4Tcp</small></th><td><textarea rows="2" class="span12" name="v2_punch_model"></textarea></td></tr>
								<tr><th>UDP STUN udp_stun<br><small>每行一个</small></th><td><textarea rows="2" class="span12" name="v2_udp_stun"></textarea></td></tr>
								<tr><th>TCP STUN tcp_stun<br><small>每行一个</small></th><td><textarea rows="2" class="span12" name="v2_tcp_stun"></textarea></td></tr>
								<tr><th>关闭 P2P 打洞 no_punch</th><td><input type="checkbox" name="v2_no_punch" value="1" /></td></tr>

								<tr><th colspan="2" class="vnt2-sec">传输优化</th></tr>
								<tr><th>压缩 (LZ4) compress</th><td><input type="checkbox" name="v2_compress" value="1" /></td></tr>
								<tr><th>FEC 前向纠错 fec</th><td><input type="checkbox" name="v2_fec" value="1" /></td></tr>
								<tr><th>QUIC 优化传输 rtx</th><td><input type="checkbox" name="v2_rtx" value="1" /></td></tr>
								<tr><th>关闭广播/组播 no_broadcast</th><td><input type="checkbox" name="v2_no_broadcast" value="1" /></td></tr>

								<tr><th colspan="2" class="vnt2-sec">点对网 / 路由</th></tr>
								<tr><th>访问远端网段 input<br><small>每行：目标CIDR,出口虚拟IP</small></th><td><textarea rows="2" class="span12" name="v2_input" placeholder="192.168.3.0/24,20.26.0.3"></textarea></td></tr>
								<tr><th>上报网段 output<br><small>0.0.0.0/0 表示全部</small></th><td><textarea rows="2" class="span12" name="v2_output" placeholder="192.168.2.0/24"></textarea></td></tr>
								<tr><th>网段映射 subnet_mapping<br><small>每行：映射CIDR,真实CIDR</small></th><td><textarea rows="2" class="span12" name="v2_subnet_mapping"></textarea></td></tr>
								<tr><th>自动同步节点子网 auto_sync_subnet</th><td><input type="checkbox" name="v2_auto_sync_subnet" value="1" /></td></tr>
								<tr><th>关闭内置 NAT no_nat</th><td><input type="checkbox" name="v2_no_nat" value="1" /></td></tr>

								<tr><th colspan="2" class="vnt2-sec">端口映射 / 无网卡模式</th></tr>
								<tr><th>端口映射 port_mapping<br><small>每行：tcp://0.0.0.0:8080-20.26.0.3-192.168.3.10:80</small></th><td><textarea rows="2" class="span12" name="v2_port_mapping"></textarea></td></tr>
								<tr><th>允许作为映射出口 allow_mapping</th><td><input type="checkbox" name="v2_allow_mapping" value="1" /></td></tr>
								<tr><th>允许服务端反代 allow_reverse_proxy</th><td><input type="checkbox" name="v2_allow_reverse_proxy" value="1" /></td></tr>

								<tr><th colspan="2" class="vnt2-sec">出口网卡 / DNS / 本地监听</th></tr>
								<tr><th>出口网卡 outbound_interface<br><small>AP 模式留空</small></th><td><input type="text" class="input-xlarge" name="v2_outbound_interface" /></td></tr>
								<tr><th>网卡 DNS dns<br><small>每行一个 IPv4</small></th><td><textarea rows="2" class="span12" name="v2_dns"></textarea></td></tr>
								<tr><th>隧道监听地址 tunnel_addr<br><small>每行一个 ip:port</small></th><td><textarea rows="2" class="span12" name="v2_tunnel_addr"></textarea></td></tr>
								<tr><th>控制端口 ctrl_port</th><td><input type="text" class="input-small" name="v2_ctrl_port" placeholder="11233" /></td></tr>

								<tr><th colspan="2" class="vnt2-sec">互通与服务信任</th></tr>
								<tr><th>允许 IKEv2 客户端 allow_ikev2</th><td><input type="checkbox" name="v2_allow_ikev2" value="1" /></td></tr>
								<tr><th>允许 WireGuard 客户端 allow_wireguard</th><td><input type="checkbox" name="v2_allow_wireguard" value="1" /></td></tr>
								<tr><th>事件脚本 event_script</th><td><input type="text" class="span12" name="v2_event_script" /></td></tr>

								<tr><th colspan="2" class="vnt2-sec">TOML 原文（高级；手动改动会覆盖上方表单）</th></tr>
								<tr><td colspan="2">
									<a href="javascript:spoiler_toggle('scripts.vnt2')"><span>点此编辑 /etc/storage/vnt2.toml</span></a>
									<div id="scripts.vnt2" style="display:none;">
										<textarea rows="6" wrap="off" spellcheck="false" maxlength="209715" class="span12" name="scripts.vnt2.toml" style="font-family:'Courier New'; font-size:12px;"><% nvram_dump("scripts.vnt2.toml",""); %></textarea>
									</div>
								</td></tr>
							</table>
							<center><input class="btn btn-primary" style="width: 219px" type="button" value="<#CTL_apply#>" onclick="applyRule()" /></center>
							</div>

							<!-- ================= 运行状态 ================= -->
							<div id="pane-status" class="vnt2-pane">
								<div class="alert" style="margin: 10px;">
									<b>进程状态</b>
									<a class="btn btn-small" href="javascript:button_vnt2info()">获取状态 (vnt2_ctrl info)</a>
									<a class="btn btn-small" href="javascript:clear_vnt2info()">清空</a>
									<textarea rows="10" readonly="readonly" wrap="off" class="span12" style="font-family:'Courier New'; font-size:12px;" name="sta" id="sta"><% nvram_dump("vnt2_cmd.log",""); %></textarea>
								</div>
								<div class="alert" style="margin: 10px;">
									<b>Web 管理</b>
									<input class="btn btn-success" type="button" value="启动/重启 Web" onclick="$j.post('/apply.cgi', { 'action_mode': ' Restartvnt2web ' }); setTimeout(function(){location.reload();},6000);" />
									<input class="btn btn-danger" type="button" value="停止 Web" onclick="$j.post('/apply.cgi', { 'action_mode': ' Stopvnt2web ' }); setTimeout(function(){location.reload();},4000);" />
									<input class="btn" type="button" value="Web 状态" onclick="$j.post('/apply.cgi', { 'action_mode': ' CMDvnt2webinfo ' }); setTimeout(function(){location.reload();},3500);" />
									<input class="btn btn-primary" type="button" value="打开 VNT2 Web" onclick="window.open('/tmp/vnt2_web.url','_blank');" />
									<textarea rows="8" readonly="readonly" class="span12" style="font-family:'Courier New';font-size:12px;"><% nvram_dump("vnt2_web_cmd.log",""); %></textarea>
								</div>
								<div class="alert" style="margin: 10px;">
									<b>CF Web 备用入口</b><br>
									<span class="vnt2-hint">当前短码：<% nvram_dump("vnt_cf_code",""); %>　当前 URL：<% nvram_dump("vnt_cf_url",""); %></span><br>
									<input class="btn" type="button" value="从日志同步" onclick="$j.post('/apply.cgi', { 'action_mode': ' VNTCFsync ' }); setTimeout(function(){location.reload();},5000);" />
									<input class="btn" type="button" value="应用到设备 ID" onclick="$j.post('/apply.cgi', { 'action_mode': ' VNTCFapply ' }); setTimeout(function(){location.reload();},3000);" />
									<input class="btn" type="button" value="短码解码" onclick="$j.post('/apply.cgi', { 'action_mode': ' VNTCFdecode ' }); setTimeout(function(){location.reload();},3000);" />
									<input class="btn btn-danger" type="button" value="清空映射" onclick="$j.post('/apply.cgi', { 'action_mode': ' ClearVNTCFLog ' }); setTimeout(function(){location.reload();},1500);" />
								</div>
							</div>

							<!-- ================= 运行日志 ================= -->
							<div id="pane-log" class="vnt2-pane">
								<div class="alert" style="margin: 10px;">
									<b>CLI 日志 /tmp/vnt2.log（末尾 40000 字符）</b>
									<textarea rows="12" readonly="readonly" wrap="off" class="span12" style="font-family:'Courier New'; font-size:12px;" id="ta_log"><% nvram_dump("vnt2.log",""); %></textarea>
								</div>
								<div class="alert" style="margin: 10px;">
									<b>Web 日志 /tmp/vnt2_web.log</b>
									<textarea rows="10" readonly="readonly" wrap="off" class="span12" style="font-family:'Courier New'; font-size:12px;" id="ta_weblog"><% nvram_dump("vnt2_web.log",""); %></textarea>
								</div>
							</div>

							<!-- ================= 帮助说明 ================= -->
							<div id="pane-help" class="vnt2-pane">
								<div class="alert alert-info" style="margin: 10px;">
									<p>VNT2 是 VNT 2.x 的组网客户端，与 1.x 的参数不兼容。配置写入 <code>/etc/storage/vnt2.toml</code>，点“应用”后自动重启进程。</p>
									<p>最少需要 <code>network_code</code> 与 <code>server</code>；虚拟 IP 留空由服务端分配。CLI 与 Web 模式互斥。</p>
									<p>CLI 版本建议 Mini（内置）；完整版与 Web 完整版按需下载到 <code>/etc/storage/bin/vnt2</code>。</p>
									<p>运行状态页的“获取状态”会执行 <code>vnt2_ctrl info</code>；日志页只读显示当前日志。</p>
								</div>
							</div>

							</div>
						</div>
					</div>
				</div>
			</div>
		</div>
	</div>
	</div>
	</form>

	<div id="footer"></div>
</div>
</body>
</html>
