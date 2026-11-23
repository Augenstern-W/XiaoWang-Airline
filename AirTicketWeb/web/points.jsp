<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>里程积分 - 小汪航空</title>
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
	.points-hero{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border-radius:12px;padding:28px;margin-bottom:20px;}
	.points-hero .num{font-size:42px;font-weight:700;}
	.points-hero .label{font-size:14px;opacity:.9;}
	.level-badge{display:inline-block;margin-top:12px;background:rgba(255,255,255,.22);border-radius:16px;padding:5px 18px;font-size:14px;}
	.rule-list li{padding:8px 0;color:#666;font-size:14px;}
	.empty{text-align:center;color:#999;padding:30px 0;}
	table th{background:#f7fafc;}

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
				<c:choose><c:when test="${not empty sessionScope.user.avatar}"><img src="data:image/jpeg;base64,${sessionScope.user.avatar}" alt="头像" style="width:36px;height:36px;border-radius:50%;object-fit:cover;margin-right:8px;"></c:when><c:otherwise><span style="width:36px;height:36px;border-radius:50%;background:#6c5ce7;display:inline-flex;align-items:center;justify-content:center;margin-right:8px;color:#fff;">人</span></c:otherwise></c:choose>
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
			<h3>里程积分</h3>
			<p>您的位置：首页 › 个人中心 › 里程积分</p>
		</div>
	</div>

	<div class="container" style="padding-bottom:50px;">
		<div class="row">
			<div class="col-md-3">
				<div class="side-menu">
					<div class="head">个人中心</div>
					<a href="${ctx}/account">账户管理</a>
					<a href="${ctx}/points" class="active">里程积分</a>
					<a href="${ctx}/passengers">常用乘机人</a>
					<a href="${ctx}/mybaggage">行李申报</a>
				</div>
			</div>
			<div class="col-md-9">
				<div class="points-hero">
					<div class="label">当前可用里程积分</div>
					<div class="num">${sessionScope.user.points}</div>
					<div class="level-badge">会员等级：${level}</div>
					<c:if test="${not empty nextLevel}">
						<div style="margin-top:14px;font-size:13px;">再获得 ${gap} 里程积分可升级为 ${nextLevel}</div>
					</c:if>
					<div style="margin-top:10px;font-size:12.5px;opacity:.88;">
						累计来源：${paidCount} 笔已支付订单，票款合计 ¥${paidTotal}（每 1 元 = 1 里程，退票自动扣回）
					</div>
				</div>

				<div class="panel-card">
					<h4>积分规则</h4>
					<ul class="rule-list">
						<li>每支付 1 元机票票款，累计 1 里程积分；选座、出行服务等附加服务消费不计入里程。</li>
						<li>积分达到 1000 升级为银卡会员，达到 5000 升级为金卡会员。</li>
						<li>里程积分可用于后续兑换优惠券、优选座位等权益（课设模拟）。</li>
					</ul>
				</div>

				<div class="panel-card">
					<h4>近期乘机记录</h4>
					<c:if test="${empty orders}">
						<div class="empty">暂无乘机记录</div>
					</c:if>
					<c:if test="${not empty orders}">
						<table class="table table-striped table-bordered">
							<thead><tr><th>航班号</th><th>航线</th><th>舱位</th><th>票价</th><th>状态</th><th>下单时间</th></tr></thead>
							<tbody>
							<c:forEach items="${orders}" var="o">
								<tr>
									<td>${o.flightNumber}</td>
									<td>${o.startCity} → ${o.endCity}</td>
									<td>${o.grade}</td>
									<td>¥${o.price}</td>
									<td>${o.status}</td>
									<td>${o.orderDate}</td>
								</tr>
							</c:forEach>
							</tbody>
						</table>
					</c:if>
				</div>
			</div>
		</div>
	</div>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script src="${ctx}/default/js/bootstrap.min.js"></script>
	<jsp:include page="/common/footer.jsp"/>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
