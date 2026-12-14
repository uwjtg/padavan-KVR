<!DOCTYPE html>
<html>
<head>
<title><#Web_Title#> - VNT2 Web 管理</title>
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
/* VNT2 WEB 页面专用样式，仅作用于 #vnt2_app 内元素 */
#vnt2_app {
	--vnt2-bg: transparent;
	--vnt2-card: rgba(26, 31, 38, .94);
	--vnt2-card-soft: rgba(255, 255, 255, .06);
	--vnt2-text: #e5e7eb;
	--vnt2-muted: #98a2b3;
	--vnt2-line: rgba(255, 255, 255, .12);
	--vnt2-primary: #58a6ff;
	--vnt2-primary-soft: rgba(88, 166, 255, .14);
	--vnt2-danger: #ff7b72;
	--vnt2-success: #4ade80;
	--vnt2-shadow: 0 12px 30px rgba(0, 0, 0, .38);
	--vnt2-inset: inset 0 1px 0 rgba(255, 255, 255, .06), inset 0 -1px 0 rgba(0, 0, 0, .5);
	background: transparent;
	border-radius: 0;
	padding: 4px 0 0;
	color: var(--vnt2-text);
	font-size: 13px;
	line-height: 1.55;
	color-scheme: dark;
}
#vnt2_app *, #vnt2_app *:before, #vnt2_app *:after { -webkit-box-sizing: border-box; box-sizing: border-box; }
#vnt2_app a { color: var(--vnt2-primary); text-decoration: none; }
#vnt2_app a:hover { text-decoration: underline; }
#vnt2_app .vnt2-hero { display: flex; align-items: flex-end; justify-content: space-between; gap: 12px; flex-wrap: wrap; margin: 0 0 16px; }
#vnt2_app .vnt2-eyebrow { color: var(--vnt2-primary); font-size: 11px; font-weight: 800; letter-spacing: .08em; }
#vnt2_app .vnt2-hero h1 { margin: 2px 0 4px; font-size: 23px; line-height: 1.2; color: #f8fafc; }
#vnt2_app .vnt2-hero p { margin: 0; color: var(--vnt2-muted); }
#vnt2_app .vnt2-hero-status { display: flex; align-items: center; gap: 8px; }
#vnt2_app .vnt2-tabs { display: flex; flex-wrap: nowrap; gap: 6px; margin: 0 0 16px; padding: 6px; background: rgba(0, 0, 0, .22); border-radius: 16px; box-shadow: var(--vnt2-inset); width: max-content; max-width: 100%; overflow-x: auto; -webkit-overflow-scrolling: touch; }
#vnt2_app .vnt2-tab { display: inline-block; border: 0; border-radius: 10px; padding: 7px 16px; color: #cbd5e1; background: rgba(255, 255, 255, .06); box-shadow: 0 2px 8px rgba(0, 0, 0, .35); cursor: pointer; font: inherit; font-weight: 800; white-space: nowrap; transition: background .15s, color .15s, box-shadow .15s; }
#vnt2_app .vnt2-tab:hover { color: var(--vnt2-primary); text-decoration: none; }
#vnt2_app .vnt2-tab.active { color: var(--vnt2-primary); background: rgba(88, 166, 255, .14); box-shadow: var(--vnt2-inset); }
#vnt2_app .vnt2-panel { display: none; animation: vnt2Fade .18s ease-in; }
#vnt2_app .vnt2-panel.active { display: block; }
@keyframes vnt2Fade { from { opacity: .4; } to { opacity: 1; } }
#vnt2_app .vnt2-grid { display: flex; flex-wrap: wrap; gap: 16px; align-items: stretch; }
#vnt2_app .vnt2-card { flex: 1 1 340px; min-width: 280px; background: var(--vnt2-card); border: 1px solid var(--vnt2-line); border-radius: 16px; box-shadow: var(--vnt2-shadow); padding: 18px 20px; margin-bottom: 16px; }
#vnt2_app .vnt2-card.wide { flex-basis: 100%; }
#vnt2_app .vnt2-card h3 { margin: 0 0 13px; font-size: 15px; font-weight: 800; color: #f8fafc; }
#vnt2_app .vnt2-card h3 .vnt2-sub { font-size: 12px; font-weight: 500; color: var(--vnt2-muted); margin-left: 8px; }
#vnt2_app .vnt2-kv { width: 100%; border-collapse: collapse; }
#vnt2_app .vnt2-kv th, #vnt2_app .vnt2-kv td { padding: 8px 6px; border-bottom: 1px solid var(--vnt2-line); text-align: left; vertical-align: top; }
#vnt2_app .vnt2-kv tr:last-child th, #vnt2_app .vnt2-kv tr:last-child td { border-bottom: 0; }
#vnt2_app .vnt2-kv th { width: 32%; color: var(--vnt2-muted); font-weight: 700; white-space: nowrap; }
#vnt2_app .vnt2-kv td { color: #dbe7f3; word-break: break-all; }
#vnt2_app .vnt2-badge { display: inline-block; padding: 3px 11px; border-radius: 999px; font-size: 12px; font-weight: 800; background: rgba(255, 255, 255, .08); color: #98a2b3; }
#vnt2_app .vnt2-badge.on { background: rgba(74, 222, 128, .16); color: var(--vnt2-success); }
#vnt2_app .vnt2-badge.off { background: rgba(255, 123, 114, .16); color: #ffb3bb; }
#vnt2_app .vnt2-badge.info { background: var(--vnt2-primary-soft); color: var(--vnt2-primary); }
#vnt2_app .vnt2-actions { display: flex; flex-wrap: wrap; gap: 9px; margin-top: 13px; }
#vnt2_app .vnt2-btn { border: 0; border-radius: 10px; background: rgba(255, 255, 255, .07); color: #dbe7f3; padding: 8px 15px; font: inherit; font-weight: 800; cursor: pointer; box-shadow: 0 4px 12px rgba(0, 0, 0, .35); transition: filter .15s, color .15s; }
#vnt2_app .vnt2-btn:hover { color: var(--vnt2-primary); text-decoration: none; }
#vnt2_app .vnt2-btn.primary { background: #1f6feb; color: #fff; box-shadow: 0 8px 18px rgba(31, 111, 235, .3); }
#vnt2_app .vnt2-btn.primary:hover { color: #fff; filter: brightness(1.08); }
#vnt2_app .vnt2-btn.success { background: #238636; color: #fff; box-shadow: 0 8px 18px rgba(35, 134, 54, .25); }
#vnt2_app .vnt2-btn.success:hover { color: #fff; }
#vnt2_app .vnt2-btn.danger { background: rgba(255, 123, 114, .12); color: #ffb3bb; }
#vnt2_app .vnt2-btn.danger:hover { color: #ffb3bb; }
#vnt2_app .vnt2-btn.small { padding: 5px 11px; font-size: 12px; }
#vnt2_app .vnt2-hint { margin: 10px 0 0; color: var(--vnt2-muted); font-size: 12px; }
#vnt2_app .vnt2-note { border-radius: 10px; padding: 10px 13px; margin: 0 0 13px; background: rgba(88, 166, 255, .12); color: #cfe3ff; border-left: 3px solid var(--vnt2-primary); font-size: 12px; }
#vnt2_app .vnt2-note.warn { background: rgba(229, 169, 58, .12); color: #f0c77a; border-left-color: #e5a93a; }
#vnt2_app .vnt2-field { margin: 0 0 13px; }
#vnt2_app .vnt2-field label { display: block; margin-bottom: 5px; color: #cbd5e1; font-weight: 800; }
#vnt2_app .vnt2-field small { display: block; color: var(--vnt2-muted); font-weight: 400; }
#vnt2_app .vnt2-input { width: 100%; max-width: 460px; height: 34px; padding: 6px 10px; border: 0; border-radius: 9px; font: inherit; color: #e5e7eb; background: #11161d; box-shadow: inset 0 1px 3px rgba(0,0,0,.55), 0 0 0 1px rgba(255,255,255,.07); }
#vnt2_app .vnt2-input:focus { outline: 2px solid rgba(88, 166, 255, .45); }
#vnt2_app .vnt2-code { font-family: 'Courier New', Consolas, monospace; font-size: 12px !important; line-height: 1.5 !important; }
#vnt2_app textarea.vnt2-code { width: 100%; height: 320px; min-height: 180px; resize: vertical; padding: 11px 13px; border: 0; border-radius: 10px; background: #11161d; color: #e5e7eb; box-shadow: var(--vnt2-inset); }
#vnt2_app textarea.vnt2-log { width: 100%; height: 260px; min-height: 120px; resize: vertical; padding: 12px 13px; border: 0; border-radius: 10px; background: #0d1117; color: #dbe7f3; box-shadow: inset 0 0 0 1px rgba(255,255,255,.06); }
#vnt2_app .vnt2-switch-row { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
#vnt2_app .vnt2-toggle-label { font-weight: 800; color: #cbd5e1; }
#vnt2_app .vnt2-help h4 { margin: 18px 0 6px; color: var(--vnt2-primary); font-size: 14px; }
#vnt2_app .vnt2-help h4:first-child { margin-top: 0; }
#vnt2_app .vnt2-help p, #vnt2_app .vnt2-help li { color: #b6c2d2; }
#vnt2_app .vnt2-help code { background: rgba(255, 255, 255, .08); border-radius: 5px; padding: 1px 5px; font-family: 'Courier New', monospace; }
@media (max-width: 767px) {
	#vnt2_app { padding: 13px; }
	#vnt2_app .vnt2-card { padding: 14px; min-width: 0; }
	#vnt2_app .vnt2-hero h1 { font-size: 20px; }
}
</style>
<script>
var $j = jQuery.noConflict();
<% login_state_hook(); %>
$j(document).ready(function() {
	init_itoggle('vnt2_enable');
	$j('#vnt2_app .vnt2-tab').click(function() {
		var name = $j(this).attr('data-tab');
		$j('#vnt2_app .vnt2-tab').removeClass('active');
		$j('#vnt2_app .vnt2-panel').removeClass('active');
		$j(this).addClass('active');
		$j('#vnt2_panel_' + name).addClass('active');
		try { sessionStorage.setItem('vnt2_active_tab', name); } catch (e) {}
		return false;
	});
	var tab = 'overview';
	try { tab = sessionStorage.getItem('vnt2_active_tab') || 'overview'; } catch (e) {}
	if (!$j('#vnt2_tab_' + tab).length) tab = 'overview';
	$j('#vnt2_tab_' + tab).click();
});

function initial(){
	show_banner(2);
	show_menu(5, 36, 0);
	showmenu();
	show_footer();
	if (!login_safe())
		textarea_scripts_enabled(0);
	trim_area('vnt2_log', 40000);
	trim_area('vnt2_web_log', 40000);
	trim_area('vnt2_cmd_log', 40000);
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
	showLoading();
	document.form.action_mode.value = " Apply ";
	document.form.current_page.value = "/Advanced_vnt2.asp";
	document.form.next_page.value = "";
	document.form.submit();
}

function applyAndRestart(){
	try { sessionStorage.setItem('vnt2_need_restart', '1'); } catch (e) {}
	applyRule();
}

function auto_restart_if_needed(){
	try {
		if (sessionStorage.getItem('vnt2_need_restart') == '1') {
			sessionStorage.removeItem('vnt2_need_restart');
			$j.post('/apply.cgi', {'action_mode': ' Restartvnt2 '});
		}
	} catch (e) {}
}

function vnt2_action(mode, delay){
	$j.post('/apply.cgi', {'action_mode': mode});
	if (delay > 0)
		setTimeout(function(){ location.reload(); }, delay);
}

function button_restartvnt2(){ vnt2_action(' Restartvnt2 ', 5000); }
function button_stopvnt2(){ vnt2_action(' Stopvnt2web ', 4000); }
function button_updatevnt2(){ vnt2_action(' Updatevnt2 ', 15000); }
function button_vnt2info(){ vnt2_action(' CMDvnt2info ', 3500); }
function button_clearvnt2info(){ vnt2_action(' Clearvnt2Cmd ', 1200); }
function button_ding_stop(){ vnt2_action(' StopCFReport ', 3000); }
function button_ding_restart(){ vnt2_action(' RestartCFReport ', 5000); }
function button_ding_test(){ vnt2_action(' TestDingPush ', 4000); }
function button_ding_once(){ vnt2_action(' DingPushNow ', 4000); }

function save_ding_webhook(){
	var wh = $j('#cfreport_ding_webhook_input').val();
	var sec = $j('#cfreport_ding_secret_input').val();
	$j.post('/apply.cgi', {
		action_mode: ' SaveDingWebhook ',
		cfreport_ding_webhook: wh,
		cfreport_ding_secret: sec
	}).always(function(){ location.reload(); });
}

function vnt2_web_url(){
	var portInput = document.form['vnt2_web_port'];
	var port = (portInput && portInput.value) ? portInput.value : '19099';
	var tokenInput = document.getElementById('vnt2_web_token_view');
	var token = (tokenInput && tokenInput.value) ? tokenInput.value : 'a147258369';
	var host = location.hostname || '192.168.31.48';
	return 'http://' + host + ':' + port + '/?token=' + encodeURIComponent(token);
}

function open_vnt2_web(){
	var url = vnt2_web_url();
	var win = window.open(url, '_blank');
	if (!win) location.href = url;
}

function toggle_token(btn){
	var input = document.getElementById('vnt2_web_token_view');
	if (!input) return;
	if (input.type === 'password') {
		input.type = 'text';
		btn.value = '隐藏';
	} else {
		input.type = 'password';
		btn.value = '显示';
	}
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
	<input type="hidden" name="sid_list" value="VNT2CLI;CFREPORT;">
	<input type="hidden" name="cfreport_enable" value="1">
	<input type="hidden" name="group_id" value="">
	<input type="hidden" name="action_mode" value="">
	<input type="hidden" name="action_script" value="">
	<input type="hidden" name="vnt2_web_port" value="<% nvram_get_x("", "vnt2_web_port"); %>">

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
							<h2 class="box_head round_top">VNT2 WEB 管理</h2>
							<div class="round_bottom">
							<div id="vnt2_app">
								<div class="vnt2-hero">
									<div>
										<div class="vnt2-eyebrow">VNT2 · WEB ONLY</div>
										<h1>VNT2 状态</h1>
										<p>只管理 VNT2 Web 服务；实例和配置在 VNT2 Web 内完成。</p>
									</div>
									<div class="vnt2-hero-status">
										<span class="vnt2-badge <% nvram_match_x("", "vnt2_status", "running", "on"); %><% nvram_match_x("", "vnt2_status", "stopped", "off"); %>"><% nvram_match_x("", "vnt2_status", "running", "运行中"); %><% nvram_match_x("", "vnt2_status", "stopped", "已停止"); %></span>
									</div>
								</div>
								<ul class="nav nav-tabs" style="margin-bottom: 10px;">
									<li id="vntlink" style="display:none"><a href="Advanced_vnt.asp">VNT 客户端</a></li>
									<li class="active"><a href="Advanced_vnt2.asp">VNT2 WEB</a></li>
								</ul>
								<div id="tabMenu" class="submenuBlock"></div>

								<div class="vnt2-tabs">
									<a href="#" id="vnt2_tab_overview" class="vnt2-tab" data-tab="overview">概览</a>
									<a href="#" id="vnt2_tab_config" class="vnt2-tab" data-tab="config">配置</a>
									<a href="#" id="vnt2_tab_log" class="vnt2-tab" data-tab="log">日志</a>
									<a href="#" id="vnt2_tab_cfreport" class="vnt2-tab" data-tab="cfreport">钉钉推送</a>
									<a href="#" id="vnt2_tab_help" class="vnt2-tab" data-tab="help">帮助</a>
								</div>

								<div id="vnt2_panel_overview" class="vnt2-panel">
									<div class="vnt2-note">VNT2 采用 WEB 独占模式：路由器通过 VNT2 Web 服务参与虚拟网络。本页只管理 Web 服务、启动 TOML 与钉钉推送，不再提供命令行客户端选项。</div>
									<div class="vnt2-grid">
										<div class="vnt2-card">
											<h3>服务控制 <span class="vnt2-sub">启动、重启与更新</span></h3>
											<div class="vnt2-switch-row">
												<span class="vnt2-toggle-label">启用 VNT2</span>
												<div class="main_itoggle">
													<div id="vnt2_enable_on_of">
														<input type="checkbox" id="vnt2_enable_fake" <% nvram_match_x("", "vnt2_enable", "1", "value=1 checked"); %><% nvram_match_x("", "vnt2_enable", "0", "value=0"); %> />
													</div>
												</div>
												<div style="position: absolute; margin-left: -10000px;">
													<input type="radio" value="1" name="vnt2_enable" id="vnt2_enable_1" class="input" <% nvram_match_x("", "vnt2_enable", "1", "checked"); %> /><#checkbox_Yes#>
													<input type="radio" value="0" name="vnt2_enable" id="vnt2_enable_0" class="input" <% nvram_match_x("", "vnt2_enable", "0", "checked"); %> /><#checkbox_No#>
												</div>
												<span id="vnt2_enable_badge" class="vnt2-badge <% nvram_match_x("", "vnt2_enable", "1", "on"); %><% nvram_match_x("", "vnt2_enable", "0", "off"); %>"><% nvram_match_x("", "vnt2_enable", "1", "已启用"); %><% nvram_match_x("", "vnt2_enable", "0", "已停用"); %></span>
											</div>
											<div class="vnt2-actions">
												<button type="button" class="vnt2-btn primary" onclick="applyAndRestart()">保存并启动</button>
												<button type="button" class="vnt2-btn primary" onclick="open_vnt2_web()">打开 VNT2 WEB</button>
												<button type="button" class="vnt2-btn" onclick="button_restartvnt2()">仅重启</button>
												<button type="button" class="vnt2-btn danger" onclick="button_stopvnt2()">停止</button>
												<button type="button" class="vnt2-btn" onclick="button_updatevnt2()">更新完整版 WEB</button>
												<button type="button" class="vnt2-btn" onclick="button_vnt2info()">获取状态</button>
											</div>
											<p class="vnt2-hint">先打开开关，再点“保存并启动”；随后点“打开 VNT2 WEB”跳转 19099。</p>
											<p class="vnt2-hint">更新操作会从官方发布地址下载完整版 vnt2_web 到 /etc/storage/bin/vnt2/，耗时较长，请耐心等待页面自动刷新。</p>
										</div>
										<div class="vnt2-card">
											<h3>运行状态 <span class="vnt2-sub">Web 服务信息</span></h3>
											<table class="vnt2-kv">
												<tr><th>运行状态</th><td><span class="vnt2-badge <% nvram_match_x("", "vnt2_status", "running", "on"); %><% nvram_match_x("", "vnt2_status", "stopped", "off"); %>"><% nvram_match_x("", "vnt2_status", "running", "运行中"); %><% nvram_match_x("", "vnt2_status", "stopped", "已停止"); %></span></td></tr>
												<tr><th>版本</th><td><% nvram_get_x("", "vnt2_ver"); %></td></tr>
												<tr><th>Web URL</th><td><a href="javascript:open_vnt2_web()" id="vnt2_web_url_link">使用当前访问地址打开 19099</a></td></tr>
												<tr><th>端口</th><td><% nvram_get_x("", "vnt2_web_port"); %>（默认 19099，需放行 19099 全部流量）</td></tr>
												<tr><th>Token</th><td><input type="password" id="vnt2_web_token_view" class="vnt2-input vnt2-code" readonly="readonly" value="<% nvram_get_x("", "vnt2_web_token"); %>" style="max-width:260px;" /> <button type="button" class="vnt2-btn small" onclick="toggle_token(this)">显示</button></td></tr>
											</table>
										</div>
									</div>
									<div class="vnt2-card wide">
										<h3>状态输出 <span class="vnt2-sub">/tmp/vnt2_cmd.log</span></h3>
										<div class="vnt2-actions" style="margin: 0 0 10px;">
											<button type="button" class="vnt2-btn small" onclick="button_vnt2info()">获取状态</button>
											<button type="button" class="vnt2-btn small" onclick="button_clearvnt2info()">清空</button>
										</div>
										<textarea id="vnt2_cmd_log" class="vnt2-log vnt2-code" readonly="readonly" wrap="off" spellcheck="false"><% nvram_dump("vnt2_cmd.log",""); %></textarea>
									</div>
								</div>

								<div id="vnt2_panel_config" class="vnt2-panel">
									<div class="vnt2-note warn">仅保留 TOML 原文编辑：<code>network_code</code> 与 <code>server</code> 为必填项；其余参数按 VNT2 WEB 文档填写。保存后点击“应用”写回 /etc/storage/vnt2.toml 并生效。</div>
									<div class="vnt2-card wide">
										<h3>/etc/storage/vnt2.toml <span class="vnt2-sub">原文编辑器</span></h3>
										<textarea name="scripts.vnt2.toml" class="vnt2-code" rows="16" wrap="off" spellcheck="false" maxlength="209715"><% nvram_dump("scripts.vnt2.toml",""); %></textarea>
										<p class="vnt2-hint">示例：<code>network_code = "123456"</code>、<code>server = ["vnt2.example.com:29872"]</code>。TOML 中的 <code>password</code> 是虚拟网络密码，不是本页 Web token。</p>
										<div class="vnt2-actions">
											<button type="button" class="vnt2-btn primary" onclick="applyRule()">应用</button>
										</div>
									</div>
								</div>

								<div id="vnt2_panel_log" class="vnt2-panel">
									<div class="vnt2-grid">
										<div class="vnt2-card wide">
											<h3>运行日志 <span class="vnt2-sub">/tmp/vnt2.log</span></h3>
											<textarea id="vnt2_log" class="vnt2-log vnt2-code" readonly="readonly" wrap="off" spellcheck="false"><% nvram_dump("vnt2.log",""); %></textarea>
										</div>
										<div class="vnt2-card wide">
											<h3>Web 日志 <span class="vnt2-sub">/tmp/vnt2_web.log</span></h3>
											<textarea id="vnt2_web_log" class="vnt2-log vnt2-code" readonly="readonly" wrap="off" spellcheck="false"><% nvram_dump("vnt2_web.log",""); %></textarea>
										</div>
										<div class="vnt2-card wide">
											<h3>命令输出 <span class="vnt2-sub">/tmp/vnt2_cmd.log</span></h3>
											<textarea id="vnt2_cmd_log2" class="vnt2-log vnt2-code" readonly="readonly" wrap="off" spellcheck="false"><% nvram_dump("vnt2_cmd.log",""); %></textarea>
										</div>
									</div>
								</div>

								<div id="vnt2_panel_cfreport" class="vnt2-panel">
									<div class="vnt2-note">Cloudflare 临时 URL 变化时才推送到钉钉。设备名格式：路由器型号-组网 TOKEN[-VNT2 设备名]；未启动 VNT2 时只用路由器型号。</div>
									<div class="vnt2-grid">
										<div class="vnt2-card">
											<h3>推送状态</h3>
											<table class="vnt2-kv">
												<tr><th>设备名称</th><td><% nvram_get_x("", "cfreport_device_name"); %></td></tr>
												<tr><th>最近 URL</th><td><% nvram_get_x("", "cfreport_url"); %></td></tr>
												<tr><th>推送状态</th><td><% nvram_get_x("", "cfreport_status"); %></td></tr>
												<tr><th>推送时间</th><td><% nvram_get_x("", "cfreport_time"); %></td></tr>
											</table>
											<div class="vnt2-actions">
												<button type="button" class="vnt2-btn primary" onclick="button_ding_once()">立即推送</button>
												<button type="button" class="vnt2-btn small" onclick="button_ding_test()">测试推送</button>
												<button type="button" class="vnt2-btn small" onclick="button_ding_restart()">重启守护</button>
												<button type="button" class="vnt2-btn small" onclick="button_ding_stop()">停止</button>
											</div>
										</div>
										<div class="vnt2-card">
											<h3>钉钉 Webhook <span class="vnt2-sub">留空保持</span></h3>
											<div class="vnt2-field">
												<label for="cfreport_ding_webhook_input">Webhook</label>
												<input type="password" id="cfreport_ding_webhook_input" class="vnt2-input vnt2-code" value="" placeholder="已配置，不回显；留空保持不变" autocomplete="new-password" />
												<small>默认 Webhook 已写入固件；修改后保存到 /etc/storage，权限 600。</small>
											</div>
											<div class="vnt2-field">
												<label for="cfreport_ding_secret_input">加签 Secret</label>
												<input type="password" id="cfreport_ding_secret_input" class="vnt2-input vnt2-code" value="" placeholder="已配置，不回显；留空保持不变" autocomplete="new-password" />
											</div>
											<div class="vnt2-actions">
												<button type="button" class="vnt2-btn primary" onclick="save_ding_webhook()">保存 Webhook</button>
											</div>
											<p class="vnt2-hint">Webhook 和 Secret 都不会回显；留空保存不会覆盖原值。修改后自动重启钉钉推送守护。</p>
										</div>
									</div>
								</div>

								<div id="vnt2_panel_help" class="vnt2-panel">
									<div class="vnt2-card wide vnt2-help">
										<h3>帮助说明</h3>
										<h4>VNT2 WEB 参数</h4>
										<p>本页只管理 VNT2 Web 模式。TOML 中 <code>network_code</code>（组网名称）和 <code>server</code>（服务器地址列表）必填；Web 服务监听 <code>vnt2_web_port</code>（默认 19099），访问令牌为 <code>vnt2_web_token</code>，与 TOML 内的 <code>password</code> 不同。</p>
										<h4>19099 端口全放行</h4>
										<p>VNT2 Web 通过 19099 端口提供界面，需在防火墙中对该端口的 TCP/UDP 全部流量放行，否则外部无法访问 Web 管理页，Cloudflare 隧道也无法回连。</p>
										<h4>钉钉推送</h4>
											<p>Cloudflare 临时 URL 变化时才推送。设备名规则：<code>路由器型号-组网TOKEN-VNT2设备名</code>；<code>device_name</code> 为空时省略最后一段，未启动 VNT2 时只使用路由器型号。Webhook/Secret 默认由固件注入，页面不回显；留空保存不会覆盖原值。</p>
										<h4>文件上传</h4>
											<p>需要替换 <code>vnt2_web</code> 或 <code>cloudflared</code> 二进制时，打开 <a href="Advanced_FileUpload.asp">高级设置 → 文件上传</a>；上传后会自动设置可执行权限，并可选择重启对应服务。</p>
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
