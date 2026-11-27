<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>航班信息列表</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:22px;}
	table thead th{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border:none;}
	table th,table td{text-align:center;vertical-align:middle;}
	.label-delay{background:#e74c3c;color:#fff;}
	.label-ok{background:#27ae60;color:#fff;}
	.search-bar{display:flex;gap:10px;margin-bottom:14px;align-items:center;flex-wrap:wrap;}
	.search-bar input{height:34px;padding:4px 10px;border:1px solid #dfe6ef;border-radius:6px;font-size:13px;}
	.search-bar input.txt{width:150px;}
	.search-bar .btn-search{background:#6c5ce7;color:#fff;border:none;border-radius:6px;padding:7px 20px;font-size:13px;}
	.search-bar .btn-reset{color:#7b8a9c;font-size:13px;text-decoration:none;padding:7px 6px;}
	.result-tip{font-size:13px;color:#7b8a9c;margin-bottom:10px;}
	.pager{display:flex;justify-content:space-between;align-items:center;gap:12px;padding-top:14px;font-size:13px;color:#888;}
	.pager .btns{display:flex;gap:8px;}
	.pager a{padding:6px 14px;border:1px solid #dfe6ef;border-radius:6px;color:#4a6b8f;text-decoration:none;background:#fff;font-size:13px;}
	.pager a:hover{border-color:#c9bdf5;color:#6c5ce7;}
	.pager a.off{opacity:.4;pointer-events:none;}
	.pager .cur{color:#6c5ce7;font-weight:700;}
	.inline-form{display:inline-block;margin:0;}
	.inline-form button{cursor:pointer;font-family:inherit;}</style>
</head>
<body>
	<div class="crumb">系统首页 › 航班信息管理 › 航班信息列表</div>
	<div class="panel-card">
		<form class="search-bar" method="get" action="${ctx}/admin/flights">
			<input class="txt" type="text" name="flightNo" value="${flightNo}" placeholder="航班号，如 CA1801">
			<input class="txt" type="text" name="startCity" value="${startCity}" placeholder="出发城市，如 北京">
			<input class="txt" type="text" name="endCity" value="${endCity}" placeholder="到达城市，如 成都">
			<input type="date" name="date" value="${date}">
			<button class="btn-search" type="submit">查询</button>
			<a class="btn-reset" href="${ctx}/admin/flights">重置</a>
		</form>

		<div class="result-tip">
			<c:choose>
				<c:when test="${not empty flightNo or not empty startCity or not empty endCity or not empty date}">
					筛选结果：共 <b>${total}</b> 个航班，每页 ${pageSize} 条，第 <b>${pageNo}</b> / ${totalPages} 页
				</c:when>
				<c:otherwise>
					全部航班：共 <b>${total}</b> 个，每页 ${pageSize} 条，第 <b>${pageNo}</b> / ${totalPages} 页
				</c:otherwise>
			</c:choose>
		</div>

		<table class="table table-striped table-bordered" width="100%" cellspacing="0">
			<thead>
				<tr>
					<th>航班号</th><th>航线</th><th>出发机场</th><th>到达机场</th>
					<th>起飞时间</th><th>到达时间</th>
					<th>头等舱</th><th>商务舱</th><th>经济舱</th><th>状态</th><th>操作</th>
				</tr>
			</thead>
			<tbody>
				<c:forEach items="${flights}" var="f">
					<tr>
						<td>${f.flightNumber}</td>
						<td>${f.startCity} → ${f.endCity}</td>
						<td>${f.startAir}</td>
						<td>${f.endAir}</td>
						<td>${f.startTime}</td>
						<td>${f.endTime}</td>
						<td>¥${f.highPrice}<br><small>余 ${f.highSeat}</small></td>
						<td>¥${f.midPrice}<br><small>余 ${f.midSeat}</small></td>
						<td>¥${f.lowPrice}<br><small>余 ${f.lowSeat}</small></td>
						<td>
							<c:if test="${f.delay == '延误'}"><span class="label label-delay">延误</span></c:if>
							<c:if test="${f.delay != '延误'}"><span class="label label-ok">正常</span></c:if>
						</td>
						<td>
							<a class="btn btn-primary btn-xs" href="${ctx}/admin/flightEdit?flightId=${f.flightId}">编辑</a>
							<form class="inline-form" method="post" action="${ctx}/admin/flightDelete"
								onsubmit="return confirm('确定删除该航班？')">
								<input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
								<input type="hidden" name="flightId" value="${f.flightId}">
								<button type="submit" class="btn btn-danger btn-xs">删除</button>
							</form>
						</td>
					</tr>
				</c:forEach>
				<c:if test="${empty flights}">
					<tr><td colspan="11" style="text-align:center;color:#999;">没有符合条件的航班</td></tr>
				</c:if>
			</tbody>
		</table>

		<div class="pager">
			<div class="btns">
				<a class="${pageNo <= 1 ? 'off' : ''}" href="${ctx}/admin/flights?page=1${queryBase}">« 首页</a>
				<a class="${pageNo <= 1 ? 'off' : ''}" href="${ctx}/admin/flights?page=${pageNo > 1 ? pageNo - 1 : 1}${queryBase}">‹ 上一页</a>
			</div>
			<span>第 <span class="cur">${pageNo}</span> / ${totalPages} 页</span>
			<div class="btns">
				<a class="${pageNo >= totalPages ? 'off' : ''}" href="${ctx}/admin/flights?page=${pageNo < totalPages ? pageNo + 1 : totalPages}${queryBase}">下一页 ›</a>
				<a class="${pageNo >= totalPages ? 'off' : ''}" href="${ctx}/admin/flights?page=${totalPages}${queryBase}">末页 »</a>
			</div>
		</div>
	</div>
</body>
</html>
