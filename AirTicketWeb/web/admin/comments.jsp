<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>舆情报表</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:22px;}
	table thead th{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border:none;}
	table th,table td{text-align:center;vertical-align:middle;}
	.stats{display:flex;gap:16px;margin-bottom:20px;flex-wrap:wrap;}
	.stat{flex:1;min-width:150px;background:#f8f9ff;border-radius:10px;padding:16px 18px;}
	.stat .n{font-size:26px;font-weight:700;color:#2f6bd6;}
	.stat .t{font-size:13px;color:#8a94a6;margin-top:4px;}
	.tag{display:inline-block;padding:2px 10px;border-radius:10px;font-size:12px;}
	.tag-pos{background:#eafaf1;color:#1e8449;}
	.tag-neg{background:#fdf2f2;color:#c0392b;}
	.tag-mid{background:#f1f3f6;color:#68727f;}
	.content-cell{text-align:left!important;max-width:420px;}
</style>
</head>
<body>
	<div class="crumb">系统首页 › 算法功能 › 舆情报表</div>
	<div class="panel-card">
		<div class="stats">
			<div class="stat"><div class="n">${total}</div><div class="t">评价总数</div></div>
			<div class="stat"><div class="n">${positive}</div><div class="t">正面评价</div></div>
			<div class="stat"><div class="n">${negative}</div><div class="t">负面评价</div></div>
			<div class="stat"><div class="n">${positiveRate}%</div><div class="t">好评率</div></div>
		</div>

		<c:if test="${empty comments}">
			<div style="color:#8a94a6;font-size:14px;">还没有评价。用旅客账号订票后在「我的订单」点「评价」试试。</div>
		</c:if>
		<c:if test="${not empty comments}">
			<table class="table table-striped table-bordered" width="100%" cellspacing="0">
				<thead>
					<tr><th>编号</th><th>用户</th><th>航班</th><th>航线</th><th>内容</th><th>情感</th><th>时间</th></tr>
				</thead>
				<tbody>
					<c:forEach items="${comments}" var="c">
						<tr>
							<td>${c.id}</td>
							<td>${c.username}</td>
							<td>${c.flightNumber}</td>
							<td>${c.startCity} → ${c.endCity}</td>
							<td class="content-cell">${c.content}</td>
							<td>
								<c:choose>
									<c:when test="${c.sentiment == '正面'}"><span class="tag tag-pos">正面</span></c:when>
									<c:when test="${c.sentiment == '负面'}"><span class="tag tag-neg">负面</span></c:when>
									<c:otherwise><span class="tag tag-mid">${c.sentiment}</span></c:otherwise>
								</c:choose>
							</td>
							<td>${c.createTime}</td>
						</tr>
					</c:forEach>
				</tbody>
			</table>
		</c:if>
		<div style="margin-top:14px;font-size:12px;color:#8a94a6;">
			说明：评价提交前先过敏感词库，命中直接拦截不入库；通过后再由情感词典打分，标成正面 / 负面 / 中性。
		</div>
	</div>
</body>
</html>
