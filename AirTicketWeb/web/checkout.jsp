<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>结算支付 - 小汪航空</title>
<link rel="icon" type="image/png" href="${ctx}/default/images/logo-mark.png">
<link href="${ctx}/default/css/bootstrap.min.css" rel="stylesheet">
<style>
	body{background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;margin:0;}
	.brand-bar{background:#16324f;color:#fff;padding:14px 0;}
	.brand-bar .brand{display:flex;align-items:center;font-size:20px;font-weight:700;}
	.brand-bar .right{display:flex;align-items:center;justify-content:flex-end;}
	.brand-bar a.link{color:#dceeff;margin-left:18px;text-decoration:none;font-size:14px;}
	.avatar{width:36px;height:36px;border-radius:50%;background:#6c5ce7;display:inline-flex;align-items:center;justify-content:center;margin-right:8px;color:#fff;}
	.main-nav{background:#2f6bd6;}
	.main-nav ul{list-style:none;margin:0;padding:0;display:flex;justify-content:center;}
	.main-nav li a{display:block;color:#fff;padding:14px 26px;font-size:15px;text-decoration:none;}
	.main-nav li{position:relative;}
	.wrap{padding:26px 0 60px;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:26px;margin-bottom:20px;}
	.panel-card h3{margin-top:0;color:#16324f;font-weight:700;border-left:4px solid #6c5ce7;padding-left:10px;}
	table th{background:#f7fafc;}
	table th,table td{text-align:center;vertical-align:middle;}
	.summary{background:#16324f;color:#fff;border-radius:12px;padding:22px 26px;}
	.summary .row-line{display:flex;justify-content:space-between;font-size:15px;margin:8px 0;}
	.summary .total{border-top:1px solid rgba(255,255,255,.25);margin-top:14px;padding-top:14px;font-size:20px;font-weight:700;}
	.btn-pay{width:100%;height:48px;border:none;border-radius:10px;font-size:17px;font-weight:700;background:linear-gradient(135deg,#e74c3c,#ff7675);color:#fff;margin-top:18px;}
	.pay-method{margin-top:16px;}
	.pay-method label{display:block;padding:10px 14px;border:1px solid #eee;border-radius:8px;margin-bottom:10px;color:#555;}
	.pay-method label.active{border-color:#6c5ce7;background:#f4f2ff;color:#6c5ce7;}
	.success{background:#eafaf1;border-left:4px solid #27ae60;color:#27ae60;padding:14px 18px;border-radius:8px;margin-bottom:18px;}
	.empty{text-align:center;color:#999;padding:30px 0;}
	.section-title{color:#16324f;font-weight:700;margin:18px 0 10px;}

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
				<c:choose><c:when test="${not empty sessionScope.user.avatar}"><img class="avatar" src="data:image/jpeg;base64,${sessionScope.user.avatar}" alt="头像" style="object-fit:cover;"></c:when><c:otherwise><span class="avatar">人</span></c:otherwise></c:choose>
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
				<li><a href="${ctx}/services.jsp">服务办理</a></li>
				<li><a href="${ctx}/myorders">我的订单</a></li>
				<li><a href="${ctx}/about">系统简介</a></li>
			</ul>
		</div>
	</nav>

	<div class="container wrap">
		<div class="panel-card">
			<h3>结算汇总</h3>
			<p style="color:#888;font-size:14px;">已为您汇总待支付的机票、选座与出行服务，确认无误后统一付款。</p>

			<c:if test="${param.paid == 1}">
				<div class="success">支付成功！机票与服务订单均已更新为「已支付」，可在我的订单中查看。</div>
			</c:if>

			<c:if test="${empty pendingOrders and empty pendingSeat and empty pendingTravel}">
				<div class="empty">暂无待支付订单。去 <a href="${ctx}/flights">查询航班</a> 或 <a href="${ctx}/services.jsp">办理服务</a> 吧。</div>
			</c:if>

			<c:if test="${not empty pendingOrders or not empty pendingSeat or not empty pendingTravel}">
				<div class="section-title">机票订单</div>
				<c:if test="${empty pendingOrders}">
					<div class="empty" style="padding:16px 0;">暂无待支付机票</div>
				</c:if>
				<c:if test="${not empty pendingOrders}">
					<table class="table table-striped table-bordered">
						<thead><tr><th>订单号</th><th>航班号</th><th>航线</th><th>乘机人</th><th>舱位</th><th>票价</th><th>状态</th></tr></thead>
						<tbody>
						<c:forEach items="${pendingOrders}" var="o">
							<tr>
								<td>${o.orderNo}</td>
								<td>${o.flightNumber}</td>
								<td>${o.startCity} → ${o.endCity}</td>
								<td>${o.passengerName}</td>
								<td>${o.grade}</td>
								<td>¥${o.price}</td>
								<td>${o.status}</td>
							</tr>
						</c:forEach>
						</tbody>
					</table>
				</c:if>

				<div class="section-title">选座订单</div>
				<c:if test="${empty pendingSeat}">
					<div class="empty" style="padding:16px 0;">暂无待支付选座</div>
				</c:if>
				<c:if test="${not empty pendingSeat}">
					<table class="table table-striped table-bordered">
						<thead><tr><th>订单号</th><th>座位</th><th>航班号</th><th>费用</th><th>状态</th></tr></thead>
						<tbody>
						<c:forEach items="${pendingSeat}" var="s">
							<tr>
								<td>${s.orderNo}</td>
								<td>${s.detail}</td>
								<td>${s.flightNo}</td>
								<td><c:choose><c:when test="${s.price > 0}">¥${s.price}</c:when><c:otherwise>免费</c:otherwise></c:choose></td>
								<td>${s.status}</td>
							</tr>
						</c:forEach>
						</tbody>
					</table>
				</c:if>

				<div class="section-title">出行服务订单</div>
				<c:if test="${empty pendingTravel}">
					<div class="empty" style="padding:16px 0;">暂无待支付出行服务</div>
				</c:if>
				<c:if test="${not empty pendingTravel}">
					<table class="table table-striped table-bordered">
						<thead><tr><th>订单号</th><th>服务类型</th><th>备注</th><th>航班号</th><th>费用</th><th>状态</th></tr></thead>
						<tbody>
						<c:forEach items="${pendingTravel}" var="s">
							<tr>
								<td>${s.orderNo}</td>
								<td>${s.title}</td>
								<td>${s.detail}</td>
								<td>${s.flightNo}</td>
								<td><c:choose><c:when test="${s.price > 0}">¥${s.price}</c:when><c:otherwise>免费</c:otherwise></c:choose></td>
								<td>${s.status}</td>
							</tr>
						</c:forEach>
						</tbody>
					</table>
				</c:if>

				<div class="summary">
					<div class="row-line"><span>机票小计</span><span>¥${ticketTotal}</span></div>
					<div class="row-line"><span>服务小计（选座 / 出行服务）</span><span>¥${serviceTotal}</span></div>
					<div class="row-line total"><span>应付总额</span><span>¥${total}</span></div>
				</div>

				<form method="post" action="${ctx}/pay"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
					<div class="pay-method">
						<label class="active"><input type="radio" name="payWay" value="wechat" checked> 微信支付</label>
						<label><input type="radio" name="payWay" value="alipay"> 支付宝</label>
						<label><input type="radio" name="payWay" value="card"> 银行卡支付</label>
					</div>
					<button class="btn-pay" type="submit">确认支付 ¥${total}</button>
				</form>
			</c:if>
		</div>
	</div>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script>
	$(function(){
		$(".pay-method label").click(function(){
			$(".pay-method label").removeClass("active");
			$(this).addClass("active");
		});
	});
</script>
	<jsp:include page="/common/footer.jsp"/>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
