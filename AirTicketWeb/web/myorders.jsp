<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>我的订单 - 小汪航空</title>
<link rel="icon" type="image/png" href="${ctx}/default/images/logo-mark.png">
<link href="${ctx}/default/css/bootstrap.min.css" rel="stylesheet">
<link href="${ctx}/admin/asset/css/plugins/font-awesome.min.css" rel="stylesheet">
<style>
	body{background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;margin:0;}
	.brand-bar{background:#16324f;color:#fff;padding:14px 0;}
	.brand-bar .brand{display:flex;align-items:center;font-size:20px;font-weight:700;}
	.brand-bar .fa{margin-right:10px;color:#8e7cf3;}
	.brand-bar .right{display:flex;align-items:center;justify-content:flex-end;}
	.brand-bar a.link{color:#dceeff;margin-left:18px;text-decoration:none;font-size:14px;}
	.main-nav{background:#2f6bd6;}
	.main-nav ul{list-style:none;margin:0;padding:0;display:flex;justify-content:center;}
	.main-nav li a{display:block;color:#fff;padding:14px 26px;font-size:15px;text-decoration:none;}
	.main-nav li.active a{background:rgba(0,0,0,.18);}
	.main-nav li{position:relative;}
	.dropdown-menu{display:block;position:absolute;top:100%;left:0;background:#16324f;min-width:200px;box-shadow:0 8px 20px rgba(0,0,0,.15);z-index:1000;padding:10px 0;opacity:0;visibility:hidden;transform:translateY(-16px);transition:opacity .3s ease,transform .3s ease,visibility 0s linear .3s;pointer-events:none;will-change:transform,opacity;}
	.has-dropdown::after{content:"";position:absolute;top:100%;left:0;right:0;height:12px;}
	.has-dropdown:hover .dropdown-menu{opacity:1;visibility:visible;transform:translateY(0);pointer-events:auto;transition:opacity .3s ease,transform .3s ease,visibility 0s;}
	.main-nav .dropdown-menu a{display:block;color:#fff;padding:10px 18px;font-size:14px;background:transparent;}
	.main-nav .dropdown-menu a:hover{background:transparent;color:#e74c3c;}
	.dropdown-menu.mega{display:flex;min-width:560px;padding:18px 22px;gap:26px;}
	.drop-col{flex:1;}
	.drop-col h6{color:#e8f1ff;font-weight:700;margin:0 0 8px;font-size:14px;}
	.drop-col a{padding:6px 0;}
	.page-title{color:#16324f;font-weight:700;margin:26px 0 18px;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:24px;}
	table th{background:#f7fafc;}
	.status-ok{color:#27ae60;font-weight:600;}
	.empty{text-align:center;color:#999;padding:50px 0;}
	.account-head{background:#2f6bd6;color:#fff;padding:26px 0 30px;margin-bottom:24px;}
	.account-head h3{margin:0 0 8px;font-weight:700;}
	.account-head p{margin:0;font-size:13px;color:#dceeff;}
	.side-menu{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);overflow:hidden;}
	.side-menu .head{padding:18px 20px;color:#16324f;font-weight:700;border-bottom:1px solid #f0f3f6;}
	.side-menu a{display:block;padding:15px 22px;color:#444;text-decoration:none;border-left:4px solid transparent;font-size:15px;}
	.side-menu a:hover{background:#f4f2ff;color:#6c5ce7;}
	.side-menu a.active{border-left-color:#2f6bd6;background:#f0f4ff;color:#2f6bd6;font-weight:700;}
	.order-tabs{display:flex;border-bottom:1px solid #eee;margin-bottom:20px;}
	.order-tabs a{padding:12px 24px;font-size:16px;color:#666;text-decoration:none;border-bottom:3px solid transparent;margin-bottom:-1px;}
	.order-tabs a.active{color:#6c5ce7;border-bottom-color:#6c5ce7;font-weight:700;}
	.tab-pane{display:none;}
	.tab-pane.active{display:block;}
	.inline-form{display:inline-block;margin:0;}
	.inline-form button{cursor:pointer;font-family:inherit;}</style>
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
				<li class="has-dropdown">
					<a href="${ctx}/flights">航班预订</a>
					<div class="dropdown-menu">
						<a href="${ctx}/search.jsp">搜索机票</a>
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
				<li class="has-dropdown active">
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

	<div class="account-head">
		<div class="container">
			<h3>我的订单</h3>
			<p>您的位置：首页 › 个人中心 › 我的订单</p>
		</div>
	</div>

	<div class="container" style="padding:0 15px 50px;">
		<div style="display:flex;justify-content:flex-end;margin-bottom:16px;">
			<a class="btn btn-danger" href="${ctx}/checkout" style="background:#e74c3c;border:none;">去结算 · 查看待支付</a>
		</div>
		<div class="row">
			<div class="col-md-3">
				<div class="side-menu">
					<div class="head">个人中心</div>
					<a href="${ctx}/account">账户管理</a>
					<a href="${ctx}/points">里程积分</a>
					<a href="${ctx}/passengers">常用乘机人</a>
					<a href="${ctx}/mybaggage">行李申报</a>
				</div>
			</div>
			<div class="col-md-9">
			<div class="panel-card">
			<div class="order-tabs">
				<a href="${ctx}/myorders?tab=ticket" data-tab="ticket" class="${activeTab=='ticket'?'active':''}">机票订单</a>
				<a href="${ctx}/myorders?tab=seat" data-tab="seat" class="${activeTab=='seat'?'active':''}">选座订单<c:if test="${not empty seatOrders}"> (${seatOrders.size()})</c:if></a>
				<a href="${ctx}/myorders?tab=travel" data-tab="travel" class="${activeTab=='travel'?'active':''}">出行服务订单<c:if test="${not empty travelOrders}"> (${travelOrders.size()})</c:if></a>
				<a href="${ctx}/myorders?tab=lounge" data-tab="lounge" class="${activeTab=='lounge'?'active':''}">休息室预定<c:if test="${not empty loungeOrders}"> (${loungeOrders.size()})</c:if></a>
			</div>

			<%-- 机票订单 --%>
			<div id="pane-ticket" class="tab-pane ${activeTab=='ticket'?'active':''}">
				<c:if test="${empty orders}">
					<div class="empty">暂无机票订单，去 <a href="${ctx}/flights">查询航班</a> 订票吧</div>
				</c:if>
				<c:if test="${not empty orders}">
					<c:if test="${param.msg == 'commented'}">
						<div style="background:#eafaf1;border-left:4px solid #27ae60;padding:12px 16px;border-radius:8px;color:#1e8449;margin-bottom:14px;">
							评价已提交，情感分析结果已记录，可在后台舆情报表查看。
						</div>
					</c:if>
					<c:if test="${param.msg == 'refunded'}">
						<div style="background:#eafaf1;border-left:4px solid #27ae60;padding:12px 16px;border-radius:8px;color:#1e8449;margin-bottom:14px;">
							退票成功：已按阶梯规则收取 ${param.rate}% 手续费，应退金额 ¥${param.back}。
						</div>
					</c:if>
					<c:if test="${param.msg == 'closed'}">
						<div style="background:#fdf2f2;border-left:4px solid #e74c3c;padding:12px 16px;border-radius:8px;color:#c0392b;margin-bottom:14px;">
							该航班距起飞不足 24 小时，按规则不支持退票。
						</div>
					</c:if>
					<c:if test="${param.msg == 'fail' or param.msg == 'nopower'}">
						<div style="background:#fdf2f2;border-left:4px solid #e74c3c;padding:12px 16px;border-radius:8px;color:#c0392b;margin-bottom:14px;">
							退票未完成，请确认该订单状态后重试。
						</div>
					</c:if>
					<c:if test="${param.msg == 'canceled'}">
						<div style="background:#eafaf1;border-left:4px solid #27ae60;padding:12px 16px;border-radius:8px;color:#1e8449;margin-bottom:14px;">
							订单已取消，占用的座位已经放回库存。
						</div>
					</c:if>
					<c:if test="${param.msg == 'useRefund'}">
						<div style="background:#fdf7ee;border-left:4px solid #e8a33d;padding:12px 16px;border-radius:8px;color:#8a5a15;margin-bottom:14px;">
							已支付的订单不能直接取消，请点该订单右侧的「退票」按阶梯规则办理（座位和里程会一并处理）。
						</div>
					</c:if>
					<table class="table table-striped table-bordered" width="100%">
						<thead>
							<tr>
								<th>订单号</th><th>航班号</th><th>航线</th><th>乘机人</th>
								<th>舱位</th><th>票价</th><th>联系手机</th><th>下单时间</th><th>状态</th><th>操作</th>
							</tr>
						</thead>
						<tbody>
							<c:forEach items="${orders}" var="o">
								<tr>
									<td>${o.orderNo}</td>
									<td>${o.flightNumber}</td>
									<td>${o.startCity} → ${o.endCity}</td>
									<td>${o.passengerName}</td>
									<td>${o.grade}</td>
									<td>¥${o.price}</td>
									<td>${o.contactPhone}</td>
									<td>${o.orderDate}</td>
									<td><span class="status-ok">${o.status}</span>
										<c:if test="${o.status == '已退票' and o.refundAmount > 0}">
											<div style="font-size:12px;color:#8a5a15;margin-top:3px;white-space:nowrap;">
												手续费 ¥${o.refundFeeText}　实退 ¥${o.refundAmountText}
											</div>
										</c:if>
									</td>
									<td>
										<c:if test="${o.status != '已支付'}">
											<form class="inline-form" method="post" action="${ctx}/myorderDelete"
												onsubmit="return confirm('确定取消该订单？取消后占用的座位会放回库存。')">
												<input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
												<input type="hidden" name="orderId" value="${o.orderId}">
												<button type="submit" class="btn btn-danger btn-sm">取消订单</button>
											</form>
										</c:if>
										<c:if test="${o.status == '已支付'}">
											<form class="inline-form" method="post" action="${ctx}/refund"
												onsubmit="return confirm('退票按离起飞的剩余时间收取阶梯手续费，确定退票？')">
												<input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
												<input type="hidden" name="orderId" value="${o.orderId}">
												<button type="submit" class="btn btn-warning btn-sm">退票</button>
											</form>
											<a class="btn btn-info btn-sm" href="${ctx}/comment?flightId=${o.flightId}&orderId=${o.orderId}&flightNumber=${o.flightNumber}">评价</a>
										</c:if>
									</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>
				</c:if>
			</div>

			<%-- 选座订单 --%>
			<div id="pane-seat" class="tab-pane ${activeTab=='seat'?'active':''}">
				<c:if test="${empty seatOrders}">
					<div class="empty">暂无选座订单，可在 <a href="${ctx}/service.jsp?code=seat">预选座位</a> 中办理选座</div>
				</c:if>
				<c:if test="${not empty seatOrders}">
					<table class="table table-striped table-bordered" width="100%">
						<thead>
							<tr>
								<th>订单号</th><th>座位号</th><th>航班号</th><th>费用</th><th>联系电话</th>
								<th>提交时间</th><th>状态</th><th>操作</th>
							</tr>
						</thead>
						<tbody>
							<c:forEach items="${seatOrders}" var="s">
								<tr>
									<td>${s.orderNo}</td>
									<td>${s.detail}</td>
									<td>${s.flightNo}</td>
									<td><c:choose><c:when test="${s.price > 0}">¥${s.price}</c:when><c:otherwise>免费</c:otherwise></c:choose></td>
									<td>${s.contactPhone}</td>
									<td>${s.orderDate}</td>
									<td><span class="status-ok">${s.status}</span></td>
									<td>
										<a class="btn btn-danger btn-sm" href="${ctx}/serviceOrderDelete?id=${s.id}&tab=seat"
											onclick="return confirm('确定取消该选座订单？')">取消</a>
									</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>
				</c:if>
			</div>

			<%-- 出行服务订单 --%>
			<div id="pane-travel" class="tab-pane ${activeTab=='travel'?'active':''}">
				<c:if test="${empty travelOrders}">
					<div class="empty">暂无出行服务订单，可在 <a href="${ctx}/service.jsp?code=travel">出行服务</a> 中提交申请</div>
				</c:if>
				<c:if test="${not empty travelOrders}">
					<table class="table table-striped table-bordered" width="100%">
						<thead>
							<tr>
								<th>订单号</th><th>服务类型</th><th>备注</th><th>航班号</th><th>费用</th><th>联系电话</th>
								<th>提交时间</th><th>状态</th><th>操作</th>
							</tr>
						</thead>
						<tbody>
							<c:forEach items="${travelOrders}" var="s">
								<tr>
									<td>${s.orderNo}</td>
									<td>${s.title}</td>
									<td>${s.detail}</td>
									<td>${s.flightNo}</td>
									<td><c:choose><c:when test="${s.price > 0}">¥${s.price}</c:when><c:otherwise>免费</c:otherwise></c:choose></td>
									<td>${s.contactPhone}</td>
									<td>${s.orderDate}</td>
									<td><span class="status-ok">${s.status}</span></td>
									<td>
										<a class="btn btn-danger btn-sm" href="${ctx}/serviceOrderDelete?id=${s.id}&tab=travel"
											onclick="return confirm('确定取消该服务申请？')">取消</a>
									</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>
				</c:if>
			</div>

			<div id="pane-lounge" class="tab-pane ${activeTab=='lounge'?'active':''}">
				<c:if test="${empty loungeOrders}">
					<div class="empty">暂无休息室预定，可在 <a href="${ctx}/service.jsp?code=lounge">休息室预定</a> 中办理</div>
				</c:if>
				<c:if test="${not empty loungeOrders}">
					<table class="table table-striped table-bordered" width="100%">
						<thead>
							<tr>
								<th>订单号</th><th>服务类型</th><th>备注</th><th>航班号</th><th>费用</th><th>联系电话</th>
								<th>提交时间</th><th>状态</th><th>操作</th>
							</tr>
						</thead>
						<tbody>
							<c:forEach items="${loungeOrders}" var="s">
								<tr>
									<td>${s.orderNo}</td>
									<td>${s.title}</td>
									<td>${s.detail}</td>
									<td>${s.flightNo}</td>
									<td><c:choose><c:when test="${s.price > 0}">¥${s.price}</c:when><c:otherwise>免费</c:otherwise></c:choose></td>
									<td>${s.contactPhone}</td>
									<td>${s.orderDate}</td>
									<td><span class="status-ok">${s.status}</span></td>
									<td>
										<a class="btn btn-danger btn-sm" href="${ctx}/serviceOrderDelete?id=${s.id}&tab=lounge"
											onclick="return confirm('确定取消该休息室预定？')">取消</a>
									</td>
								</tr>
							</c:forEach>
						</tbody>
					</table>
				</c:if>
			</div>
			</div>
			</div>
		</div>
	</div>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script src="${ctx}/default/js/bootstrap.min.js"></script>
<script>
	function activateTab(tab){
		if(!tab){ tab="ticket"; }
		$(".order-tabs a").removeClass("active");
		$(".tab-pane").removeClass("active");
		$('.order-tabs a[data-tab="'+tab+'"]').addClass("active");
		$("#pane-"+tab).addClass("active");
	}
	$(function(){
		var m=location.search.match(/[?&]tab=([^&]+)/);
		var tab=m?decodeURIComponent(m[1]):"ticket";
		activateTab(tab);
		$(".order-tabs a").click(function(e){
			e.preventDefault();
			activateTab($(this).data("tab"));
			if(window.history && history.replaceState){
				history.replaceState(null,"",location.pathname+"?tab="+$(this).data("tab"));
			}
		});
	});
</script>
	<jsp:include page="/common/footer.jsp"/>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
