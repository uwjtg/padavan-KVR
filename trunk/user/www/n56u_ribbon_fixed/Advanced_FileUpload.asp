<!DOCTYPE html>
<html>
<head>
<title><#Web_Title#> - 文件上传</title>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8">
<meta http-equiv="Pragma" content="no-cache">
<meta http-equiv="Expires" content="-1">

<link rel="shortcut icon" href="images/favicon.ico">
<link rel="icon" href="images/favicon.png">
<link rel="stylesheet" type="text/css" href="/bootstrap/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="/bootstrap/css/main.css">

<script type="text/javascript" src="/jquery.js"></script>
<script type="text/javascript" src="/bootstrap/js/bootstrap.min.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<style>
#fileupload_app {
	--fu-bg: transparent;
	--fu-card: rgba(26, 31, 38, .94);
	--fu-text: #e5e7eb;
	--fu-muted: #98a2b3;
	--fu-line: rgba(255, 255, 255, .12);
	--fu-blue: #58a6ff;
	--fu-blue-soft: rgba(88, 166, 255, .14);
	--fu-shadow: 0 12px 30px rgba(0, 0, 0, .38);
	--fu-inset: inset 0 1px 0 rgba(255, 255, 255, .06), inset 0 -1px 0 rgba(0, 0, 0, .5);
	background: transparent;
	border-radius: 0;
	padding: 4px 0 0;
	color: var(--fu-text);
	font-size: 13px;
	line-height: 1.55;
	color-scheme: dark;
}
#fileupload_app * { box-sizing: border-box; }
#fileupload_app .fu-hero { margin: 0 0 16px; }
#fileupload_app .fu-eyebrow { color: var(--fu-blue); font-size: 11px; font-weight: 800; letter-spacing: .08em; }
#fileupload_app .fu-hero h1 { margin: 2px 0 4px; font-size: 22px; line-height: 1.2; color: #f8fafc; }
#fileupload_app .fu-hero p { margin: 0; color: var(--fu-muted); }
#fileupload_app .fu-card {
	background: var(--fu-card);
	border: 1px solid var(--fu-line);
	border-radius: 16px;
	box-shadow: var(--fu-shadow);
	padding: 18px 20px;
	margin-bottom: 16px;
}
#fileupload_app .fu-card h3 { margin: 0 0 14px; font-size: 15px; color: #f8fafc; }
#fileupload_app .fu-field { margin: 0 0 14px; }
#fileupload_app .fu-field label { display: block; margin-bottom: 6px; font-weight: 700; color: #cbd5e1; }
#fileupload_app .fu-field small { display: block; margin-top: 5px; color: var(--fu-muted); font-weight: 400; }
#fileupload_app .fu-input {
	width: 100%;
	max-width: 520px;
	height: 36px;
	padding: 6px 11px;
	border: 0;
	border-radius: 9px;
	background: #11161d;
	box-shadow: inset 0 1px 3px rgba(0,0,0,.55), 0 0 0 1px rgba(255,255,255,.07);
	color: var(--fu-text);
	font: inherit;
}
#fileupload_app .fu-input:focus { outline: 2px solid rgba(88, 166, 255, .45); }
#fileupload_app input[type=file]::file-selector-button { background: #2a303a; color: #e5e7eb; border: 0; border-radius: 7px; padding: 6px 10px; margin-right: 8px; font: inherit; }
#fileupload_app input[type=file]::-webkit-file-upload-button { background: #2a303a; color: #e5e7eb; border: 0; border-radius: 7px; padding: 6px 10px; margin-right: 8px; font: inherit; }
#fileupload_app .fu-check { display: block; margin: 0 0 10px; color: #b6c2d2; font-weight: 600; }
#fileupload_app .fu-check input { margin-right: 7px; }
#fileupload_app .fu-actions { display: flex; flex-wrap: wrap; gap: 9px; margin-top: 14px; }
#fileupload_app .fu-btn {
	border: 0;
	border-radius: 10px;
	padding: 9px 18px;
	background: rgba(255, 255, 255, .07);
	box-shadow: 0 4px 12px rgba(0, 0, 0, .35);
	color: #dbe7f3;
	font: inherit;
	font-weight: 800;
	cursor: pointer;
}
#fileupload_app .fu-btn:hover { color: var(--fu-blue); }
#fileupload_app .fu-btn.primary { background: #1f6feb; box-shadow: 0 8px 18px rgba(31, 111, 235, .3); color: #fff; }
#fileupload_app .fu-btn.primary:hover { color: #fff; filter: brightness(1.08); }
#fileupload_app .fu-btn:disabled { opacity: .55; cursor: default; }
#fileupload_app .fu-note {
	border-left: 3px solid var(--fu-blue);
	border-radius: 10px;
	padding: 10px 13px;
	margin: 0 0 15px;
	background: var(--fu-blue-soft);
	color: #cfe3ff;
	font-size: 12px;
}
#fileupload_app .fu-result { display: none; margin-top: 14px; border-radius: 12px; padding: 12px 14px; font-weight: 700; }
#fileupload_app .fu-result.ok { display: block; background: rgba(74, 222, 128, .15); color: #86efac; }
#fileupload_app .fu-result.err { display: block; background: rgba(255, 123, 114, .15); color: #ffb3bb; }
#fileupload_app .fu-result pre { margin: 8px 0 0; padding: 10px; border-radius: 8px; background: rgba(0,0,0,.25); color: inherit; font-weight: 400; white-space: pre-wrap; word-break: break-all; }
#fileupload_app .fu-status { margin: 0; min-height: 44px; padding: 12px; border-radius: 10px; background: #0d1117; color: #dbe7f3; font-family: "Courier New", Consolas, monospace; font-size: 12px; white-space: pre-wrap; word-break: break-all; }
#fileupload_app .fu-progress { margin-top: 8px; color: var(--fu-muted); font-size: 12px; }
@media (max-width: 767px) {
	#fileupload_app { padding: 14px; }
	#fileupload_app .fu-card { padding: 14px; }
}
</style>
<script>
var $j = jQuery.noConflict();
<% login_state_hook(); %>

function initial(){
	show_banner(1);
	show_menu(5, menuL2_title.length - 1, 0);
	show_footer();
	if (!login_safe()) {
		$j('#fu_upload').prop('disabled', true);
		$j('#fu_hint').text('请先登录管理界面后再上传文件。');
	}
	refresh_status();
}

function selected_target(){
	var el = document.getElementById('fu_target');
	return el ? el.value : 'bin';
}

function refresh_status(){
	var xhr = new XMLHttpRequest();
	xhr.open('GET', '/fileupload.cgi?ts=' + new Date().getTime(), true);
	xhr.onload = function(){
		var el = document.getElementById('fu_status');
		if (el) el.textContent = xhr.responseText || '暂无上传记录';
	};
	xhr.onerror = function(){
		var el = document.getElementById('fu_status');
		if (el) el.textContent = '读取上传状态失败';
	};
	xhr.send();
}

function show_result(obj, raw){
	var box = document.getElementById('fu_result');
	if (!box) return;
	box.className = 'fu-result ' + ((obj && obj.ok) ? 'ok' : 'err');
	box.textContent = (obj && obj.message) ? obj.message : '上传失败';
	var pre = document.createElement('pre');
	pre.textContent = raw || JSON.stringify(obj || {}, null, 2);
	box.appendChild(pre);
}

function restart_service(target, name){
	var mode = '';
	if (target === 'vnt2') mode = ' Restartvnt2 ';
	else if (target === 'cloudflared') mode = ' Restartcloudflared ';
	else if (/^vnt-cli/.test(name)) mode = ' Restartvntcli ';
	else if (/^vnts/.test(name)) mode = ' Restartvnts ';
	if (mode) $j.post('/apply.cgi', { action_mode: mode });
}

function upload_file(){
	var input = document.getElementById('fu_file');
	var file = input && input.files && input.files[0];
	if (!file) {
		alert('请选择要上传的文件');
		return;
	}
	if (!/^[A-Za-z0-9._+-]+$/.test(file.name) || file.name.charAt(0) === '.' || file.name.indexOf('..') >= 0) {
		alert('文件名只允许字母、数字、点、下划线、减号和加号，且不能以点开头');
		return;
	}
	if (file.size > 16 * 1024 * 1024) {
		alert('文件不能超过 16MB');
		return;
	}

	var target = selected_target();
	var overwrite = document.getElementById('fu_overwrite').checked ? '1' : '0';
	var restart = document.getElementById('fu_restart').checked;
	var url = '/fileupload.cgi?target=' + encodeURIComponent(target)
		+ '&name=' + encodeURIComponent(file.name)
		+ '&overwrite=' + overwrite;
	var fd = new FormData();
	fd.append('file', file, file.name);

	var btn = document.getElementById('fu_upload');
	var prog = document.getElementById('fu_progress');
	btn.disabled = true;
	prog.textContent = '正在上传...';

	var xhr = new XMLHttpRequest();
	xhr.open('POST', url, true);
	if (xhr.upload) xhr.upload.onprogress = function(e){
		if (e.lengthComputable)
			prog.textContent = '正在上传 ' + Math.round(e.loaded * 100 / e.total) + '%';
	};
	xhr.onload = function(){
		btn.disabled = false;
		prog.textContent = '';
		var obj = null;
		try { obj = JSON.parse(xhr.responseText); } catch (e) {}
		if (!obj) {
			show_result(null, xhr.responseText || ('HTTP ' + xhr.status));
			return;
		}
		show_result(obj, null);
		if (obj.ok) {
			if (restart) restart_service(target, file.name);
			refresh_status();
		}
	};
	xhr.onerror = function(){
		btn.disabled = false;
		prog.textContent = '';
		show_result(null, '网络错误，上传未完成');
	};
	xhr.send(fd);
}
</script>
</head>

<body onload="initial();">
<div class="wrapper">
	<div class="container-fluid" style="padding-right: 0px">
		<div class="row-fluid">
			<div class="span3"><center><div id="logo"></div></center></div>
			<div class="span9"><div id="TopBanner"></div></div>
		</div>
	</div>

	<div id="Loading" class="popup_bg"></div>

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
							<h2 class="box_head round_top">文件上传</h2>
							<div class="round_bottom">
								<div id="fileupload_app">
									<div class="fu-hero">
										<div class="fu-eyebrow">ADVANCED</div>
										<h1>文件上传</h1>
										<p id="fu_hint">只允许写入 /etc/storage/bin 下的白名单目录；单文件最大 16MB。</p>
									</div>

									<div class="fu-note">
										上传后文件会自动设置为可执行。覆盖同名文件前请确认来源；上传 VNT2 Web 或 Cloudflared 后可直接重启对应服务。
									</div>

									<div class="fu-card">
										<h3>选择文件</h3>
										<div class="fu-field">
											<label for="fu_target">目标目录</label>
											<select id="fu_target" class="fu-input">
												<option value="bin">/etc/storage/bin（VNT1 / 通用工具）</option>
												<option value="vnt2">/etc/storage/bin/vnt2（VNT2 Web）</option>
												<option value="cloudflared">/etc/storage/bin/cloudflared</option>
											</select>
										</div>
										<div class="fu-field">
											<label for="fu_file">文件</label>
											<input type="file" id="fu_file" class="fu-input" />
											<small>文件名只允许字母、数字、点、下划线、减号和加号。</small>
										</div>
										<label class="fu-check"><input type="checkbox" id="fu_overwrite" /> 覆盖同名文件</label>
										<label class="fu-check"><input type="checkbox" id="fu_restart" checked="checked" /> 上传后重启对应服务</label>
										<div class="fu-actions">
											<button type="button" id="fu_upload" class="fu-btn primary" onclick="upload_file();">上传</button>
											<button type="button" class="fu-btn" onclick="refresh_status();">刷新状态</button>
										</div>
										<div id="fu_progress" class="fu-progress"></div>
										<div id="fu_result" class="fu-result"></div>
									</div>

									<div class="fu-card">
										<h3>最近上传</h3>
										<pre id="fu_status" class="fu-status">读取中...</pre>
									</div>
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>
		</div>
	</div>

	<div id="footer"></div>
</div>
</body>
</html>
