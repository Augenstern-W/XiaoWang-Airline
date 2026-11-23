<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>航班评价 - 小汪航空</title>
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
	.card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:26px;margin:26px auto;max-width:720px;}
	h4{margin:0 0 6px;color:#16324f;font-weight:700;border-left:4px solid #6c5ce7;padding-left:10px;}
	.tip{font-size:13px;color:#8a94a6;margin:10px 0 18px;line-height:1.7;}
	.flight-line{background:#f6f8ff;border-radius:10px;padding:12px 16px;margin-bottom:18px;font-size:14px;color:#2f6bd6;font-weight:600;}
	textarea{width:100%;min-height:120px;border:1px solid #dcdfe6;border-radius:8px;padding:10px;font-size:14px;resize:vertical;}
	.btn-purple{background:#6c5ce7;border:none;border-radius:8px;padding:10px 26px;color:#fff;}
	.btn-purple:hover{background:#5a4bd1;color:#fff;}
	.btn-plain{background:#fff;border:1px solid #d7dbe3;border-radius:8px;padding:9px 22px;color:#555;}
	.alert{font-size:13px;}
	label{font-size:13px;color:#666;}
</style>
</head>
<body>
	<div class="brand-bar">
		<div class="container" style="display:flex;justify-content:space-between;align-items:center;">
			<div class="brand"><img src="${ctx}/default/images/logo-mark.png" alt="小汪航空" style="height:36px;width:auto;margin-right:10px;border-radius:6px;background:#fff;padding:3px 8px;">小汪航空</div>
			<div class="right">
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

	<div class="card">
		<h4>评价这次飞行</h4>
		<p class="tip">提交时会先过一遍敏感词，再用情感分析自动标成「正面 / 负面」，后台据此统计好评率。</p>

		<c:if test="${not empty msg}"><div class="alert alert-warning">${msg}</div></c:if>

		<div class="flight-line">
			<c:choose>
				<c:when test="${not empty param.flightNumber}">航班 ${param.flightNumber}</c:when>
				<c:otherwise>航班编号 ${param.flightId}</c:otherwise>
			</c:choose>
			· 订单号 ${param.orderId}
		</div>

		<form method="post" action="${ctx}/comment"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
			<input type="hidden" name="flightId" value="${param.flightId}">
			<input type="hidden" name="orderId" value="${param.orderId}">
			<label>评价内容（300 字以内）</label>
			<textarea name="content" maxlength="300" placeholder="比如：航班很准时，空乘态度不错；或者：延误两个小时，体验一般">${param.content}</textarea>
			<div style="margin-top:18px;display:flex;gap:10px;">
				<button type="submit" class="btn-purple">提交评价</button>
				<a class="btn-plain" style="text-decoration:none;line-height:24px;" href="${ctx}/myorders">返回我的订单</a>
			</div>
		</form>
	</div>
	<jsp:include page="/common/footer.jsp"/>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
