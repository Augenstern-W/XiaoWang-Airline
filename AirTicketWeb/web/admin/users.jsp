<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>用户信息列表</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:22px;overflow-x:auto;}
	table thead th{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border:none;white-space:nowrap;}
	table th,table td{text-align:center;vertical-align:middle;white-space:nowrap;}
	table td.idcard{font-size:12.5px;letter-spacing:.3px;}
	.role-admin{color:#6c5ce7;font-weight:600;}
	.role-user{color:#888;}
	.btn-grant{background:#6c5ce7;color:#fff;border:none;border-radius:6px;padding:6px 14px;}
	.btn-grant:hover{background:#5a4bd1;color:#fff;}
	.btn-revoke{background:#fff;color:#e74c3c;border:1px solid #e74c3c;border-radius:6px;padding:6px 14px;}
	.search-bar{display:flex;gap:10px;margin-bottom:18px;align-items:center;}
	.search-bar input{flex:0 0 340px;height:40px;border:1px solid #d7dee8;border-radius:8px;padding:0 14px;font-size:14px;}
	.search-bar input:focus{outline:none;border-color:#6c5ce7;box-shadow:0 0 0 3px rgba(108,92,231,.12);}
	.btn-search{background:#6c5ce7;color:#fff;border:none;border-radius:8px;padding:10px 24px;font-size:14px;}
	.btn-search:hover{background:#5a4bd1;color:#fff;}
	.btn-reset{color:#888;text-decoration:none;font-size:14px;}
	.btn-reset:hover{color:#6c5ce7;}
	.result-tip{color:#888;font-size:13px;margin-bottom:10px;}
	/* 会员等级标签 */
	.lv{display:inline-block;border-radius:12px;padding:2px 12px;font-size:12px;white-space:nowrap;}
	.lv-gold{background:#fdf3d8;color:#9a6b00;border:1px solid #e8c98a;font-weight:700;}
	.lv-silver{background:#eef1f5;color:#5a6b80;border:1px solid #cfd8e3;font-weight:700;}
	.lv-normal{background:#f4f6f9;color:#8a94a6;border:1px solid #e3e9f2;}
	.lv-sub{display:block;font-size:11px;color:#a8b2c0;margin-top:2px;font-weight:400;}
	.lv-bar{display:flex;gap:22px;flex-wrap:wrap;align-items:center;margin:0 0 12px;padding:10px 14px;
		background:#f8fbfe;border:1px solid #e3ebf5;border-radius:8px;font-size:13px;color:#4a6b8f;}
	.btn-del{background:#fff;color:#c0392b;border:1px solid #e8b3ad;border-radius:6px;padding:6px 12px;margin-left:8px;text-decoration:none;}
	.btn-del:hover{background:#fdf2f2;color:#a93226;text-decoration:none;}
	.msg-ok{background:#eafaf1;border-left:4px solid #27ae60;color:#1e8449;padding:10px 14px;border-radius:8px;font-size:13px;margin-bottom:12px;}
	.msg-warn{background:#fdf7ee;border-left:4px solid #e8a33d;color:#8a5a15;padding:10px 14px;border-radius:8px;font-size:13px;margin-bottom:12px;}
	.inline-form{display:inline-block;margin:0;}
	.inline-form button{cursor:pointer;font-family:inherit;}
	.pager{display:flex;justify-content:space-between;align-items:center;gap:12px;padding-top:14px;font-size:13px;color:#888;}
	.pager .btns{display:flex;gap:8px;}
	.pager a{padding:6px 14px;border:1px solid #dfe6ef;border-radius:6px;color:#4a6b8f;text-decoration:none;background:#fff;font-size:13px;}
	.pager a:hover{border-color:#c9bdf5;color:#6c5ce7;}
	.pager a.off{opacity:.4;pointer-events:none;}
	.pager .cur{color:#6c5ce7;font-weight:700;}</style>
</head>
<body>
	<div class="crumb">系统首页 › 用户管理 › 用户信息列表</div>
	<div class="panel-card">
		<form class="search-bar" method="get" action="${ctx}/admin/users">
			<input type="text" name="keyword" value="${keyword}" placeholder="用户名 / 真实姓名 / 证件号 / 手机号 / 用户 ID">
			<button type="submit" class="btn-search"><i class="fa fa-search"></i> 搜索</button>
			<c:if test="${not empty keyword}"><a class="btn-reset" href="${ctx}/admin/users">清除条件</a></c:if>
		</form>
		<c:if test="${param.msg == 'deleted'}">
			<div class="msg-ok">用户已删除，其订单、乘机人、服务单、评价一并清理，座位已还回航班。</div>
		</c:if>
		<c:if test="${param.msg == 'admin'}">
			<div class="msg-warn">该账号是管理员，不能直接删除。请先点「收回权限」，再删除。</div>
		</c:if>
		<c:if test="${param.msg == 'self'}">
			<div class="msg-warn">不能删除当前登录的管理员账号。</div>
		</c:if>
		<c:if test="${param.msg == 'notfound'}">
			<div class="msg-warn">用户不存在，可能已被删除。</div>
		</c:if>
		<c:if test="${param.msg == 'error'}">
			<div class="msg-warn">删除失败，请稍后重试（数据已回滚，没有半删状态）。</div>
		</c:if>
		<c:if test="${not empty keyword}">
			<div class="result-tip">「${keyword}」的搜索结果，共 ${total} 条</div>
		</c:if>
		<div class="lv-bar">
			<span><b>会员分布</b>（按里程积分，普通 &lt;1000 · 银卡 1000–4999 · 金卡 ≥5000）</span>
			<span>金卡 <b style="color:#9a6b00;">${goldCount}</b> 人</span>
			<span>银卡 <b style="color:#5a6b80;">${silverCount}</b> 人</span>
			<span>普通 <b style="color:#8a94a6;">${normalCount}</b> 人</span>
			<span>积分合计 <b>${pointsTotal}</b></span>
		</div>
		<table class="table table-striped table-bordered" width="100%" cellspacing="0">
			<thead>
				<tr>
					<th style="width:6%;">ID</th><th style="width:13%;">登录账号</th>
					<th style="width:11%;">真实姓名</th><th style="width:20%;">证件号码</th>
					<th style="width:12%;">联系电话</th>
					<th style="width:9%;">里程积分</th><th style="width:13%;">会员等级</th>
					<th style="width:9%;">身份</th><th style="width:10%;">操作</th>
				</tr>
			</thead>
			<tbody>
				<c:forEach items="${users}" var="u">
					<tr>
						<td>${u.id}</td>
						<td>${u.username}</td>
						<td>${u.realName}</td>
						<td class="idcard">${u.idCard}</td>
						<td>${u.phone}</td>
						<td><b>${u.points}</b></td>
						<td>
							<span class="lv ${u.memberLevelClass}">${u.memberLevel}</span>
							<c:if test="${u.points < 5000}">
								<span class="lv-sub">${u.memberDesc}</span>
							</c:if>
						</td>
						<td>
							<c:choose>
								<c:when test="${u.isAdmin == 1}"><span class="role-admin"> 管理员</span></c:when>
								<c:otherwise><span class="role-user">普通乘客</span></c:otherwise>
							</c:choose>
						</td>
						<td>
							<c:choose>
								<c:when test="${u.isAdmin == 1}">
									<form class="inline-form" method="post" action="${ctx}/admin/grant"
										onsubmit="return confirm('确定收回 ${u.username} 的管理员权限？')">
										<input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
										<input type="hidden" name="userId" value="${u.id}">
										<input type="hidden" name="flag" value="0">
										<button type="submit" class="btn-revoke">收回权限</button>
									</form>
								</c:when>
								<c:otherwise>
									<form class="inline-form" method="post" action="${ctx}/admin/grant"
										onsubmit="return confirm('确定授予 ${u.username} 管理员权限？授予后该账号登录将进入后台。')">
										<input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
										<input type="hidden" name="userId" value="${u.id}">
										<input type="hidden" name="flag" value="1">
										<button type="submit" class="btn-grant">设为管理员</button>
									</form>
									<form class="inline-form" method="post" action="${ctx}/admin/userDelete"
										onsubmit="return confirm('确定删除用户「${u.username}」？\n\n会一并删除其订单、常用乘机人、服务单和评价，占用的座位会还回航班。此操作不可恢复。')">
										<input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
										<input type="hidden" name="userId" value="${u.id}">
										<input type="hidden" name="keyword" value="${keyword}">
										<button type="submit" class="btn-del">删除</button>
									</form>
								</c:otherwise>
							</c:choose>
						</td>
					</tr>
				</c:forEach>
				<c:if test="${empty users}">
					<tr><td colspan="9" style="text-align:center;color:#999;">没有符合条件的用户</td></tr>
				</c:if>
			</tbody>
		</table>

		<div class="pager">
			<div class="btns">
				<a class="${pageNo <= 1 ? 'off' : ''}" href="${ctx}/admin/users?page=1${queryBase}">« 首页</a>
				<a class="${pageNo <= 1 ? 'off' : ''}" href="${ctx}/admin/users?page=${pageNo > 1 ? pageNo - 1 : 1}${queryBase}">‹ 上一页</a>
			</div>
			<span>第 <span class="cur">${pageNo}</span> / ${totalPages} 页　共 ${total} 人，每页 ${pageSize} 人</span>
			<div class="btns">
				<a class="${pageNo >= totalPages ? 'off' : ''}" href="${ctx}/admin/users?page=${pageNo < totalPages ? pageNo + 1 : totalPages}${queryBase}">下一页 ›</a>
				<a class="${pageNo >= totalPages ? 'off' : ''}" href="${ctx}/admin/users?page=${totalPages}${queryBase}">末页 »</a>
			</div>
		</div>
	</div>
</body>
</html>
