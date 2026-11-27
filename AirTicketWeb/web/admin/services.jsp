<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>服务受理</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:22px;}
	table thead th{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border:none;}
	table th,table td{text-align:center;vertical-align:middle;}
	.filter-bar{display:flex;gap:10px;margin-bottom:18px;flex-wrap:wrap;align-items:center;}
	.filter-bar a{display:inline-block;padding:8px 18px;border-radius:20px;background:#f1f3f8;color:#555;
		text-decoration:none;font-size:14px;border:1px solid #e4e8f0;}
	.filter-bar a:hover{background:#eae6ff;color:#6c5ce7;border-color:#cfc6ff;}
	.filter-bar a.on{background:#6c5ce7;color:#fff;border-color:#6c5ce7;font-weight:600;}
	.filter-bar .count{background:rgba(255,255,255,.28);border-radius:10px;padding:0 8px;margin-left:6px;font-size:12px;}
	.filter-bar a:not(.on) .count{background:#e4e8f0;color:#666;}
	.detail-cell{text-align:left;max-width:360px;word-break:break-all;font-size:13px;color:#555;}
	.tip{color:#888;font-size:13px;margin-bottom:12px;}
</style>
</head>
<body>
	<div class="crumb">系统首页 <i class="fa fa-angle-right"></i> 服务受理 <i class="fa fa-angle-right"></i>
		<c:choose>
			<c:when test="${type=='baggage'}">行李损坏及丢失申报</c:when>
			<c:when test="${type=='seat'}">选座订单</c:when>
			<c:when test="${type=='travel'}">出行服务订单</c:when>
			<c:when test="${type=='lounge'}">休息室预定</c:when>
			<c:otherwise>全部服务订单</c:otherwise>
		</c:choose>
	</div>

	<div class="panel-card">
		<div class="filter-bar">
			<a href="${ctx}/admin/services" class="${empty type?'on':''}">全部 <span class="count">${totalAll}</span></a>
			<a href="${ctx}/admin/services?type=baggage" class="${type=='baggage'?'on':''}">行李申报 <span class="count">${totalBaggage}</span></a>
			<a href="${ctx}/admin/services?type=seat" class="${type=='seat'?'on':''}">选座 <span class="count">${totalSeat}</span></a>
			<a href="${ctx}/admin/services?type=travel" class="${type=='travel'?'on':''}">出行服务 <span class="count">${totalTravel}</span></a>
			<a href="${ctx}/admin/services?type=lounge" class="${type=='lounge'?'on':''}">休息室预定 <span class="count">${totalLounge}</span></a>
		</div>

		<div class="tip">共 ${services.size()} 条。受理状态：已受理 → 处理中 → 已完结（可退回）。</div>

		<table class="table table-striped table-bordered" width="100%" cellspacing="0">
			<thead>
				<tr>
					<th>单号</th><th>类型</th><th>舱位</th><th>标题</th><th>航班号</th><th>申报内容 / 备注</th>
					<th>提交人</th><th>联系电话</th><th>提交时间</th><th>状态</th><th>操作</th>
				</tr>
			</thead>
			<tbody>
				<c:forEach items="${services}" var="s">
					<tr>
						<td>${s.orderNo}</td>
						<td>
							<c:choose>
								<c:when test="${s.type=='baggage'}"><span class="label label-primary">行李申报</span></c:when>
								<c:when test="${s.type=='seat'}"><span class="label label-default">选座</span></c:when>
								<c:when test="${s.type=='travel'}"><span class="label label-default">出行服务</span></c:when>
								<c:when test="${s.type=='lounge'}"><span class="label label-info">休息室</span></c:when>
								<c:otherwise><span class="label label-default">${s.type}</span></c:otherwise>
							</c:choose>
						</td>
						<td>
							<c:choose>
								<c:when test="${s.cabin=='头等舱'}"><span class="label label-warning" style="background:#d9a838;">头等舱</span></c:when>
								<c:when test="${s.cabin=='商务舱'}"><span class="label label-warning">商务舱</span></c:when>
								<c:when test="${s.cabin=='经济舱'}"><span class="label label-default" style="background:#2f88bd;">经济舱</span></c:when>
								<c:otherwise><span style="color:#bbb;">—</span></c:otherwise>
							</c:choose>
						</td>
						<td>${s.title}</td>
						<td>${s.flightNo}</td>
						<td class="detail-cell">${s.detail}</td>
						<td>${s.username}</td>
						<td>${s.contactPhone}</td>
						<td>${s.orderDate}</td>
						<td>
							<c:choose>
								<c:when test="${s.status=='已完结'}"><span class="label label-success">${s.status}</span></c:when>
								<c:when test="${s.status=='处理中'}"><span class="label label-warning">${s.status}</span></c:when>
								<c:otherwise><span class="label label-info">${s.status}</span></c:otherwise>
							</c:choose>
						</td>
						<td>
							<c:if test="${s.status!='处理中' and s.status!='已完结'}">
								<a class="btn btn-primary btn-xs" href="${ctx}/admin/services?action=accept&id=${s.id}&type=${type}">受理</a>
							</c:if>
							<c:if test="${s.status!='已完结'}">
								<a class="btn btn-success btn-xs" href="${ctx}/admin/services?action=finish&id=${s.id}&type=${type}">完结</a>
							</c:if>
							<c:if test="${s.status=='已完结'}">
								<a class="btn btn-default btn-xs" href="${ctx}/admin/services?action=reopen&id=${s.id}&type=${type}">退回</a>
							</c:if>
							<a class="btn btn-danger btn-xs" href="${ctx}/admin/services?action=del&id=${s.id}&type=${type}"
								onclick="return confirm('确定删除这条服务单？')">删除</a>
						</td>
					</tr>
				</c:forEach>
				<c:if test="${empty services}">
					<tr><td colspan="11" style="text-align:center;color:#999;padding:40px 0;">还没有服务单</td></tr>
				</c:if>
			</tbody>
		</table>
	</div>
</body>
</html>
