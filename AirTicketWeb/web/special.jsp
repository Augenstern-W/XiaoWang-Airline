<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ page import="com.air.model.Flight,com.air.dao.FlightDao,java.util.*"%>
<%
	pageContext.setAttribute("ctx", request.getContextPath());
	List<Flight> deals = new FlightDao().listAll();
	Collections.sort(deals, new Comparator<Flight>() {
		public int compare(Flight a, Flight b) {
			return Double.compare(a.getLowPrice(), b.getLowPrice());
		}
	});
	pageContext.setAttribute("deals", deals);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>特惠机票 - 小汪航空</title>
<link rel="icon" type="image/png" href="${ctx}/default/images/logo-mark.png">
<link href="${ctx}/default/css/bootstrap.min.css" rel="stylesheet">
<link href="${ctx}/admin/asset/css/plugins/font-awesome.min.css" rel="stylesheet">
<style>
	body{background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;margin:0;}
	.brand-bar{background:#16324f;color:#fff;padding:14px 0;}
	.brand-bar .brand{display:flex;align-items:center;font-size:20px;font-weight:700;}
	.brand-bar .right{display:flex;align-items:center;justify-content:flex-end;}
	.avatar{width:36px;height:36px;border-radius:50%;background:#6c5ce7;display:inline-flex;align-items:center;justify-content:center;margin-right:8px;}
	.btn-portal{background:#6c5ce7;color:#fff;border:none;border-radius:20px;padding:8px 22px;}
	.brand-bar a.link{color:#dceeff;margin-left:18px;text-decoration:none;font-size:14px;}
	.main-nav{background:#2f6bd6;}
	.main-nav ul{list-style:none;margin:0;padding:0;display:flex;justify-content:center;}
	.main-nav li a{display:block;color:#fff;padding:14px 26px;font-size:15px;text-decoration:none;}
	.main-nav li:hover a,.main-nav li.active a{background:rgba(0,0,0,.18);}
	.main-nav li:hover .dropdown-menu a,.main-nav li.active .dropdown-menu a{background:transparent;}
	.main-nav li{position:relative;}
	.dropdown-menu{display:block;position:absolute;top:100%;left:0;background:#16324f;min-width:200px;box-shadow:0 8px 20px rgba(0,0,0,.15);z-index:1000;padding:10px 0;opacity:0;visibility:hidden;transform:translateY(-16px);transition:opacity .3s ease,transform .3s ease,visibility 0s linear .3s;pointer-events:none;}
	.has-dropdown::after{content:"";position:absolute;top:100%;left:0;right:0;height:12px;}
	.has-dropdown:hover .dropdown-menu{opacity:1;visibility:visible;transform:translateY(0);pointer-events:auto;transition:opacity .3s ease,transform .3s ease,visibility 0s;}
	.main-nav .dropdown-menu a{display:block;color:#fff;padding:10px 18px;font-size:14px;background:transparent;}
	.main-nav .dropdown-menu a:hover{background:transparent;color:#e74c3c;}
	.dropdown-menu.mega{display:flex;min-width:560px;padding:18px 22px;gap:26px;}
	.drop-col{flex:1;}
	.drop-col h6{color:#e8f1ff;font-weight:700;margin:0 0 8px;font-size:14px;}
	.drop-col a{padding:6px 0;}
	.page-head{background:linear-gradient(135deg,#16324f,#2f6bd6);color:#fff;padding:36px 0;}
	.page-head h2{margin:0;font-size:26px;font-weight:700;}
	.page-head p{margin:8px 0 0;color:#dceeff;}
	.deal-wrap{padding:34px 0 60px;}
	.deal-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:22px 24px;margin-bottom:18px;display:flex;align-items:center;gap:24px;flex-wrap:wrap;}
	.deal-tag{flex:0 0 auto;background:linear-gradient(135deg,#e74c3c,#ff7a45);color:#fff;border-radius:8px;padding:8px 14px;font-weight:700;font-size:14px;}
	.deal-tag.normal{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);}
	.deal-route{flex:1;min-width:260px;}
	.deal-route .fno{font-size:16px;font-weight:700;color:#16324f;}
	.deal-route .cities{font-size:18px;font-weight:700;color:#16324f;margin-top:4px;}
	.deal-route .times{color:#888;font-size:13px;margin-top:4px;}
	.deal-price{flex:0 0 auto;text-align:right;}
	.deal-price .p{color:#ff6a00;font-size:26px;font-weight:700;}
	.deal-price .p small{font-size:13px;color:#999;font-weight:400;}
	.deal-price .seat{color:#888;font-size:12px;}
	.btn-book{background:#6c5ce7;border:none;border-radius:8px;padding:10px 28px;color:#fff;font-size:15px;}
	.btn-book:hover{background:#5a4bd1;color:#fff;}
	.btn-book[disabled]{background:#bbb;}
	.empty{text-align:center;color:#999;padding:50px 0;}
	.note{color:#888;font-size:13px;margin-bottom:18px;}
</style>
</head>
<body>
	<div class="brand-bar">
		<div class="container" style="display:flex;justify-content:space-between;align-items:center;">
			<div class="brand"><img src="${ctx}/default/images/logo-mark.png" alt="小汪航空" style="height:36px;width:auto;margin-right:10px;border-radius:6px;background:#fff;padding:3px 8px;">小汪航空</div>
			<div class="right">
				<c:choose>
					<c:when test="${not empty sessionScope.user}">
						<c:choose><c:when test="${not empty sessionScope.user.avatar}"><img class="avatar" src="data:image/jpeg;base64,${sessionScope.user.avatar}" alt="头像" style="object-fit:cover;"></c:when><c:otherwise><span class="avatar">人</span></c:otherwise></c:choose>
						<span>${sessionScope.user.username}</span>
						<a class="link" href="${ctx}/account">个人中心</a>
						<a class="link" href="${ctx}/logout">退出</a>
					</c:when>
					<c:otherwise>
						<a class="btn-portal" href="${ctx}/login.jsp">登录 / 注册</a>
					</c:otherwise>
				</c:choose>
			</div>
		</div>
	</div>
	<nav class="main-nav">
		<div class="container">
			<ul>
				<li><a href="${ctx}/flights">首页</a></li>
				<li class="has-dropdown active">
					<a href="${ctx}/flights">航班预订</a>
					<div class="dropdown-menu">
						<a href="${ctx}/flights">搜索机票</a>
						<a href="${ctx}/special.jsp">特惠机票</a>
						<a href="${ctx}/faq.jsp">常见问题</a>
					</div>
				</li>
				<li class="has-dropdown">
					<a href="${ctx}/services.jsp">服务办理</a>
					<div class="dropdown-menu mega">
						<div class="drop-col">
							<h6>查询与申报</h6>
							<a href="${ctx}/service.jsp?code=timetable">航班时刻表</a>
							<a href="${ctx}/service.jsp?code=status">航班动态查询</a>
							<a href="${ctx}/service.jsp?code=baggage">行李损坏及丢失申报</a>
						</div>
						<div class="drop-col">
							<h6>客票服务</h6>
							<a href="${ctx}/service.jsp?code=change">客票变更</a>
						</div>
						<div class="drop-col">
							<h6>产品服务</h6>
							<a href="${ctx}/service.jsp?code=seat">预选座位</a>
							<a href="${ctx}/service.jsp?code=travel">出行服务</a>
							<a href="${ctx}/service.jsp?code=consign">行李托运</a>
							<a href="${ctx}/service.jsp?code=lounge">休息室预定</a>
						</div>
						<div class="drop-col">
							<h6>办理乘机</h6>
							<a href="${ctx}/service.jsp?code=checkin">办理值机</a>
							<a href="${ctx}/service.jsp?code=boarding">补打登机牌</a>
						</div>
					</div>
				</li>
				<li class="has-dropdown">
					<a href="${ctx}/myorders">我的订单</a>
					<div class="dropdown-menu">
						<a href="${ctx}/myorders?tab=ticket">机票订单</a>
						<a href="${ctx}/myorders?tab=seat">选座订单</a>
						<a href="${ctx}/myorders?tab=travel">出行服务订单</a>
					</div>
				</li>
				<li><a href="${ctx}/about">系统简介</a></li>
			</ul>
		</div>
	</nav>

	<div class="page-head">
		<div class="container">
			<h2>特惠机票</h2>
			<p>按经济舱票价从低到高排序，低价航线早知道</p>
		</div>
	</div>

	<div class="container deal-wrap">
		<p class="note">以下价格均为经济舱单人含税票价（课设模拟数据），点击预订进入订票流程。</p>
		<c:if test="${empty deals}"><div class="empty">暂无特惠航班</div></c:if>
		<c:forEach items="${deals}" var="f" varStatus="st">
			<div class="deal-card">
				<c:choose>
					<c:when test="${st.index < 3}"><span class="deal-tag">特惠 TOP${st.index + 1}</span></c:when>
					<c:otherwise><span class="deal-tag normal">低价</span></c:otherwise>
				</c:choose>
				<div class="deal-route">
					<div class="fno">${f.flightNumber}</div>
					<div class="cities">${f.startCity} → ${f.endCity}</div>
					<div class="times">${f.startTime} — ${f.endTime}　${f.startAir} → ${f.endAir}</div>
				</div>
				<div class="deal-price">
					<div class="p">¥${f.lowPrice}<small> 起</small></div>
					<div class="seat">经济舱剩余 ${f.lowSeat} 座</div>
				</div>
				<c:choose>
					<c:when test="${f.lowSeat > 0}"><a class="btn-book" href="${ctx}/book?flightId=${f.flightId}">预订</a></c:when>
					<c:otherwise><button class="btn-book" disabled>已售罄</button></c:otherwise>
				</c:choose>
			</div>
		</c:forEach>
	</div>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script src="${ctx}/default/js/bootstrap.min.js"></script>
	<jsp:include page="/common/footer.jsp"/>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
