<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>操作日志</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:22px;overflow-x:auto;}
	table thead th{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border:none;white-space:nowrap;}
	table th,table td{text-align:center;vertical-align:middle;white-space:nowrap;font-size:13px;}
	table td.detail{text-align:left;white-space:normal;max-width:340px;color:#4a6b8f;}
	.search-bar{display:flex;gap:10px;margin-bottom:14px;align-items:center;flex-wrap:wrap;}
	.search-bar input,.search-bar select{height:34px;border:1px solid #dfe6ef;border-radius:6px;padding:0 10px;font-size:13px;}
	.search-bar input{width:190px;}
	.search-bar .btn-search{background:#6c5ce7;color:#fff;border:none;border-radius:6px;padding:8px 18px;font-size:13px;}
	.search-bar .btn-reset{color:#7b8a9c;font-size:13px;text-decoration:none;}
	.tip{font-size:13px;color:#7b8a9c;margin-bottom:10px;}
	.tag{display:inline-block;border-radius:10px;padding:1px 9px;font-size:12px;}
	.tag-admin{background:#eef1fb;color:#5a4bd1;border:1px solid #d6dcf7;}
	.tag-user{background:#eef7f1;color:#1e8449;border:1px solid #cfe8da;}
	.act{font-weight:700;color:#c0392b;}
	.code{display:block;color:#a8b2c0;font-size:11px;}
	.act-safe{font-weight:700;color:#6c5ce7;}
	.empty{text-align:center;color:#999;padding:30px;}
	.pager{display:flex;justify-content:space-between;align-items:center;gap:12px;padding-top:14px;font-size:13px;color:#888;}
	.pager .btns{display:flex;gap:8px;}
	.pager a{padding:6px 14px;border:1px solid #dfe6ef;border-radius:6px;color:#4a6b8f;text-decoration:none;background:#fff;font-size:13px;}
	.pager a:hover{border-color:#c9bdf5;color:#6c5ce7;}
	.pager a.off{opacity:.4;pointer-events:none;}
	.pager .cur{color:#6c5ce7;font-weight:700;}
	.note{font-size:12.5px;color:#93a1b3;line-height:1.9;margin-top:12px;}
</style>
</head>
<body>
	<div class="crumb">系统首页 <i class="fa fa-angle-right"></i> 系统管理 <i class="fa fa-angle-right"></i> 操作日志</div>
	<div class="panel-card">
		<form class="search-bar" method="get" action="${ctx}/admin/logs">
			<select name="action">
				<option value="">全部动作</option>
				<c:forEach items="${actionNames}" var="a">
					<option value="${a[0]}" ${action eq a[0] ? 'selected' : ''}>${a[1]}<c:if test="${not empty actionCounts[a[0]]}">（${actionCounts[a[0]]}）</c:if></option>
				</c:forEach>
			</select>
			<select name="actorType">
				<option value="">全部来源</option>
				<option value="admin" ${actorType eq 'admin' ? 'selected' : ''}>后台管理员</option>
				<option value="user" ${actorType eq 'user' ? 'selected' : ''}>前台用户</option>
			</select>
			<input type="text" name="keyword" value="${keyword}" placeholder="操作者 / 目标ID / 描述">
			<button class="btn-search" type="submit">查询</button>
			<a class="btn-reset" href="${ctx}/admin/logs">重置</a>
		</form>

		<div class="tip">
			<c:choose>
				<c:when test="${not empty action or not empty actorType or not empty keyword}">
					筛选结果：共 <b>${total}</b> 条，第 <b>${pageNo}</b> / ${totalPages} 页（全库 ${allCount} 条）
				</c:when>
				<c:otherwise>
					全部日志：共 <b>${total}</b> 条，每页 ${pageSize} 条，第 <b>${pageNo}</b> / ${totalPages} 页
				</c:otherwise>
			</c:choose>
		</div>

		<table class="table table-striped table-bordered" width="100%" cellspacing="0">
			<thead>
				<tr>
					<th style="width:7%;">时间</th><th style="width:8%;">来源</th><th style="width:9%;">操作者</th>
					<th style="width:11%;">动作</th><th style="width:8%;">对象</th><th style="width:6%;">对象ID</th>
					<th>描述</th><th style="width:10%;">IP</th>
				</tr>
			</thead>
			<tbody>
				<c:forEach items="${logs}" var="l">
					<tr>
						<td>${fn:substring(l.createTime, 0, 19)}</td>
						<td>
							<c:choose>
								<c:when test="${l.actorType eq 'admin'}"><span class="tag tag-admin">后台</span></c:when>
								<c:otherwise><span class="tag tag-user">前台</span></c:otherwise>
							</c:choose>
						</td>
						<td>${l.actorName}</td>
						<td>
							<c:choose>
								<c:when test="${fn:startsWith(l.action, 'delete') or l.action eq 'refund'}">
									<span class="act">${empty actionLabel[l.action] ? l.action : actionLabel[l.action]}</span>
								</c:when>
								<c:otherwise>
									<span class="act-safe">${empty actionLabel[l.action] ? l.action : actionLabel[l.action]}</span>
								</c:otherwise>
							</c:choose>
							<small class="code">${l.action}</small>
						</td>
						<td>${l.targetType}</td>
						<td>${l.targetId}</td>
						<td class="detail">${l.detail}</td>
						<td>${l.ip}</td>
					</tr>
				</c:forEach>
				<c:if test="${empty logs}">
					<tr><td colspan="8" class="empty">没有符合条件的日志</td></tr>
				</c:if>
			</tbody>
		</table>

		<div class="pager">
			<div class="btns">
				<a class="${pageNo <= 1 ? 'off' : ''}" href="${ctx}/admin/logs?page=1&action=${action}&actorType=${actorType}&keyword=${keyword}">« 首页</a>
				<a class="${pageNo <= 1 ? 'off' : ''}" href="${ctx}/admin/logs?page=${pageNo > 1 ? pageNo - 1 : 1}&action=${action}&actorType=${actorType}&keyword=${keyword}">‹ 上一页</a>
			</div>
			<span>第 <span class="cur">${pageNo}</span> / ${totalPages} 页</span>
			<div class="btns">
				<a class="${pageNo >= totalPages ? 'off' : ''}" href="${ctx}/admin/logs?page=${pageNo < totalPages ? pageNo + 1 : totalPages}&action=${action}&actorType=${actorType}&keyword=${keyword}">下一页 ›</a>
				<a class="${pageNo >= totalPages ? 'off' : ''}" href="${ctx}/admin/logs?page=${totalPages}&action=${action}&actorType=${actorType}&keyword=${keyword}">末页 »</a>
			</div>
		</div>

		<div class="note">
			记录范围：删除用户 / 删除订单 / 删除航班 / 授权与收回管理员 / 新增与修改航班 / 退票 / 取消订单 / 修改密码 / 后台登录。<br>
			日志写失败不会影响业务（记录过程吞异常，只在控制台留一行），避免"日志挂了业务也挂"。
		</div>
	</div>
</body>
</html>
