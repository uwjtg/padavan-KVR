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
<script>
var $j = jQuery.noConflict();
<% login_state_hook(); %>
$j(document).ready(function() {
	init_itoggle('vnt2_enable');
});
var VNT2_FIELDS = [
	{key:'network_code', type:'str'},
	{key:'server', type:'arr', hint:'每行一个，如 quic://1.2.3.4:29872'},
	{key:'peer_address', type:'arr'},
	{key:'ip', type:'str'},
	{key:'password', type:'str'},

	{key:'device_name', type:'str'},
	{key:'device_id', type:'str'},
	{key:'tun_name', type:'str'},
	{key:'outbound_interface', type:'str'},
	{key:'mtu', type:'num'},
	{key:'ctrl_port', type:'num'},
	{key:'output', type:'arr', hint:'上报给其他节点的网段，每行一个；0.0.0.0/0 表示全部'},
	{key:'input', type:'arr', hint:'访问远端网段，每行一个：网段,对端虚拟IP'},
	{key:'subnet_mapping', type:'arr'},
	{key:'dns', type:'arr'},
	{key:'udp_stun', type:'arr'},
	{key:'tcp_stun', type:'arr'},
	{key:'tunnel_addr', type:'arr'},
	{key:'port_mapping', type:'arr'},
	{key:'device_mode', type:'str'},
	{key:'cert_mode', type:'str'},
	{key:'auto_sync_subnet', type:'bool'},
	{key:'no_nat', type:'bool'},
	{key:'no_punch', type:'bool'},
	{key:'compress', type:'bool'},
	{key:'fec', type:'bool'},
	{key:'no_broadcast', type:'bool'},
	{key:'allow_mapping', type:'bool'},
	{key:'allow_reverse_proxy', type:'bool'},
	{key:'rtx', type:'bool'}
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
		var parts = inner.split(',');
		var out = [];
		for(var i=0; i<parts.length; i++){
			var p = parts[i].trim().replace(/^["\']|["\']$/g, '');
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
			if(v.length === 0) continue;  /* 空数组保留原 TOML，不用空列表覆盖 */
		}
		else if(f.type === 'bool'){
			v = el.checked;
		}
		else {
			v = el.value.trim();
			if(v === '') continue;       /* 空字符串保留原 TOML */
		}
		vnt2_toml_set(f.key, f.type, v);
	}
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
 	auto_restart_if_needed();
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
	document.form.action_mode.value = " Updatevnt2 ";
	showLoading();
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
	<input type="hidden" name="vnt2_run_mode" value="<% nvram_get_x("", "vnt2_run_mode"); %>">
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
							<div class="alert alert-info" style="margin: 10px;">
							<p>VNT2 是 VNT 2.x 的组网客户端（vnt2_cli），与 1.x 的配置、参数不兼容。<br>
							这里直接编辑 TOML 配置文件（相当于 <code>vnt2_cli --conf /etc/storage/vnt2.toml</code>），应用后会自动重启进程。<br>
							最少需要 <code>network_code</code>、<code>server</code> 两项，示例见下方配置框。</p>
							</div>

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
											<input type="radio" value="1" name="vnt2_enable" id="vnt2_enable_1" class="input" value="1" <% nvram_match_x("", "vnt2_enable", "1", "checked"); %> /><#checkbox_Yes#>
											<input type="radio" value="0" name="vnt2_enable" id="vnt2_enable_0" class="input" value="0" <% nvram_match_x("", "vnt2_enable", "0", "checked"); %> /><#checkbox_No#>
										</div>
									</td>
									<td style="border-top: 0 none;">
										<input class="btn btn-success" style="width:100px" type="button" value="重启" onclick="button_restartvnt2()" />
										<input class="btn btn-info" style="width:100px" type="button" value="更新程序" onclick="button_updatevnt2()" />
									</td>
								</tr>
								<tr>
									<th style="border-top: 0 none;">当前版本</th>
									<td colspan="2" style="border-top: 0 none;"><% nvram_get_x("","vnt2_ver"); %>&nbsp;<span style="color:#888;">（程序会自动下载到 /etc/storage/bin/vnt2，也可在固件中预置）</span></td>
								</tr>
								<tr><th colspan="3" style="border-top:0 none;background:#e6e6e6;color:#333;">基础设置（填写后点“应用”自动生成 TOML）</th></tr>
								<tr><th>组网名称 (network_code)</th><td colspan="2"><input type="text" class="input-xlarge" name="v2_network_code" /></td></tr>
								<tr><th>服务器地址（每行一个）<br><small>如 quic://1.2.3.4:29872 或 vnts2.example.com:29872</small></th><td colspan="2"><textarea rows="2" class="span12" name="v2_server"></textarea></td></tr>
								<tr><th>虚拟 IP (ip)<br><small>多服务器时必须指定；单服务器可留空由服务端分配</small></th><td colspan="2"><input type="text" class="input-xlarge" name="v2_ip" placeholder="20.26.0.2/24" /></td></tr>
								<tr><th>加密密码 (password)</th><td colspan="2"><input type="text" class="input-xlarge" name="v2_password" /></td></tr>
								<tr><th colspan="3" style="background:#e6e6e6;color:#333;">网卡与设备</th></tr>
								<tr><th>虚拟网卡名</th><td colspan="2"><input type="text" class="input-xlarge" name="v2_tun_name" placeholder="vnt2-tun" /></td></tr>
								<tr><th>设备名称</th><td colspan="2"><input type="text" class="input-xlarge" name="v2_device_name" /></td></tr>
								<tr><th>设备 ID<br><small>留空自动生成</small></th><td colspan="2"><input type="text" class="input-xlarge" name="v2_device_id" /></td></tr>
								<tr><th>网卡模式</th><td colspan="2"><select name="v2_device_mode" class="input-xlarge"><option value="">默认(tun)</option><option value="tun">tun</option><option value="tap">tap</option><option value="no">no</option></select></td></tr>
								<tr><th>MTU</th><td colspan="2"><input type="text" class="input-small" name="v2_mtu" placeholder="1380" /></td></tr>
								<tr><th>出口网卡名<br><small>AP 模式留空，避免绑定失败</small></th><td colspan="2"><input type="text" class="input-xlarge" name="v2_outbound_interface" /></td></tr>
								<tr><th colspan="3" style="background:#e6e6e6;color:#333;">子网路由（点对网）</th></tr>
								<tr><th>上报网段 (output)<br><small>本机网段发布给其他节点；0.0.0.0/0 表示全部</small></th><td colspan="2"><textarea rows="2" class="span12" name="v2_output" placeholder="192.168.2.0/24"></textarea></td></tr>
								<tr><th>访问远端网段 (input)<br><small>格式：网段,对端虚拟IP</small></th><td colspan="2"><textarea rows="2" class="span12" name="v2_input" placeholder="192.168.3.0/24,20.26.0.3"></textarea></td></tr>
								<tr><th>网段映射 (subnet_mapping)<br><small>格式：映射网段,真实网段</small></th><td colspan="2"><textarea rows="2" class="span12" name="v2_subnet_mapping"></textarea></td></tr>
								<tr><th>自动同步节点子网</th><td colspan="2"><input type="checkbox" name="v2_auto_sync_subnet" value="1" /></td></tr>
								<tr><th>关闭内置 NAT<br><small>勾选后需自行配置防火墙转发</small></th><td colspan="2"><input type="checkbox" name="v2_no_nat" value="1" /></td></tr>
								<tr><th colspan="3" style="background:#e6e6e6;color:#333;">传输与高级</th></tr>
								<tr><th>直连节点 (peer_address)<br><small>每行一个</small></th><td colspan="2"><textarea rows="2" class="span12" name="v2_peer_address"></textarea></td></tr>
								<tr><th>关闭 P2P 打洞</th><td><input type="checkbox" name="v2_no_punch" value="1" /></td></tr>
								<tr><th>压缩 (LZ4)</th><td><input type="checkbox" name="v2_compress" value="1" /></td></tr>
								<tr><th>FEC 前向纠错</th><td><input type="checkbox" name="v2_fec" value="1" /></td></tr>
								<tr><th>QUIC 优化传输</th><td><input type="checkbox" name="v2_rtx" value="1" /></td></tr>
								<tr><th>隧道 DNS<br><small>每行一个，仅 IPv4</small></th><td colspan="2"><textarea rows="2" class="span12" name="v2_dns"></textarea></td></tr>
								<tr><th>STUN 服务器 (UDP)<br><small>每行一个</small></th><td colspan="2"><textarea rows="2" class="span12" name="v2_udp_stun"></textarea></td></tr>
								<tr><th>STUN 服务器 (TCP)<br><small>每行一个</small></th><td colspan="2"><textarea rows="2" class="span12" name="v2_tcp_stun"></textarea></td></tr>
								<tr><th>控制端口 (ctrl_port)</th><td colspan="2"><input type="text" class="input-small" name="v2_ctrl_port" placeholder="11233" /></td></tr>
								<tr><th>证书校验<br><small>skip / standard</small></th><td colspan="2"><input type="text" class="input-xlarge" name="v2_cert_mode" placeholder="skip" /></td></tr>
								<tr><th>端口映射<br><small>每行一个：tcp://0.0.0.0:8080-20.26.0.3-192.168.3.10:80</small></th><td colspan="2"><textarea rows="2" class="span12" name="v2_port_mapping"></textarea></td></tr>
								<tr><th>允许作为端口映射出口</th><td><input type="checkbox" name="v2_allow_mapping" value="1" /></td></tr>
								<tr><th>允许服务端反代</th><td><input type="checkbox" name="v2_allow_reverse_proxy" value="1" /></td></tr>
								<tr><th>关闭广播/组播转发</th><td><input type="checkbox" name="v2_no_broadcast" value="1" /></td></tr>
								<tr><th colspan="3" style="background:#e6e6e6;color:#333;">TOML 原文（高级；手动改动会覆盖上方表单）</th></tr>
								<tr>
									<td colspan="3" style="border-top: 0 none;">
										<i class="icon-hand-right"></i> <a href="javascript:spoiler_toggle('scripts.vnt2')"><span>点此编辑 /etc/storage/vnt2.toml 配置文件</span></a>
										<div id="scripts.vnt2" style="display:none;">
											<textarea rows="16" wrap="off" spellcheck="false" maxlength="209715" class="span12" name="scripts.vnt2.toml" style="font-family:'Courier New'; font-size:12px; height: 260px;"><% nvram_dump("scripts.vnt2.toml",""); %></textarea>
											<div><span style="color:#ff8100;">示例：</span><pre style="font-size:12px;">network_code = "123456"
server = ["vnt2.rustvnt.com:29872"]

# 同一虚拟网络的所有设备必须一致；不是 Web token
password = ""

device_mode = "tun"          # tun / tap / no
device_name = "r3g"
tun_name = "vnt2-tun"        # 路由器上建议固定，防火墙规则按此名称放行
ip = "10.26.0.2"             # 可留空由服务端分配

# 需要把路由器下面的网段带到虚拟网络时（R3G 本身当出口）：
# output = ["192.168.2.0/24"]
# 需要访问其它节点下面的网段时：
# input = ["192.168.3.0/24,10.26.0.3"]
# 端口映射：
# port_mapping = ["tcp://0.0.0.0:8080-10.26.0.3-192.168.3.10:80"]

compress = false
fec = false
no_punch = false
</pre></div>
										</div>
									</td>
								</tr>
								<tr><th colspan="3" style="background:#e6e6e6;color:#333;">运行模式与版本（CLI/Web 互斥）</th></tr>
								<tr><th>运行模式</th><td colspan="2"><select name="vnt2_run_mode" class="input-medium" onChange="changeVnt2RunMode();"><option value="cli" <% nvram_match_x("","vnt2_run_mode", "cli","selected"); %>>CLI 客户端（组网）</option><option value="web" <% nvram_match_x("","vnt2_run_mode", "web","selected"); %>>Web 管理（vnt2_web）</option></select><span style="color:#888;">先选模式，再启用；CLI/Web 互斥</span></td></tr>
								<tr><th>Web 版本</th><td colspan="2"><select name="vnt2_web_variant" class="input-medium"><option value="mini" <% nvram_match_x("", "vnt2_web_variant", "mini", "selected"); %>>Mini 版（内置/可升级）</option><option value="full" <% nvram_match_x("", "vnt2_web_variant", "full", "selected"); %>>完整版（按需下载）</option></select></td></tr>
								<tr><th>Web 监听端口</th><td colspan="2"><input type="text" class="input-small" name="vnt2_web_port" value="<% nvram_get_x("","vnt2_web_port"); %>" /> 默认 19099</td></tr>
								<tr><th>Web 访问令牌</th><td colspan="2"><input type="text" class="input-xlarge" name="vnt2_web_token" value="<% nvram_get_x("","vnt2_web_token"); %>" /></td></tr>
								<tr><th>Web 管理</th><td colspan="2"><input class="btn btn-success" type="button" value="启动/重启 Web" onclick="$j.post('/apply.cgi', { 'action_mode': ' Restartvnt2web ' }); setTimeout(function(){location.reload();},6000);" /> <input class="btn btn-danger" type="button" value="停止 Web" onclick="$j.post('/apply.cgi', { 'action_mode': ' Stopvnt2web ' }); setTimeout(function(){location.reload();},4000);" /> <input class="btn" type="button" value="Web 状态" onclick="$j.post('/apply.cgi', { 'action_mode': ' CMDvnt2webinfo ' }); setTimeout(function(){location.reload();},3500);" /> <input class="btn btn-primary" type="button" value="打开 VNT2 Web" onclick="window.open('/tmp/vnt2_web.url','_blank');" /></td></tr>
								<tr><th>版本参数说明</th><td colspan="2"><textarea rows="6" readonly="readonly" class="span12" style="font-family:'Courier New';font-size:12px;"><% nvram_dump("vnt2_web_cmd.log",""); %></textarea><br><span style="color:#888;">启动参数：vnt2_web_mini/full --addr 0.0.0.0:19099 --token a147258369 --conf /etc/storage/vnt2.toml；当前版本 mini/full 参数相同，后续以各自 --help 输出为准。</span></td></tr>
								<tr><th>CF Web 备用入口</th><td colspan="2"><span style="color:#888;">当前短码：<% nvram_dump("vnt_cf_code",""); %>　当前 URL：<% nvram_dump("vnt_cf_url",""); %></span><br><input class="btn" type="button" value="从日志同步" onclick="$j.post('/apply.cgi', { 'action_mode': ' VNTCFsync ' }); setTimeout(function(){location.reload();},5000);" /> <input class="btn" type="button" value="应用到设备 ID" onclick="$j.post('/apply.cgi', { 'action_mode': ' VNTCFapply ' }); setTimeout(function(){location.reload();},3000);" /> <input class="btn" type="button" value="短码解码" onclick="$j.post('/apply.cgi', { 'action_mode': ' VNTCFdecode ' }); setTimeout(function(){location.reload();},3000);" /> <input class="btn btn-danger" type="button" value="清空映射" onclick="$j.post('/apply.cgi', { 'action_mode': ' ClearVNTCFLog ' }); setTimeout(function(){location.reload();},3000);" /><br><textarea rows="4" readonly="readonly" class="span12" style="font-family:'Courier New';font-size:12px;"><% nvram_dump("vnt_cf_cmd.log",""); %></textarea><br><span style="color:#888;">短码只作为 VNT1/VNT2 设备 ID，真实 URL 保存在 /etc/storage/vnt_cf_registry.tsv。</span></td></tr>
								<tr>
									<td colspan="3" style="border-top: 0 none;">
										<br />
										<center><input class="btn btn-primary" style="width: 219px" type="button" value="<#CTL_apply#>" onclick="applyRule()" /></center>
									</td>
								</tr>
							</table>

							<div class="alert" style="margin: 10px;">
								<b>运行状态</b>
								<a class="btn btn-small" href="javascript:button_vnt2info()">获取状态 (vnt2_ctrl info)</a>
								<a class="btn btn-small" href="javascript:clear_vnt2info()">清空</a>
								<textarea rows="10" readonly="readonly" wrap="off" class="span12" style="font-family:'Courier New'; font-size:12px;" name="sta" id="sta"><% nvram_dump("vnt2_cmd.log",""); %></textarea>
							</div>

							<div class="alert" style="margin: 10px;">
								<b>运行日志 /tmp/vnt2.log（最多显示末尾 40000 字符）</b>
								<textarea rows="10" readonly="readonly" wrap="off" class="span12" style="font-family:'Courier New'; font-size:12px;" id="ta_log"><% nvram_dump("vnt2.log",""); %></textarea>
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
