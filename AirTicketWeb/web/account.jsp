<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>账户管理 - 小汪航空</title>
<link rel="icon" type="image/png" href="${ctx}/default/images/logo-mark.png">
<link href="${ctx}/default/css/bootstrap.min.css" rel="stylesheet">
<style>
	body{background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;margin:0;}
	.brand-bar{background:#16324f;color:#fff;padding:14px 0;}
	.brand-bar .brand{display:flex;align-items:center;font-size:20px;font-weight:700;}
	.brand-bar .right{display:flex;align-items:center;justify-content:flex-end;}
	.brand-bar a.link{color:#dceeff;margin-left:18px;text-decoration:none;font-size:14px;}
	.main-nav{background:#2f6bd6;}
	.main-nav ul{list-style:none;margin:0;padding:0;display:flex;justify-content:center;}
	.main-nav li a{display:block;color:#fff;padding:14px 26px;font-size:15px;text-decoration:none;}
	.account-head{background:#2f6bd6;color:#fff;padding:28px 0 34px;margin-bottom:24px;}
	.account-head h3{margin:0 0 8px;font-weight:700;}
	.account-head p{margin:0;font-size:13px;color:#dceeff;}
	.side-menu{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);overflow:hidden;}
	.side-menu .head{padding:18px 20px;color:#16324f;font-weight:700;border-bottom:1px solid #f0f3f6;}
	.side-menu a{display:block;padding:15px 22px;color:#444;text-decoration:none;border-left:4px solid transparent;font-size:15px;}
	.side-menu a:hover{background:#f4f2ff;color:#6c5ce7;}
	.side-menu a.active{border-left-color:#2f6bd6;background:#f0f4ff;color:#2f6bd6;font-weight:700;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:26px;margin-bottom:20px;}
	.panel-card h4{margin-top:0;color:#16324f;font-weight:700;border-left:4px solid #6c5ce7;padding-left:10px;}
	.form-control{height:42px;border-radius:8px;}
	.btn-purple{background:#6c5ce7;border:none;border-radius:8px;padding:10px 26px;color:#fff;}
	.btn-purple:hover{background:#5a4bd1;color:#fff;}
	.alert{font-size:13px;}
	.avatar-card{display:flex;align-items:center;gap:22px;flex-wrap:wrap;}
	.avatar-lg{width:96px;height:96px;border-radius:50%;overflow:hidden;background:#eef1f6;display:flex;align-items:center;justify-content:center;color:#9aa4b2;font-size:30px;flex:0 0 96px;box-shadow:0 4px 14px rgba(0,0,0,.08);}
	.avatar-lg img{width:100%;height:100%;object-fit:cover;display:block;}
	.avatar-side{flex:1;min-width:220px;}
	.avatar-side p{margin:8px 0 0;font-size:13px;color:#8a94a6;line-height:1.7;}
	.crop-mask{position:fixed;left:0;top:0;right:0;bottom:0;background:rgba(10,20,35,.72);z-index:2000;display:none;align-items:center;justify-content:center;}
	.crop-mask.open{display:flex;}
	.crop-wrap{background:#fff;border-radius:14px;padding:20px;box-shadow:0 20px 50px rgba(0,0,0,.3);}
	.crop-wrap h5{margin:0 0 14px;color:#16324f;font-weight:700;}
	.crop-stage{width:420px;height:420px;background:#f0f2f5;border-radius:10px;overflow:hidden;position:relative;}
	#cropCanvas{display:block;cursor:move;}
	.crop-tools{display:flex;gap:10px;align-items:center;margin-top:14px;font-size:13px;color:#68727f;}
	.crop-tools input[type=range]{width:120px;}
	.crop-tip{margin-top:10px;font-size:12px;color:#8a94a6;}
	.crop-actions{display:flex;justify-content:flex-end;gap:10px;margin-top:16px;}
	.btn-plain{background:#fff;border:1px solid #d7dbe3;border-radius:8px;padding:9px 22px;color:#555;}
	.field-tip{margin:6px 0 0;font-size:12px;color:#8a94a6;}

	.main-nav li{position:relative;}
	.dropdown-menu{display:block;position:absolute;top:100%;left:0;background:#16324f;min-width:200px;box-shadow:0 8px 20px rgba(0,0,0,.15);z-index:1000;padding:10px 0;opacity:0;visibility:hidden;transform:translateY(-16px);transition:opacity .3s ease,transform .3s ease,visibility 0s linear .3s;pointer-events:none;}
	.has-dropdown::after{content:"";position:absolute;top:100%;left:0;right:0;height:12px;}
	.has-dropdown:hover .dropdown-menu{opacity:1;visibility:visible;transform:translateY(0);pointer-events:auto;transition:opacity .3s ease,transform .3s ease,visibility 0s;}
	.main-nav .dropdown-menu a{display:block;color:#fff;padding:10px 18px;font-size:14px;background:transparent;}
	.main-nav .dropdown-menu a:hover{background:transparent;color:#e74c3c;}
</style>
</head>
<body>
	<div class="brand-bar">
		<div class="container" style="display:flex;justify-content:space-between;align-items:center;">
			<div class="brand"><img src="${ctx}/default/images/logo-mark.png" alt="小汪航空" style="height:36px;width:auto;margin-right:10px;border-radius:6px;background:#fff;padding:3px 8px;">小汪航空</div>
			<div class="right">
				<c:choose><c:when test="${not empty sessionScope.user.avatar}"><img src="data:image/jpeg;base64,${sessionScope.user.avatar}" style="width:36px;height:36px;border-radius:50%;object-fit:cover;margin-right:8px;"></c:when><c:otherwise><span style="width:36px;height:36px;border-radius:50%;background:#6c5ce7;display:inline-flex;align-items:center;justify-content:center;margin-right:8px;color:#fff;">人</span></c:otherwise></c:choose>
				<span>${sessionScope.user.username}</span>
				<a class="link" href="${ctx}/account">个人中心</a>
				<a class="link" href="${ctx}/logout">退出</a>
			</div>
		</div>
	</div>
	<nav class="main-nav">
		<div class="container">
			<ul>
				<li><a href="${ctx}/flights">首页</a></li>
				<li><a href="${ctx}/flights">航班预订</a></li>
				<li><a href="${ctx}/services.jsp">服务办理</a></li>
				<li><a href="${ctx}/myorders">我的订单</a></li>
				<li><a href="${ctx}/about">系统简介</a></li>
			</ul>
		</div>
	</nav>

	<div class="account-head">
		<div class="container">
			<h3>账户管理</h3>
			<p>您的位置：首页 › 个人中心 › 账户管理</p>
		</div>
	</div>

	<div class="container" style="padding-bottom:50px;">
		<div class="row">
			<div class="col-md-3">
				<div class="side-menu">
					<div class="head">个人中心</div>
					<a href="${ctx}/account" class="active">账户管理</a>
					<a href="${ctx}/points">里程积分</a>
					<a href="${ctx}/passengers">常用乘机人</a>
					<a href="${ctx}/mybaggage">行李申报</a>
				</div>
			</div>
			<div class="col-md-9">
				<c:if test="${not empty msg}"><div class="alert alert-info">${msg}</div></c:if>

				<div class="panel-card">
					<h4>头像</h4>
					<div class="avatar-card">
						<div class="avatar-lg">
							<c:choose>
								<c:when test="${not empty sessionScope.user.avatar}">
									<img src="data:image/jpeg;base64,${sessionScope.user.avatar}" alt="头像">
								</c:when>
								<c:otherwise>人</c:otherwise>
							</c:choose>
						</div>
						<div class="avatar-side">
							<button type="button" class="btn-purple" id="pickBtn">选择图片</button>
							<p>支持 JPG / PNG，选好图片后拖动方框选裁剪位置、拖右下角小方块改变裁剪范围、滚轮或滑杆缩放，确认后自动压成 200×200 保存。</p>
						</div>
					</div>
					<form id="avatarForm" method="post" action="${ctx}/avatar" style="display:none;"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
						<input type="hidden" name="avatarData" id="avatarData">
					</form>
					<input type="file" id="fileInput" accept="image/*" style="display:none;">
				</div>

				<div class="panel-card">
					<h4>基本信息</h4>
					<form method="post" action="${ctx}/account" id="profileForm"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
						<input type="hidden" name="action" value="profile">
						<div class="row">
							<div class="col-md-6 form-group">
								<label class="text-muted" style="font-size:13px;">登录账号</label>
								<input class="form-control" id="usernameInput" name="username" maxlength="20" value="${sessionScope.user.username}" placeholder="4-20 位字母、数字或下划线">
								<p class="field-tip">改完要用新账号重新登录，4-20 位字母、数字或下划线</p>
							</div>
							<div class="col-md-6 form-group">
								<label class="text-muted" style="font-size:13px;">真实姓名</label>
								<input class="form-control" name="realName" value="${sessionScope.user.realName}" placeholder="姓名">
							</div>
							<div class="col-md-6 form-group">
								<label class="text-muted" style="font-size:13px;">身份证号</label>
								<input class="form-control" name="idCard" value="${sessionScope.user.idCard}" placeholder="身份证号">
							</div>
							<div class="col-md-6 form-group">
								<label class="text-muted" style="font-size:13px;">手机号码</label>
								<input class="form-control" name="phone" value="${sessionScope.user.phone}" placeholder="手机号码">
							</div>
							<div class="col-md-6 form-group">
								<label class="text-muted" style="font-size:13px;">邮箱</label>
								<input class="form-control" name="email" value="${sessionScope.user.email}" placeholder="邮箱地址">
							</div>
						</div>
						<button type="submit" class="btn-purple">保存资料</button>
					</form>
				</div>

				<div class="panel-card">
					<h4>修改密码</h4>
					<form method="post" action="${ctx}/account"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
						<input type="hidden" name="action" value="password">
						<div class="row">
							<div class="col-md-4 form-group">
								<label class="text-muted" style="font-size:13px;">原密码</label>
								<input type="password" class="form-control" name="oldPassword" required>
							</div>
							<div class="col-md-4 form-group">
								<label class="text-muted" style="font-size:13px;">新密码</label>
								<input type="password" class="form-control" name="newPassword" required>
							</div>
							<div class="col-md-4 form-group">
								<label class="text-muted" style="font-size:13px;">确认新密码</label>
								<input type="password" class="form-control" name="confirmPassword" required>
							</div>
						</div>
						<button type="submit" class="btn-purple">修改密码</button>
					</form>
				</div>
			</div>
		</div>
	</div>

<div class="crop-mask" id="cropMask">
	<div class="crop-wrap">
		<h5>调整头像</h5>
		<div class="crop-stage"><canvas id="cropCanvas" width="420" height="420"></canvas></div>
		<div class="crop-tools">
			<span>缩放</span><input type="range" id="zoomRange" min="1" max="4" step="0.01" value="1">
			<span>裁剪大小</span><input type="range" id="sizeRange" min="80" max="400" step="1" value="260">
		</div>
		<div class="crop-tip">拖动方框移动裁剪位置，拖右下角小方块改变裁剪范围，滑杆或滚轮缩放图片。</div>
		<div class="crop-actions">
			<button type="button" class="btn-plain" id="cancelCrop">取消</button>
			<button type="button" class="btn-purple" id="doCrop">确定并保存</button>
		</div>
	</div>
</div>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script src="${ctx}/default/js/bootstrap.min.js"></script>
<script>
$(function(){
	var cv = document.getElementById("cropCanvas"), ctx = cv.getContext("2d");
	var W = cv.width, H = cv.height;
	var img = new Image();
	var scale = 1, baseScale = 1, ox = 0, oy = 0;
	var box = 260, bx = (W - 260) / 2, by = (H - 260) / 2;
	var drag = null;

	function draw(){
		ctx.clearRect(0, 0, W, H);
		ctx.fillStyle = "#f0f2f5";
		ctx.fillRect(0, 0, W, H);
		if (img.width) ctx.drawImage(img, ox, oy, img.width * scale, img.height * scale);

		ctx.fillStyle = "rgba(15,25,40,.45)";
		ctx.fillRect(0, 0, W, by);
		ctx.fillRect(0, by + box, W, H - by - box);
		ctx.fillRect(0, by, bx, box);
		ctx.fillRect(bx + box, by, W - bx - box, box);

		ctx.strokeStyle = "#fff";
		ctx.lineWidth = 2;
		ctx.strokeRect(bx + 1, by + 1, box - 2, box - 2);

		ctx.strokeStyle = "rgba(255,255,255,.5)";
		ctx.lineWidth = 1;
		for (var i = 1; i < 3; i++) {
			ctx.beginPath(); ctx.moveTo(bx + box * i / 3, by); ctx.lineTo(bx + box * i / 3, by + box); ctx.stroke();
			ctx.beginPath(); ctx.moveTo(bx, by + box * i / 3); ctx.lineTo(bx + box, by + box * i / 3); ctx.stroke();
		}

		ctx.fillStyle = "#6c5ce7";
		ctx.fillRect(bx + box - 9, by + box - 9, 18, 18);
	}

	function fit(){
		var s = Math.max(W / img.width, H / img.height);
		baseScale = s;
		scale = s;
		ox = (W - img.width * s) / 2;
		oy = (H - img.height * s) / 2;
		box = 260;
		bx = (W - box) / 2;
		by = (H - box) / 2;
		$("#zoomRange").val(1);
		$("#sizeRange").val(box);
		draw();
	}

	function pos(e){
		var r = cv.getBoundingClientRect();
		return { x: (e.clientX - r.left) * (W / r.width), y: (e.clientY - r.top) * (H / r.height) };
	}

	$("#pickBtn").click(function(){ $("#fileInput").click(); });

	$("#fileInput").change(function(){
		var f = this.files[0];
		if (!f) return;
		if (!/^image\//.test(f.type)) { alert("请选择图片文件"); this.value = ""; return; }
		if (f.size > 8 * 1024 * 1024) { alert("图片不要超过 8MB"); this.value = ""; return; }
		var fr = new FileReader();
		fr.onload = function(ev){
			img.onload = function(){ $("#cropMask").addClass("open"); fit(); };
			img.src = ev.target.result;
		};
		fr.readAsDataURL(f);
		this.value = "";
	});

	$("#zoomRange").on("input", function(){
		var target = baseScale * parseFloat($(this).val());
		var cx = bx + box / 2, cy = by + box / 2;
		var r = target / scale;
		ox = cx + (ox - cx) * r;
		oy = cy + (oy - cy) * r;
		scale = target;
		draw();
	});

	$("#sizeRange").on("input", function(){
		box = parseInt($(this).val(), 10);
		bx = Math.min(Math.max(bx, 0), W - box);
		by = Math.min(Math.max(by, 0), H - box);
		draw();
	});

	cv.addEventListener("mousedown", function(e){
		var p = pos(e);
		if (p.x >= bx + box - 16 && p.x <= bx + box && p.y >= by + box - 16 && p.y <= by + box) {
			drag = { type: "resize", sx: p.x, sy: p.y, box0: box };
		} else if (p.x >= bx && p.x <= bx + box && p.y >= by && p.y <= by + box) {
			drag = { type: "move", sx: p.x, sy: p.y, bx0: bx, by0: by };
		} else {
			drag = null;
		}
		e.preventDefault();
	});

	window.addEventListener("mousemove", function(e){
		if (!drag) return;
		var p = pos(e);
		if (drag.type === "move") {
			bx = Math.min(Math.max(drag.bx0 + (p.x - drag.sx), 0), W - box);
			by = Math.min(Math.max(drag.by0 + (p.y - drag.sy), 0), H - box);
		} else {
			var d = Math.max(p.x - drag.sx, p.y - drag.sy);
			box = Math.max(80, Math.min(drag.box0 + d, Math.min(W - drag.bx0, H - drag.by0), 400));
			$("#sizeRange").val(box);
		}
		draw();
	});

	window.addEventListener("mouseup", function(){ drag = null; });

	cv.addEventListener("wheel", function(e){
		e.preventDefault();
		var cur = parseFloat($("#zoomRange").val());
		cur = Math.min(4, Math.max(1, cur * (e.deltaY > 0 ? 0.94 : 1.06)));
		$("#zoomRange").val(cur).trigger("input");
	}, { passive: false });

	$("#cancelCrop").click(function(){ $("#cropMask").removeClass("open"); });

	$("#doCrop").click(function(){
		if (!img.width) return;
		var out = document.createElement("canvas");
		out.width = 200;
		out.height = 200;
		var o = out.getContext("2d");
		o.fillStyle = "#fff";
		o.fillRect(0, 0, 200, 200);
		var sx = Math.max((bx - ox) / scale, 0), sy = Math.max((by - oy) / scale, 0);
		var sw = Math.min(box / scale, img.width - sx), sh = Math.min(box / scale, img.height - sy);
		if (sw <= 0 || sh <= 0) { alert("裁剪区域超出图片，请调整后重试"); return; }
		o.drawImage(img, sx, sy, sw, sh, 0, 0, 200, 200);
		$("#avatarData").val(out.toDataURL("image/jpeg", 0.86).split(",")[1]);
		$("#cropMask").removeClass("open");
		$("#avatarForm").submit();
	});

	$("#profileForm").on("submit", function(){
		var oldName = "${sessionScope.user.username}";
		var newName = $.trim($("#usernameInput").val());
		if (newName !== oldName) {
			return confirm("登录账号将从 " + oldName + " 改为 " + newName + "，之后要用新账号登录，确定吗？");
		}
		return true;
	});
});
</script>
	<jsp:include page="/common/footer.jsp"/>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
