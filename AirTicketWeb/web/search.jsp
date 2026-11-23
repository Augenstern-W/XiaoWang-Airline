<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ page import="com.air.model.Flight,com.air.model.TransferRoute,com.air.model.TripOption,com.air.dao.FlightDao,java.util.*"%>
<%
	pageContext.setAttribute("ctx", request.getContextPath());
	String tripType = request.getParameter("tripType");
	if (tripType == null || tripType.trim().isEmpty()) tripType = "oneway";
	String from = request.getParameter("fromCity");
	String to = request.getParameter("toCity");
	String departDate = request.getParameter("departDate");
	String returnDate = request.getParameter("returnDate");
	String adult = request.getParameter("adult");
	String child = request.getParameter("child");
	String infant = request.getParameter("infant");
	String promo = request.getParameter("promo");
	if (adult == null || adult.isEmpty()) adult = "1";
	if (child == null || child.isEmpty()) child = "0";
	if (infant == null || infant.isEmpty()) infant = "0";
	boolean searched = request.getParameter("searched") != null;

	List<Flight> outbound = new ArrayList<Flight>();
	List<Flight> inbound = new ArrayList<Flight>();
	if (searched && from != null && to != null && !from.trim().isEmpty() && !to.trim().isEmpty()) {
		FlightDao dao = new FlightDao();
		outbound = dao.search(from.trim(), to.trim());
		if ("round".equals(tripType)) {
			inbound = dao.search(to.trim(), from.trim());
		}
	}
	List<TransferRoute> transfers = new ArrayList<TransferRoute>();
	if (searched && outbound.isEmpty() && from != null && to != null
			&& !from.trim().isEmpty() && !to.trim().isEmpty()) {
		transfers = new FlightDao().transferRoutes(from.trim(), to.trim(), 3);
	}
	pageContext.setAttribute("transfers", transfers);
	List<TripOption> plans = new ArrayList<TripOption>();
	if (searched && from != null && to != null && !from.trim().isEmpty() && !to.trim().isEmpty()) {
		plans = new FlightDao().planTrips(from.trim(), to.trim(), 3);
	}
	pageContext.setAttribute("plans", plans);
	pageContext.setAttribute("tripType", tripType);
	pageContext.setAttribute("fromCity", from);
	pageContext.setAttribute("toCity", to);
	pageContext.setAttribute("departDate", departDate);
	pageContext.setAttribute("returnDate", returnDate);
	pageContext.setAttribute("adult", adult);
	pageContext.setAttribute("child", child);
	pageContext.setAttribute("infant", infant);
	pageContext.setAttribute("promo", promo);
	pageContext.setAttribute("searched", searched);
	pageContext.setAttribute("outbound", outbound);
	pageContext.setAttribute("inbound", inbound);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>搜索机票 - 小汪航空</title>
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
	/* 步骤条 */
	.steps{background:#e9edf3;padding:26px 0 20px;}
	.steps ul{list-style:none;display:flex;justify-content:space-between;margin:0 auto;padding:0;max-width:1100px;}
	.steps li{flex:1;text-align:center;position:relative;color:#8a93a3;font-size:14px;}
	.steps li::before{content:"";position:absolute;top:14px;left:-50%;width:100%;height:2px;background:#cfd6e0;}
	.steps li:first-child::before{display:none;}
	.steps .dot{position:relative;z-index:1;display:inline-flex;width:30px;height:30px;border-radius:50%;background:#cfd6e0;color:#fff;align-items:center;justify-content:center;font-size:13px;margin-bottom:6px;}
	.steps li.cur{color:#6c5ce7;font-weight:700;}
	.steps li.cur .dot{background:#6c5ce7;}
	.steps li.cur::before{background:#6c5ce7;}
	/* 搜索卡片 */
	.search-panel{background:#fff;border-radius:12px;box-shadow:0 6px 24px rgba(0,0,0,.08);padding:28px 32px;margin:-8px auto 30px;max-width:1100px;}
	.search-panel h4{text-align:center;color:#16324f;font-weight:700;margin:0 0 24px;}
	.search-panel h4 .fa{color:#6c5ce7;margin-right:8px;}
	.form-row{display:flex;gap:12px;align-items:flex-end;flex-wrap:wrap;margin-bottom:16px;}
	.f-item{flex:1;min-width:140px;}
	.f-item label{display:block;color:#888;font-size:13px;margin-bottom:6px;}
	.f-item input,.f-item select{width:100%;height:46px;border:1px solid #d7dee8;border-radius:8px;padding:0 12px;font-size:15px;background:#fff;}
	.f-item input:focus,.f-item select:focus{outline:none;border-color:#6c5ce7;box-shadow:0 0 0 3px rgba(108,92,231,.12);}
	.city-pair{display:flex;gap:8px;}
	.city-pair select.region{flex:0 0 44%;}
	.city-pair > .cc-box{flex:1 1 auto;}
	.city-pair > .cc-box:first-child{flex:0 0 44%;}
	.swap-btn{flex:0 0 36px;height:46px;line-height:46px;text-align:center;color:#6c5ce7;font-size:20px;cursor:pointer;}
	.trip-radios{display:flex;gap:14px;flex:0 0 auto;padding-bottom:14px;}
	.trip-radios label{margin:0;font-size:14px;color:#555;cursor:pointer;white-space:nowrap;}
	.trip-radios input{margin-right:5px;}
	.pax-box{position:relative;}
	.pax-display{width:100%;height:46px;border:1px solid #d7dee8;border-radius:8px;padding:0 12px;font-size:15px;background:#fff;display:flex;align-items:center;justify-content:space-between;cursor:pointer;color:#16324f;}
	.pax-display .fa{color:#6c5ce7;}
	.pax-panel{display:none;position:absolute;top:52px;left:0;right:0;background:#fff;border:1px solid #e3ddff;border-radius:10px;box-shadow:0 10px 26px rgba(0,0,0,.12);padding:16px;z-index:50;}
	.pax-panel.open{display:block;}
	.pax-panel .prow{display:flex;align-items:center;justify-content:space-between;margin-bottom:10px;font-size:14px;color:#555;}
	.pax-panel select{width:90px;height:34px;border:1px solid #d7dee8;border-radius:6px;padding:0 8px;}
	.pax-ok{width:100%;height:36px;background:#6c5ce7;color:#fff;border:none;border-radius:6px;margin-top:4px;}
	.nonstop{display:flex;align-items:center;gap:6px;color:#555;font-size:14px;white-space:nowrap;padding-bottom:14px;}
	.btn-go{flex:0 0 auto;height:46px;background:#6c5ce7;border:none;border-radius:8px;color:#fff;font-size:16px;font-weight:700;padding:0 34px;}
	.btn-go:hover{background:#5a4bd1;color:#fff;}
	.multi-tip{display:none;margin-top:4px;color:#888;font-size:13px;}
	.pax-summary{color:#888;font-size:13px;margin-left:12px;}
	.promo-tip{background:#faf9ff;border-left:3px solid #6c5ce7;padding:10px 14px;border-radius:6px;color:#666;font-size:13px;margin-bottom:16px;}
	.about-box{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:28px 30px;margin:30px auto;max-width:1100px;}
	.about-box h3{color:#16324f;font-weight:700;margin:0 0 12px;border-left:4px solid #6c5ce7;padding-left:10px;}
	.about-box p{color:#666;font-size:14px;line-height:1.9;margin:0;}
	/* 结果 */
	.result-wrap{max-width:1100px;margin:0 auto 50px;}
	.result-title{color:#16324f;font-weight:700;font-size:18px;margin:24px 0 14px;border-left:4px solid #6c5ce7;padding-left:10px;}
	.rec-box{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:18px 22px;margin-bottom:18px;}
	.rec-head{color:#16324f;font-weight:700;font-size:16px;margin-bottom:14px;}
	.rec-head span{color:#98a0ae;font-weight:400;font-size:13px;margin-left:10px;}
	.rec-item{display:flex;align-items:center;gap:14px;padding:11px 0;border-top:1px dashed #e6eaf0;font-size:14px;color:#555;flex-wrap:wrap;}
	.rec-item:first-child{border-top:none;}
	.rec-rank{width:22px;height:22px;border-radius:50%;background:#6c5ce7;color:#fff;font-size:12px;display:inline-flex;align-items:center;justify-content:center;}
	.rec-tag{font-size:12px;padding:2px 9px;border-radius:10px;color:#fff;}
	.rec-tag.direct{background:#2f6bd6;}
	.rec-tag.transfer{background:#e67e22;}
	.rec-no{font-weight:700;color:#16324f;min-width:150px;}
	.rec-time{color:#7a8494;min-width:290px;}
	.rec-price{color:#e74c3c;font-weight:700;min-width:80px;}
	.rec-reason{color:#98a0ae;font-size:13px;flex:1;}
	.rec-btn{background:#6c5ce7;color:#fff;border-radius:16px;padding:5px 14px;font-size:13px;text-decoration:none;}
	.rec-btn:hover{background:#5a4bd1;color:#fff;}
	.flight-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);margin-bottom:16px;overflow:hidden;}
	.flight-head{display:flex;align-items:center;gap:20px;padding:16px 22px;flex-wrap:wrap;}
	.flight-no{font-size:16px;font-weight:700;color:#16324f;}
	.route{display:flex;align-items:center;gap:18px;flex:1;}
	.route .time{font-size:18px;font-weight:700;color:#16324f;}
	.route .city{font-size:12px;color:#999;}
	.route .line{color:#bbb;font-size:13px;}
	.cabin-row{display:flex;align-items:center;padding:12px 22px;border-top:1px solid #f0f3f6;font-size:14px;}
	.cabin-row .cabin{flex:0 0 130px;font-weight:600;}
	.cabin-row .seat{flex:0 0 150px;color:#666;}
	.cabin-row .price{flex:1;color:#ff6a00;font-weight:700;font-size:18px;}
	.btn-book{background:#6c5ce7;border:none;border-radius:6px;padding:7px 24px;color:#fff;}
	.btn-book:hover{background:#5a4bd1;color:#fff;}
	.btn-book[disabled]{background:#bbb;}
	.empty{background:#fff;border-radius:12px;text-align:center;color:#999;padding:44px 0;box-shadow:0 2px 10px rgba(0,0,0,.07);}
	.badge-ok{background:#27ae60;color:#fff;padding:2px 10px;border-radius:10px;font-size:12px;}
	.badge-delay{background:#e74c3c;color:#fff;padding:2px 10px;border-radius:10px;font-size:12px;}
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

	<div class="steps">
		<ul>
			<li class="cur"><span class="dot">1</span><br>航班查询</li>
			<li><span class="dot">2</span><br>航班选择</li>
			<li><span class="dot">3</span><br>航班概况</li>
			<li><span class="dot">4</span><br>填写信息</li>
			<li><span class="dot">5</span><br>订单支付</li>
			<li><span class="dot">6</span><br>订单完成</li>
		</ul>
	</div>

	<div class="search-panel">
		<h4><i class="fa fa-plane"></i>机票</h4>
		<form method="get" action="${ctx}/search.jsp" id="searchForm">
			<input type="hidden" name="searched" value="1">
			<div class="form-row">
				<div class="f-item">
					<label>起飞城市（先选省份，再选城市）</label>
					<div class="city-pair">
						<select class="region city-select" id="fromRegion" data-ph="输入或选择地区" data-pool="region" data-empty="没有匹配的地区，试试写省或国家"></select>
						<select name="fromCity" id="fromCity" class="city-select" data-ph="输入城市，如 成都 / cd" data-pool="city" data-empty="没有匹配的城市，试试拼音首字母"></select>
					</div>
				</div>
				<span class="swap-btn" id="swapBtn" title="交换城市"><i class="fa fa-exchange"></i></span>
				<div class="f-item">
					<label>到达城市（先选省份，再选城市）</label>
					<div class="city-pair">
						<select class="region city-select" id="toRegion" data-ph="输入或选择地区" data-pool="region" data-empty="没有匹配的地区，试试写省或国家"></select>
						<select name="toCity" id="toCity" class="city-select" data-ph="输入城市，如 上海 / sh" data-pool="city" data-empty="没有匹配的城市，试试拼音首字母"></select>
					</div>
				</div>
				<div class="trip-radios">
					<label><input type="radio" name="tripType" value="oneway" ${tripType=='oneway'?'checked':''}>单程</label>
					<label><input type="radio" name="tripType" value="round" ${tripType=='round'?'checked':''}>往返</label>
					<label><input type="radio" name="tripType" value="multi" ${tripType=='multi'?'checked':''}>多程</label>
				</div>
			</div>
			<div class="form-row">
				<div class="f-item">
					<label>出发时间</label>
					<input type="date" name="departDate" id="departDate" value="${departDate}" required>
				</div>
				<div class="f-item" id="returnItem">
					<label>返程日期</label>
					<input type="date" name="returnDate" id="returnDate" value="${returnDate}">
				</div>
				<div class="f-item pax-box">
					<label>出行人</label>
					<input type="hidden" name="adult" id="adult" value="${adult}">
					<input type="hidden" name="child" id="child" value="${child}">
					<input type="hidden" name="infant" id="infant" value="${infant}">
					<div class="pax-display" id="paxDisplay"><span id="paxText">${adult}成人、${child}儿童、${infant}婴儿</span><i class="fa fa-chevron-down"></i></div>
					<div class="pax-panel" id="paxPanel">
						<div class="prow"><span>成人（12 岁及以上）</span><select id="adultSel"></select></div>
						<div class="prow"><span>儿童（2-12 岁）</span><select id="childSel"></select></div>
						<div class="prow"><span>婴儿（2 岁以下）</span><select id="infantSel"></select></div>
						<button type="button" class="pax-ok" id="paxOk">确定</button>
					</div>
				</div>
				<div class="f-item">
					<label>优惠代码（选填）</label>
					<input name="promo" value="${promo}" placeholder="输入优惠代码">
				</div>
				<label class="nonstop"><input type="checkbox" name="nonstop" value="1" checked>只看直飞航班</label>
				<button class="btn-go" type="submit">搜索航班</button>
			</div>
			<div class="multi-tip" id="multiTip">多程行程请分段查询预订：先查询并预订第一段，再查询下一段。</div>
		</form>
	</div>

	<div class="result-wrap">
		<c:if test="${searched}">
			<c:if test="${not empty promo}">
				<div class="promo-tip">已登记优惠代码「${promo}」，下单时由客服核验优惠资格。</div>
			</c:if>
			<div class="result-title">去程：${fromCity} → ${toCity}（${departDate}）　共 ${outbound.size()} 个航班<span class="pax-summary">${adult}成人、${child}儿童、${infant}婴儿</span></div>
			<c:if test="${not empty plans}">
				<div class="rec-box">
					<div class="rec-head">智能推荐：直达与中转一起比<span>耗时 50% · 价格 40% · 多一次中转扣 10%</span></div>
					<c:forEach items="${plans}" var="p" varStatus="st">
						<div class="rec-item">
							<span class="rec-rank">${st.index + 1}</span>
							<span class="rec-tag ${p.type == '直达' ? 'direct' : 'transfer'}">${p.type}</span>
							<span class="rec-no">${p.number}</span>
							<span class="rec-time">${p.startTime} → ${p.endTime}　${p.durationText}</span>
							<span class="rec-price">¥${p.price}</span>
							<span class="rec-reason">${p.reason}</span>
							<c:choose>
								<c:when test="${p.type == '直达'}">
									<a class="rec-btn" href="${ctx}/book?flightId=${p.leg1Id}">订票</a>
								</c:when>
								<c:otherwise>
									<a class="rec-btn" href="${ctx}/book?flightId=${p.leg1Id}" style="margin-right:6px;">订第一程</a>
									<a class="rec-btn" href="${ctx}/book?flightId=${p.leg2Id}">订第二程</a>
								</c:otherwise>
							</c:choose>
						</div>
					</c:forEach>
				</div>
			</c:if>
			<c:if test="${empty outbound}"><div class="empty">未查询到符合条件的直飞航班，继续往下看中转方案</div></c:if>
			<c:if test="${empty outbound and not empty transfers}">
				<div class="result-title" style="border-left-color:#e67e22;">没有直飞，为你推荐 ${transfers.size()} 个中转方案（按全程耗时排序）</div>
				<c:forEach items="${transfers}" var="r">
					<div class="flight-card">
						<div class="flight-head">
							<span class="flight-no">${r.leg1.flightNumber} + ${r.leg2.flightNumber}</span>
							<span class="badge-ok">一次中转</span>
							<div class="route">
								<div><div class="time">${r.leg1.startTime}</div><div class="city">${r.leg1.startCity} · ${r.leg1.startAir}</div></div>
								<div class="line">—— ${r.leg1.endCity} 等待 ${r.waitMinutes} 分钟 ——</div>
								<div><div class="time">${r.leg2.endTime}</div><div class="city">${r.leg2.endCity} · ${r.leg2.endAir}</div></div>
							</div>
						</div>
						<div class="cabin-row">
							<div class="cabin">经济舱两段合计</div>
							<div class="seat">全程约 ${r.totalMinutes div 60} 小时</div>
							<div class="price">¥${r.price}</div>
							<a class="btn-book" href="${ctx}/book?flightId=${r.leg1.flightId}">订第一程</a>
							<a class="btn-book" href="${ctx}/book?flightId=${r.leg2.flightId}" style="margin-left:8px;">订第二程</a>
						</div>
					</div>
				</c:forEach>
			</c:if>
			<c:forEach items="${outbound}" var="f">
				<div class="flight-card">
					<div class="flight-head">
						<span class="flight-no">${f.flightNumber}</span>
						<c:if test="${f.delay == '延误'}"><span class="badge-delay">延误</span></c:if>
						<c:if test="${f.delay != '延误'}"><span class="badge-ok">正常</span></c:if>
						<div class="route">
							<div><div class="time">${f.startTime}</div><div class="city">${f.startCity} · ${f.startAir}</div></div>
							<div class="line">—————— ✈ ——————</div>
							<div><div class="time">${f.endTime}</div><div class="city">${f.endCity} · ${f.endAir}</div></div>
						</div>
					</div>
					<div class="cabin-row"><div class="cabin">头等舱(F)</div><div class="seat">剩余 ${f.highSeat} 座</div><div class="price">¥${f.highPrice}</div>
						<c:choose><c:when test="${f.highSeat > 0}"><a class="btn-book" href="${ctx}/book?flightId=${f.flightId}">订票</a></c:when><c:otherwise><button class="btn-book" disabled>已售罄</button></c:otherwise></c:choose></div>
					<div class="cabin-row"><div class="cabin">商务舱(B)</div><div class="seat">剩余 ${f.midSeat} 座</div><div class="price">¥${f.midPrice}</div>
						<c:choose><c:when test="${f.midSeat > 0}"><a class="btn-book" href="${ctx}/book?flightId=${f.flightId}">订票</a></c:when><c:otherwise><button class="btn-book" disabled>已售罄</button></c:otherwise></c:choose></div>
					<div class="cabin-row"><div class="cabin">经济舱(Y)</div><div class="seat">剩余 ${f.lowSeat} 座</div><div class="price">¥${f.lowPrice}</div>
						<c:choose><c:when test="${f.lowSeat > 0}"><a class="btn-book" href="${ctx}/book?flightId=${f.flightId}">订票</a></c:when><c:otherwise><button class="btn-book" disabled>已售罄</button></c:otherwise></c:choose></div>
				</div>
			</c:forEach>

			<c:if test="${tripType == 'round'}">
				<div class="result-title">返程：${toCity} → ${fromCity}（${returnDate}）　共 ${inbound.size()} 个航班</div>
				<c:if test="${empty inbound}"><div class="empty">未查询到返程航班</div></c:if>
				<c:forEach items="${inbound}" var="f">
					<div class="flight-card">
						<div class="flight-head">
							<span class="flight-no">${f.flightNumber}</span>
							<c:if test="${f.delay == '延误'}"><span class="badge-delay">延误</span></c:if>
							<c:if test="${f.delay != '延误'}"><span class="badge-ok">正常</span></c:if>
							<div class="route">
								<div><div class="time">${f.startTime}</div><div class="city">${f.startCity} · ${f.startAir}</div></div>
								<div class="line">—————— ✈ ——————</div>
								<div><div class="time">${f.endTime}</div><div class="city">${f.endCity} · ${f.endAir}</div></div>
							</div>
						</div>
						<div class="cabin-row"><div class="cabin">头等舱(F)</div><div class="seat">剩余 ${f.highSeat} 座</div><div class="price">¥${f.highPrice}</div>
							<c:choose><c:when test="${f.highSeat > 0}"><a class="btn-book" href="${ctx}/book?flightId=${f.flightId}">订票</a></c:when><c:otherwise><button class="btn-book" disabled>已售罄</button></c:otherwise></c:choose></div>
						<div class="cabin-row"><div class="cabin">商务舱(B)</div><div class="seat">剩余 ${f.midSeat} 座</div><div class="price">¥${f.midPrice}</div>
							<c:choose><c:when test="${f.midSeat > 0}"><a class="btn-book" href="${ctx}/book?flightId=${f.flightId}">订票</a></c:when><c:otherwise><button class="btn-book" disabled>已售罄</button></c:otherwise></c:choose></div>
						<div class="cabin-row"><div class="cabin">经济舱(Y)</div><div class="seat">剩余 ${f.lowSeat} 座</div><div class="price">¥${f.lowPrice}</div>
							<c:choose><c:when test="${f.lowSeat > 0}"><a class="btn-book" href="${ctx}/book?flightId=${f.flightId}">订票</a></c:when><c:otherwise><button class="btn-book" disabled>已售罄</button></c:otherwise></c:choose></div>
					</div>
				</c:forEach>
			</c:if>
		</c:if>
	</div>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script src="${ctx}/default/js/bootstrap.min.js"></script>
<script src="${ctx}/default/js/city-data.js"></script>
<script src="${ctx}/default/js/city-combo.js"></script>
<script>
	$(function(){
		// 省份/国家 -> 城市联动（国内 + 国际）
		function fillRegion(sel, current){
			var html = '<option value="">省份 / 国家</option><optgroup label="国内">';
			$.each(CITY_DATA.domestic, function(region){
				html += '<option value="'+region+'">'+region+'</option>';
			});
			html += '</optgroup><optgroup label="国际 / 地区">';
			$.each(CITY_DATA.international, function(region){
				html += '<option value="'+region+'">'+region+'</option>';
			});
			html += '</optgroup>';
			sel.html(html).trigger("cc:refresh");
			if(current) sel.val(current).trigger("change");
		}
		function fillCity(regionSel, citySel, current){
			var region = regionSel.val();
			var cities = CITY_DATA.domestic[region] || CITY_DATA.international[region];
			citySel.empty().append('<option value="">城市</option>');
			if(cities){
				$.each(cities, function(i, city){
					citySel.append('<option value="'+city+'">'+city+'</option>');
				});
			}
			citySel.trigger("cc:refresh");
			if(current) citySel.val(current).trigger("change");
		}
		fillRegion($("#fromRegion"));
		fillRegion($("#toRegion"));
		var fi = findRegion("${fromCity}"), ti = findRegion("${toCity}");
		if(fi) $("#fromRegion").val(fi.region).trigger("change");
		if(ti) $("#toRegion").val(ti.region).trigger("change");
		fillCity($("#fromRegion"), $("#fromCity"), "${fromCity}");
		fillCity($("#toRegion"), $("#toCity"), "${toCity}");
		$("#fromRegion").change(function(){ fillCity($(this), $("#fromCity")); });
		$("#toRegion").change(function(){ fillCity($(this), $("#toCity")); });

		$("#swapBtn").click(function(){
			var r=$("#fromRegion").val(), c=$("#fromCity").val();
			$("#fromRegion").val($("#toRegion").val()).trigger("change");
			fillCity($("#fromRegion"), $("#fromCity"), $("#toCity").val());
			$("#toRegion").val(r).trigger("change");
			fillCity($("#toRegion"), $("#toCity"), c);
		});

		// 打字选中城市时，把地区一起带出来
		function autoRegion($c, $r){
			var city = $c.val();
			if(!city) return;
			var info = findRegion(city);
			if(!info || $r.val() === info.region) return;
			$r.val(info.region).trigger("change");
			fillCity($r, $c, city);
		}
		$("#fromCity").on("cc:pick", function(){ autoRegion($("#fromCity"), $("#fromRegion")); });
		$("#toCity").on("cc:pick", function(){ autoRegion($("#toCity"), $("#toRegion")); });

		// 城市框也能直接打字：提交前把文字补成合法城市
		function resolveCity(citySel, regionSel){
			var $c = $(citySel), $r = $(regionSel);
			var typed = $.trim($c.data("ccText")());
			if(!typed) return "";
			if($c.val() === typed) return typed;
			var info = findRegion(typed);
			if(!info){ $c.val("").trigger("change"); return ""; }
			$r.val(info.region).trigger("change");
			fillCity($r, $c, typed);
			return typed;
		}
		$("#searchForm").submit(function(){
			var from = resolveCity("#fromCity", "#fromRegion");
			var to = resolveCity("#toCity", "#toRegion");
			if(!from || !to || from === to){
				alert(from === to ? "起飞城市和到达城市不能相同" : "请选择起飞城市和到达城市");
				return false;
			}
		});

		// 出行人面板
		function buildNum(sel, max, current){
			for(var i=0;i<=max;i++){
				if(sel.attr("id")=="adultSel" && i==0) continue;
				sel.append('<option value="'+i+'">'+i+'</option>');
			}
			sel.val(current);
		}
		buildNum($("#adultSel"), 9, $("#adult").val());
		buildNum($("#childSel"), 5, $("#child").val());
		buildNum($("#infantSel"), 2, $("#infant").val());
		$("#paxDisplay").click(function(e){
			e.stopPropagation();
			$("#paxPanel").toggleClass("open");
		});
		$("#paxPanel").click(function(e){ e.stopPropagation(); });
		$(document).click(function(){ $("#paxPanel").removeClass("open"); });
		$("#paxOk").click(function(){
			$("#adult").val($("#adultSel").val());
			$("#child").val($("#childSel").val());
			$("#infant").val($("#infantSel").val());
			$("#paxText").text($("#adult").val()+"成人、"+$("#child").val()+"儿童、"+$("#infant").val()+"婴儿");
			$("#paxPanel").removeClass("open");
		});

		function syncTrip(){
			var t=$("input[name=tripType]:checked").val();
			if(t=="round"){
				$("#returnItem").show();
				$("#returnDate").prop("required",true).prop("disabled",false);
			}else{
				$("#returnItem").hide();
				$("#returnDate").prop("required",false).prop("disabled",true);
			}
			$("#multiTip").toggle(t=="multi");
		}
		$("input[name=tripType]").change(syncTrip);
		syncTrip();
		if(!$("#departDate").val()){
			var d=new Date(), m=d.getMonth()+1, day=d.getDate();
			$("#departDate").val(d.getFullYear()+"-"+(m<10?"0"+m:m)+"-"+(day<10?"0"+day:day));
		}
	});
</script>
	<jsp:include page="/common/footer.jsp"/>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
