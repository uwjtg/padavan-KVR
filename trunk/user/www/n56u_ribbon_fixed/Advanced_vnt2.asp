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

function initial(){
	show_banner(2);
	show_menu(5, 36, 0);
	showmenu();
	show_footer();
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

function applyRule(){
	try { sessionStorage.setItem('vnt2_need_restart', '1'); } catch (e) {}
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
