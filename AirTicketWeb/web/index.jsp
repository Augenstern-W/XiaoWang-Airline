<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>小汪航空</title>
<link rel="icon" type="image/png" href="${ctx}/default/images/logo-mark.png">
<link href="${ctx}/default/css/bootstrap.min.css" rel="stylesheet">
<link href="${ctx}/admin/asset/css/plugins/font-awesome.min.css" rel="stylesheet">
<style>
	body{background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;margin:0;}
	/* 顶部品牌条 */
	.brand-bar{background:#16324f;color:#fff;padding:14px 0;}
	.brand-bar .brand{display:flex;align-items:center;font-size:20px;font-weight:700;}
	.brand-bar .brand .fa{margin-right:10px;color:#8e7cf3;}
	.brand-bar .right{display:flex;align-items:center;justify-content:flex-end;}
	.avatar{width:36px;height:36px;border-radius:50%;background:#6c5ce7;display:inline-flex;align-items:center;justify-content:center;margin-right:8px;}
	.btn-portal{background:#6c5ce7;color:#fff;border:none;border-radius:20px;padding:8px 22px;}
	.btn-portal:hover{background:#5a4bd1;color:#fff;}
	.brand-bar a.link{color:#dceeff;margin-left:18px;text-decoration:none;font-size:14px;}
	/* 蓝色导航条 */
	.main-nav{background:#2f6bd6;}
	.main-nav ul{list-style:none;margin:0;padding:0;display:flex;justify-content:center;}
	.main-nav li a{display:block;color:#fff;padding:14px 26px;font-size:15px;text-decoration:none;}
	.main-nav li a .fa{margin-right:8px;}
	.main-nav li:hover a,.main-nav li.active a{background:rgba(0,0,0,.18);}
	.main-nav li:hover .dropdown-menu a,.main-nav li.active .dropdown-menu a{background:transparent;}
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
	/* 轮播：固定高度，仅在该区域内切换，不上下跳动；底部渐变虚化融入页面 */
	.carousel-home{height:520px;overflow:hidden;position:relative;}
	.carousel-home .carousel-inner{height:520px;overflow:hidden;position:relative;}
	.carousel-home .item{height:520px;background-size:cover;background-position:center;position:relative;}
	.carousel-home .item::after{content:"";position:absolute;inset:0;background:rgba(22,50,79,.35);}
	.carousel-home .carousel-inner::after{content:"";position:absolute;left:0;right:0;bottom:0;height:200px;background:linear-gradient(to bottom,rgba(243,246,249,0) 0%,rgba(243,246,249,.55) 45%,rgba(243,246,249,.9) 75%,#f3f6f9 100%);z-index:2;pointer-events:none;}
	.carousel-home .carousel-inner>.item{display:block;position:absolute;top:0;left:0;width:100%;opacity:0;z-index:0;transition:opacity 1.2s ease-in-out;-webkit-transition:opacity 1.2s ease-in-out;}
	.carousel-home .carousel-inner>.item.active{opacity:1;z-index:1;}
	.carousel-home .carousel-indicators li{transition:background-color .4s ease,opacity .4s ease;}
	.carousel-home .carousel-indicators{z-index:3;}
	.carousel-home .carousel-control{z-index:3;}
	.carousel-home .caption{position:absolute;top:180px;left:0;right:0;z-index:1;color:#fff;text-align:center;}
	.carousel-home .caption h2{font-size:34px;font-weight:700;letter-spacing:4px;}
	.carousel-home .caption p{font-size:16px;margin-top:10px;color:#e8f1ff;}
	.carousel-home .carousel-control{width:64px;opacity:.9;}
	.carousel-home .arrow{position:absolute;top:50%;width:34px;height:34px;margin-top:-17px;border-top:4px solid #fff;border-right:4px solid #fff;}
	.carousel-home .left .arrow{left:20px;transform:rotate(225deg);}
	.carousel-home .right .arrow{right:20px;transform:rotate(45deg);}
	/* 功能卡片 */
	.search-card{background:#fff;border-radius:12px;box-shadow:0 8px 24px rgba(0,0,0,.12);padding:22px;margin:-46px auto 0;position:relative;z-index:2;}
	.func-tabs{display:flex;border-bottom:1px solid #eee;margin-bottom:20px;}
	.func-tabs a{padding:12px 24px;font-size:16px;color:#666;text-decoration:none;border-bottom:3px solid transparent;margin-bottom:-1px;}
	.func-tabs a.active{color:#6c5ce7;border-bottom-color:#6c5ce7;font-weight:700;}
	.search-card .form-control{height:42px;}
	.btn-search{height:42px;background:#6c5ce7;border:none;border-radius:8px;color:#fff;font-weight:600;}
	.btn-search:hover{background:#5a4bd1;color:#fff;}
	.mode-toggle{display:inline-flex;border:1px solid #ddd;border-radius:8px;overflow:hidden;margin-bottom:14px;}
	.mode-toggle label{margin:0;padding:8px 20px;cursor:pointer;color:#777;background:#f7f7f7;font-size:14px;}
	.mode-toggle input{display:none;}
	.mode-toggle label.active{background:#6c5ce7;color:#fff;}
	.field-col{flex:1;min-width:160px;}
	.hot-row{margin-top:14px;padding-top:14px;border-top:1px dashed #eee;}
	.hot-row .hot-label{font-size:13px;color:#888;margin-right:8px;}
	.hot-chip{display:inline-block;padding:4px 14px;margin:4px 6px 0 0;border:1px solid #e3ddff;border-radius:16px;color:#555;font-size:13px;cursor:pointer;background:#faf9ff;}
	.hot-chip:hover{border-color:#6c5ce7;color:#6c5ce7;}
	.swap-btn{flex:0 0 40px;text-align:center;color:#6c5ce7;font-size:20px;align-self:center;cursor:pointer;}
	.tab-pane{display:none;}
	.tab-pane.active{display:block;}
	.order-tip{text-align:center;color:#888;padding:20px 0;}
	.section-title{text-align:center;margin:36px 0 22px;}
	.section-title h3{font-size:24px;color:#16324f;font-weight:700;}
	.section-title .line{width:60px;height:3px;background:#6c5ce7;margin:10px auto 0;border-radius:2px;}
	/* 航班卡片 */
	.flight-card{background:#fff;border-radius:12px;margin-bottom:18px;box-shadow:0 2px 10px rgba(0,0,0,.07);overflow:hidden;}
	.flight-head{padding:18px 22px;display:flex;align-items:center;flex-wrap:wrap;gap:10px;}
	.air-logo{width:38px;height:38px;}
	.flight-no{font-size:18px;font-weight:700;color:#222;margin-right:8px;}
	.badge-delay{background:#e74c3c;color:#fff;padding:2px 10px;border-radius:10px;font-size:12px;}
	.badge-ok{background:#27ae60;color:#fff;padding:2px 10px;border-radius:10px;font-size:12px;}
	.route{flex:1;display:flex;align-items:center;justify-content:center;gap:18px;}
	.route .time{font-size:22px;font-weight:700;color:#222;}
	.route .city{font-size:13px;color:#888;}
	.route .line{flex:0 0 120px;text-align:center;color:#bbb;}
	.cabin-row{display:flex;align-items:center;padding:13px 22px;border-top:1px solid #f0f3f6;font-size:14px;}
	.cabin-row .cabin{flex:0 0 150px;font-weight:600;}
	.cabin-row .seat{flex:0 0 180px;color:#666;}
	.cabin-row .price{flex:1;color:#ff6a00;font-weight:700;font-size:18px;}
	.cabin-row .btn-book{background:#6c5ce7;border:none;border-radius:6px;padding:7px 22px;color:#fff;}
	.cabin-row .btn-book:hover{background:#5a4bd1;color:#fff;}
	.cabin-row .btn-book[disabled]{background:#bbb;}
	.empty{text-align:center;color:#999;padding:60px 0;}
	/* 顶部全局搜索 */
	.global-search{position:relative;flex:0 1 380px;margin:0 24px;}
	.gs-box{display:flex;align-items:center;background:#fff;border-radius:20px;height:38px;padding:0 6px 0 18px;}
	.gs-box input{flex:1;border:none;outline:none;background:transparent;font-size:14px;color:#333;height:100%;}
	.gs-box input::placeholder{color:#9aa7b8;}
	.gs-box .gs-btn{flex:0 0 auto;height:30px;margin-left:6px;border:none;background:#6c5ce7;color:#fff;border-radius:15px;font-size:13px;padding:0 14px;cursor:pointer;}
	.gs-dropdown{display:none;position:absolute;top:46px;left:0;right:0;background:#fff;border-radius:12px;box-shadow:0 10px 30px rgba(0,0,0,.18);padding:16px 18px;z-index:1200;}
	.global-search.open .gs-dropdown{display:block;}
	.gs-hot{color:#888;font-size:13px;font-weight:700;margin-bottom:10px;}
	.gs-cols{display:flex;gap:30px;}
	.gs-col{flex:1;display:flex;flex-direction:column;gap:4px;}
	.gs-col span{padding:6px 4px;font-size:14px;color:#333;cursor:pointer;border-radius:6px;}
	.gs-col span:hover{color:#6c5ce7;background:#f4f1ff;}
	.rec-card{background:#fff;border-radius:12px;box-shadow:0 8px 24px rgba(0,0,0,.10);padding:20px 22px;margin:18px 0 0;}
	.rec-head{display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:8px;margin-bottom:12px;}
	.rec-title{font-size:17px;font-weight:700;color:#16324f;}
	.rec-badge{display:inline-block;margin-left:8px;padding:2px 8px;border-radius:10px;background:#efeaff;color:#6c5ce7;font-size:12px;font-weight:400;vertical-align:middle;}
	.rec-sub{font-size:12px;color:#8a94a6;}
	.rec-list{display:flex;gap:12px;overflow-x:auto;padding-bottom:4px;}
	.rec-item{flex:0 0 210px;border:1px solid #eef1f6;border-radius:10px;padding:12px 14px;text-decoration:none;color:#333;transition:.2s;}
	.rec-item:hover{border-color:#6c5ce7;box-shadow:0 6px 16px rgba(108,92,231,.16);color:#333;text-decoration:none;}
	.rec-no{display:block;font-weight:700;color:#2f6bd6;font-size:15px;}
	.rec-route{display:block;margin-top:4px;font-size:14px;}
	.rec-time{display:block;margin-top:2px;font-size:12px;color:#8a94a6;}
	.rec-price{display:block;margin-top:6px;font-size:15px;color:#e74c3c;font-weight:700;}
	.rec-reason{display:block;margin-top:6px;font-size:12px;color:#6c5ce7;line-height:1.5;}

	.chat-btn{position:fixed;right:26px;bottom:26px;width:52px;height:52px;border-radius:50%;background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;display:flex;align-items:center;justify-content:center;box-shadow:0 8px 22px rgba(108,92,231,.38);cursor:grab;z-index:1200;font-size:22px;touch-action:none;user-select:none;-webkit-user-select:none;}
	.chat-btn.dragging{cursor:grabbing;box-shadow:0 14px 30px rgba(108,92,231,.55);}
	.chat-panel{position:fixed;right:26px;bottom:90px;width:330px;height:430px;background:#fff;border-radius:14px;box-shadow:0 18px 46px rgba(0,0,0,.22);display:none;flex-direction:column;z-index:1201;overflow:hidden;}
	.chat-panel.open{display:flex;}
	.chat-head{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;padding:14px 16px;font-weight:700;font-size:15px;display:flex;justify-content:space-between;align-items:center;}
	.chat-head span.close{cursor:pointer;font-size:18px;opacity:.85;}
	.chat-body{flex:1;overflow-y:auto;padding:14px;background:#f7f8fc;}
	.chat-msg{margin-bottom:10px;display:flex;}
	.chat-msg.bot .bubble{background:#fff;color:#333;border:1px solid #eef1f6;}
	.chat-msg.me{justify-content:flex-end;}
	.chat-msg.me .bubble{background:#6c5ce7;color:#fff;}
	.bubble{max-width:78%;padding:9px 12px;border-radius:10px;font-size:13px;line-height:1.6;word-break:break-word;}
	.chat-input{display:flex;border-top:1px solid #eef1f6;background:#fff;}
	.chat-input input{flex:1;border:none;padding:12px 14px;font-size:13px;outline:none;}
	.chat-input button{border:none;background:#6c5ce7;color:#fff;padding:0 18px;font-size:13px;}
	.chat-go{display:inline-block;margin-top:8px;background:#6c5ce7;color:#fff;border-radius:14px;padding:4px 12px;font-size:12px;text-decoration:none;white-space:nowrap;}
	.chat-go:hover{color:#fff;opacity:.9;}
	.chat-src{font-size:11px;color:#a0aac0;margin-left:6px;}
</style>
</head>
<body>
	<div class="brand-bar">
		<div class="container" style="display:flex;justify-content:space-between;align-items:center;">
			<div class="brand"><img src="${ctx}/default/images/logo-mark.png" alt="小汪航空" style="height:36px;width:auto;margin-right:10px;border-radius:6px;background:#fff;padding:3px 8px;">小汪航空</div>
			<div class="global-search" id="globalSearch">
				<div class="gs-box">
					<input type="text" id="globalKw" placeholder="输入地点/机票/服务/商品" autocomplete="off">
					<button type="button" class="gs-btn" id="gsBtn">搜索</button>
				</div>
				<div class="gs-dropdown">
					<div class="gs-hot">热门搜索</div>
					<div class="gs-cols">
						<div class="gs-col">
							<span data-kw="北京">北京</span>
							<span data-kw="发票">发票</span>
							<span data-kw="行程单">行程单</span>
							<span data-kw="行李">行李</span>
							<span data-kw="积分">积分</span>
						</div>
						<div class="gs-col">
							<span data-kw="随心飞">随心飞</span>
							<span data-kw="南京">南京</span>
							<span data-kw="退票">退票</span>
							<span data-kw="广州">广州</span>
							<span data-kw="杭州">杭州</span>
						</div>
					</div>
				</div>
			</div>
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

	<!-- 轮播 Banner -->
	<div id="homeCarousel" class="carousel carousel-home">
		<ol class="carousel-indicators">
			<li data-target="#homeCarousel" data-slide-to="0" class="active"></li>
			<li data-target="#homeCarousel" data-slide-to="1"></li>
			<li data-target="#homeCarousel" data-slide-to="2"></li>
		</ol>
		<div class="carousel-inner">
			<div class="item active" style="background-image:url('${ctx}/default/images/banner.jpg');">
				<div class="caption">
					<h2>便捷出行 · 在线订座</h2>
					<p>覆盖国内主要航线，三舱位在线选购，出票快捷</p>
				</div>
			</div>
			<div class="item" style="background-image:url('${ctx}/default/images/plane-purple.jpg');">
				<div class="caption">
					<h2>精选航线 · 三舱任选</h2>
					<p>头等 / 商务 / 经济舱自由搭配，价格透明</p>
				</div>
			</div>
			<div class="item" style="background-image:url('${ctx}/default/images/plane-sunset.jpg');">
				<div class="caption">
					<h2>优质服务 · 全程保障</h2>
					<p>值机选座、行李查询、客票变更一站办理</p>
				</div>
			</div>
		</div>
		<a class="left carousel-control" href="#homeCarousel" data-slide="prev"><i class="arrow"></i></a>
		<a class="right carousel-control" href="#homeCarousel" data-slide="next"><i class="arrow"></i></a>
	</div>

	<div class="container" style="padding-bottom:40px;">
		<div class="search-card">
			<div class="func-tabs">
				<a href="javascript:void(0)" class="active" data-tab="tab-book"> 机票预订</a>
				<a href="javascript:void(0)" data-tab="tab-status">✈ 航班动态</a>
				<a href="javascript:void(0)" data-tab="tab-order"> 订单管理</a>
			</div>

			<!-- 机票预订 -->
			<div class="tab-pane active" id="tab-book">
				<form id="searchForm" action="${ctx}/flights" method="get">
					<div class="mode-toggle">
						<label class="active"><input type="radio" name="routeMode" value="domestic" checked>国内航线</label>
						<label><input type="radio" name="routeMode" value="international">国际航线</label>
					</div>
					<div class="row" style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;">
						<div class="field-col">
							<label class="text-muted" style="font-size:13px;">出发地区</label>
							<select id="fromRegion" class="form-control city-select" data-ph="输入或选择地区" data-pool="region" data-empty="没有匹配的地区，试试写省或国家"></select>
						</div>
						<div class="field-col">
							<label class="text-muted" style="font-size:13px;">出发城市</label>
							<select id="fromCity" class="form-control city-select" data-ph="输入城市，如 成都 / cd" data-pool="city" data-empty="没有匹配的城市，试试拼音首字母"><option value="">请选择出发城市</option></select>
						</div>
						<div class="swap-btn" title="交换出发与到达" id="swapBtn">⇄</div>
						<div class="field-col">
							<label class="text-muted" style="font-size:13px;">到达地区</label>
							<select id="toRegion" class="form-control city-select" data-ph="输入或选择地区" data-pool="region" data-empty="没有匹配的地区，试试写省或国家"></select>
						</div>
						<div class="field-col">
							<label class="text-muted" style="font-size:13px;">到达城市</label>
							<select id="toCity" class="form-control city-select" data-ph="输入城市，如 上海 / sh" data-pool="city" data-empty="没有匹配的城市，试试拼音首字母"><option value="">请选择到达城市</option></select>
						</div>
						<div class="field-col" style="flex:0 0 160px;">
							<label class="text-muted" style="font-size:13px;">出发日期</label>
							<input type="date" id="travelDate" name="travelDate" class="form-control" style="height:38px;">
						</div>
						<div class="form-group" style="flex:0 0 130px;margin:0;">
							<button type="submit" class="btn-search form-control">查询航班</button>
						</div>
					</div>
					<input type="hidden" name="startCity" id="startCity">
					<input type="hidden" name="endCity" id="endCity">
					<div class="hot-row">
						<span class="hot-label">热门城市：</span>
						<span id="hotCities"></span>
					</div>
				</form>
			</div>

			<!-- 航班动态 -->
			<div class="tab-pane" id="tab-status">
				<form action="${ctx}/services.jsp" method="get">
					<input type="hidden" name="code" value="status">
					<div class="row" style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;">
						<div class="field-col">
							<label class="text-muted" style="font-size:13px;">航班号</label>
							<input type="text" name="flightNo" class="form-control" placeholder="如：CA1801">
						</div>
						<div class="field-col">
							<label class="text-muted" style="font-size:13px;">出发城市</label>
							<input type="text" name="startCity" class="form-control" placeholder="如：北京">
						</div>
						<div class="field-col">
							<label class="text-muted" style="font-size:13px;">到达城市</label>
							<input type="text" name="endCity" class="form-control" placeholder="如：成都">
						</div>
						<div class="form-group" style="flex:0 0 130px;margin:0;">
							<button type="submit" class="btn-search form-control">查询动态</button>
						</div>
					</div>
				</form>
			</div>

			<!-- 订单管理 -->
			<div class="tab-pane" id="tab-order">
				<c:choose>
					<c:when test="${not empty sessionScope.user}">
						<div class="order-tip">
							<p>查看或管理您已提交的机票订单</p>
							<a class="btn-search" style="display:inline-block;padding:12px 30px;border-radius:8px;text-decoration:none;" href="${ctx}/myorders">进入我的订单</a>
						</div>
					</c:when>
					<c:otherwise>
						<div class="order-tip">
							<p>登录后即可查询和管理您的订单</p>
							<a class="btn-search" style="display:inline-block;padding:12px 30px;border-radius:8px;text-decoration:none;" href="${ctx}/login.jsp">去登录</a>
						</div>
					</c:otherwise>
				</c:choose>
			</div>
		</div>

		<c:if test="${not empty sessionScope.user}">
			<div class="rec-card" id="recCard" style="display:none;">
				<div class="rec-head">
					<div class="rec-title">为你推荐</div>
					<div class="rec-sub" id="recSub"></div>
				</div>
				<div class="rec-list" id="recList"></div>
			</div>
		</c:if>

		<div class="section-title">
			<h3>航班信息推荐</h3>
			<div class="line"></div>
		</div>

		<c:if test="${empty flights}">
			<div class="empty">暂无符合条件的航班，请更换城市后重试</div>
		</c:if>

		<c:forEach items="${flights}" var="f">
			<%
				com.air.model.Flight ff = (com.air.model.Flight) pageContext.getAttribute("f");
				String prefix = ff.getFlightNumber() != null && ff.getFlightNumber().length() >= 2
						? ff.getFlightNumber().substring(0, 2).toUpperCase() : "";
				pageContext.setAttribute("prefix", prefix);
				pageContext.setAttribute("startShort", ff.getStartTime() == null ? "" : ff.getStartTime().substring(5, 16));
				pageContext.setAttribute("endShort", ff.getEndTime() == null ? "" : ff.getEndTime().substring(5, 16));
			%>
			<div class="flight-card">
				<div class="flight-head">
					<img class="air-logo" src="${ctx}/default/images/air/${prefix}.png" onerror="this.style.display='none'">
					<div>
						<span class="flight-no">${f.flightNumber}</span>
						<c:if test="${f.delay == '延误'}"><span class="badge-delay">延误</span></c:if>
						<c:if test="${f.delay != '延误'}"><span class="badge-ok">正常</span></c:if>
					</div>
					<div class="route">
						<div>
							<div class="time">${startShort}</div>
							<div class="city">${f.startCity} · ${f.startAir}</div>
						</div>
						<div class="line">———————— ✈ ————————</div>
						<div>
							<div class="time" style="text-align:right;">${endShort}</div>
							<div class="city" style="text-align:right;">${f.endCity} · ${f.endAir}</div>
						</div>
					</div>
				</div>

				<div class="cabin-row">
					<div class="cabin">头等舱(F)</div>
					<div class="seat">剩余 ${f.highSeat} 座</div>
					<div class="price">¥${f.highPrice}</div>
					<c:choose>
						<c:when test="${f.highSeat > 0}"><a class="btn-book" href="${ctx}/book?flightId=${f.flightId}">订票</a></c:when>
						<c:otherwise><button class="btn-book" disabled>已售罄</button></c:otherwise>
					</c:choose>
				</div>
				<div class="cabin-row">
					<div class="cabin">商务舱(B)</div>
					<div class="seat">剩余 ${f.midSeat} 座</div>
					<div class="price">¥${f.midPrice}</div>
					<c:choose>
						<c:when test="${f.midSeat > 0}"><a class="btn-book" href="${ctx}/book?flightId=${f.flightId}">订票</a></c:when>
						<c:otherwise><button class="btn-book" disabled>已售罄</button></c:otherwise>
					</c:choose>
				</div>
				<div class="cabin-row">
					<div class="cabin">经济舱(E)</div>
					<div class="seat">剩余 ${f.lowSeat} 座</div>
					<div class="price">¥${f.lowPrice}</div>
					<c:choose>
						<c:when test="${f.lowSeat > 0}"><a class="btn-book" href="${ctx}/book?flightId=${f.flightId}">订票</a></c:when>
						<c:otherwise><button class="btn-book" disabled>已售罄</button></c:otherwise>
					</c:choose>
				</div>
			</div>
		</c:forEach>
	</div>

		<jsp:include page="/common/chat.jsp"/>

		<jsp:include page="/common/footer.jsp"/>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script src="${ctx}/default/js/bootstrap.min.js"></script>
<script src="${ctx}/default/js/city-data.js"></script>
<script src="${ctx}/default/js/city-combo.js"></script>
<script>
	$(function(){
		// 轮播：淡入淡出平滑切换，悬停暂停
		var $banner=$("#homeCarousel"),
			$items=$banner.find(".item"),
			$dots=$banner.find(".carousel-indicators li"),
			cur=0, timer=null;
		function goBanner(i){
			if(i===$items.length) i=0;
			if(i<0) i=$items.length-1;
			$items.removeClass("active").eq(i).addClass("active");
			$dots.removeClass("active").eq(i).addClass("active");
			cur=i;
		}
		function playBanner(){
			stopBanner();
			timer=setInterval(function(){ goBanner(cur+1); },5000);
		}
		function stopBanner(){ if(timer){ clearInterval(timer); timer=null; } }
		$banner.hover(stopBanner,playBanner);
		$dots.click(function(){ goBanner($(this).index()); playBanner(); });
		$banner.find(".left.carousel-control").click(function(e){ e.preventDefault(); goBanner(cur-1); playBanner(); });
		$banner.find(".right.carousel-control").click(function(e){ e.preventDefault(); goBanner(cur+1); playBanner(); });
		playBanner();

		var mode = "domestic";

		function todayStr(){
			var d=new Date(), m=('0'+(d.getMonth()+1)).slice(-2), dd=('0'+d.getDate()).slice(-2);
			return d.getFullYear()+'-'+m+'-'+dd;
		}
		$("#travelDate").val(todayStr());
		$("#travelDate").attr("min", todayStr());

		// 功能页签切换
		$(".func-tabs a").click(function(){
			$(".func-tabs a").removeClass("active");
			$(this).addClass("active");
			$(".tab-pane").removeClass("active");
			$("#" + $(this).data("tab")).addClass("active");
		});

		function fillRegion(sel){
			sel.empty().append('<option value="">请选择地区</option>');
			$.each(CITY_DATA[mode], function(region){
				sel.append('<option value="'+region+'">'+region+'</option>');
			});
		}
		function fillCity(regionSel, citySel){
			var region = regionSel.val();
			citySel.empty().append('<option value="">请选择城市</option>');
			if(region && CITY_DATA[mode][region]){
				$.each(CITY_DATA[mode][region], function(i, city){
					citySel.append('<option value="'+city+'">'+city+'</option>');
				});
			}
			citySel.trigger("cc:refresh");
		}
		function refreshMode(){
			fillRegion($("#fromRegion")); fillRegion($("#toRegion"));
			$("#fromCity,#toCity").empty().append('<option value="">请选择城市</option>').trigger("cc:refresh");
			$("#fromRegion,#toRegion").val("").trigger("change");
		}

		refreshMode();
		$("input[name=routeMode]").change(function(){
			mode = $(this).val();
			$(".mode-toggle label").removeClass("active");
			$(this).parent("label").addClass("active");
			refreshMode();
		});
		$("#fromRegion").change(function(){ fillCity($(this), $("#fromCity")); });
		$("#toRegion").change(function(){ fillCity($("#toRegion"), $("#toCity")); });

		// 从查询结果页回来时，把查询条件填回搜索框
		function prefill($c, $r, city){
			if(!city) return;
			var info = findRegion(city);
			if(!info) return;
			if(info.type !== mode){
				mode = info.type;
				$("input[name=routeMode][value="+mode+"]").prop("checked", true);
				$(".mode-toggle label").removeClass("active");
				$("input[name=routeMode][value="+mode+"]").parent("label").addClass("active");
				fillRegion($("#fromRegion")); fillRegion($("#toRegion"));
			}
			$r.val(info.region).trigger("change");
			fillCity($r, $c);
			$c.val(city).trigger("change");
		}
		var rm = "${param.routeMode}", td = "${param.travelDate}";
		if(rm && rm !== mode){
			mode = rm;
			$("input[name=routeMode][value="+mode+"]").prop("checked", true);
			$(".mode-toggle label").removeClass("active");
			$("input[name=routeMode][value="+mode+"]").parent("label").addClass("active");
			refreshMode();
		}
		if(td) $("#travelDate").val(td);
		prefill($("#fromCity"), $("#fromRegion"), "${param.startCity}");
		prefill($("#toCity"), $("#toRegion"), "${param.endCity}");

		$("#swapBtn").click(function(){
			var r1=$("#fromRegion").val(), c1=$("#fromCity").val(),
				r2=$("#toRegion").val(), c2=$("#toCity").val();
			$("#fromRegion").val(r2); fillCity($("#fromRegion"), $("#fromCity")); $("#fromCity").val(c2).trigger("change");
			$("#toRegion").val(r1); fillCity($("#toRegion"), $("#toCity")); $("#toCity").val(c1).trigger("change");
		});

		var hotHtml = "";
		$.each(HOT_CITIES, function(i, city){ hotHtml += '<span class="hot-chip" data-city="'+city+'">'+city+'</span>'; });
		$("#hotCities").html(hotHtml);
		$("#hotCities").on("click", ".hot-chip", function(){
			var city = $(this).data("city");
			var info = findRegion(city);
			if(!info) return;
			mode = info.type;
			$("input[name=routeMode][value="+mode+"]").prop("checked", true);
			$(".mode-toggle label").removeClass("active");
			$("input[name=routeMode][value="+mode+"]").parent("label").addClass("active");
			refreshMode();
			$("#fromRegion").val(info.region).trigger("change"); fillCity($("#fromRegion"), $("#fromCity")); $("#fromCity").val(city).trigger("change");
		});

		// 城市是打字选中的，就把地区一起带出来
		function autoRegion($c, $r){
			var city = $c.val();
			if(!city) return;
			var info = findRegion(city);
			if(!info) return;
			if(info.type !== mode){
				mode = info.type;
				$("input[name=routeMode][value="+mode+"]").prop("checked", true);
				$(".mode-toggle label").removeClass("active");
				$("input[name=routeMode][value="+mode+"]").parent("label").addClass("active");
				fillRegion($("#fromRegion")); fillRegion($("#toRegion"));
			}
			if($r.val() === info.region) return;
			$r.val(info.region).trigger("change");
			fillCity($r, $c);
			$c.val(city).trigger("change");
		}
		$("#fromCity").on("cc:pick", function(){ autoRegion($("#fromCity"), $("#fromRegion")); });
		$("#toCity").on("cc:pick", function(){ autoRegion($("#toCity"), $("#toRegion")); });

		// 城市框可以直接打字，提交前把文字补成合法城市（跨地区自动切换地区）
		function resolveCity(citySel, regionSel){
			var $c = $(citySel), $r = $(regionSel);
			var typed = $.trim($c.data("ccText")());
			if(!typed) return "";
			if($c.val() === typed) return typed;
			var info = findRegion(typed);
			if(!info){ $c.val("").trigger("change"); return ""; }
			if(info.type !== mode){
				mode = info.type;
				$("input[name=routeMode][value="+mode+"]").prop("checked", true);
				$(".mode-toggle label").removeClass("active");
				$("input[name=routeMode][value="+mode+"]").parent("label").addClass("active");
				fillRegion($("#fromRegion")); fillRegion($("#toRegion"));
			}
			$r.val(info.region).trigger("change");
			fillCity($r, $c);
			$c.val(typed).trigger("change");
			return typed;
		}

		$("#searchForm").submit(function(){
			var from = resolveCity("#fromCity", "#fromRegion");
			var to = resolveCity("#toCity", "#toRegion");
			if(!from || !to || from === to){
				alert(from === to ? "出发城市和到达城市不能相同" : "请选择出发城市和到达城市");
				return false;
			}
			$("#startCity").val(from);
			$("#endCity").val(to);
		});

		// 顶部全局搜索：关键字路由到对应页面
		var ctx = "${ctx}";
		var cityList = ["北京","上海","广州","深圳","成都","南京","杭州","厦门","西安","武汉","三亚","昆明","重庆","长沙","青岛","济南","宁波","苏州","珠海","东京","大阪","首尔","济州","曼谷","普吉","新加坡","吉隆坡","纽约","洛杉矶","巴黎","迪拜"];
		var routeRules = [
			{words:["退票","改签","变更","客票"], url:"/service.jsp?code=change"},
			{words:["托运","逾重"], url:"/service.jsp?code=consign"},
			{words:["行李"], url:"/service.jsp?code=baggage"},
			{words:["选座","座位","选位"], url:"/service.jsp?code=seat"},
			{words:["值机","登机牌"], url:"/service.jsp?code=checkin"},
			{words:["休息室","贵宾"], url:"/service.jsp?code=lounge"},
			{words:["接送机","餐食","轮椅","无人陪伴","专车"], url:"/service.jsp?code=travel"},
			{words:["乘机人","旅客"], url:"/passengers"},
			{words:["动态","正晚点"], url:"/service.jsp?code=status"},
			{words:["时刻表"], url:"/service.jsp?code=timetable"},
			{words:["登录","注册"], url:"/login.jsp"},
			{words:["搜索","查询机票","搜票"], url:"/search.jsp"},
			{words:["随心飞","特惠","特价"], url:"/special.jsp"},
			{words:["订单","行程单"], url:"/myorders"},
			{words:["积分","里程"], url:"/points"},
			{words:["发票"], url:"/myorders"},
			{words:["账户","个人中心"], url:"/account"},
			{words:["服务"], url:"/services.jsp"},
			{words:["帮助","问题"], url:"/faq.jsp"},
			{words:["机票","航班","订票","订座"], url:"/flights"}
		];
		function routeByKeyword(kw){
			kw = $.trim(kw || "");
			if(!kw){ window.location.href = ctx + "/flights"; return; }
			if($.inArray(kw, cityList) >= 0){
				window.location.href = ctx + "/flights?startCity=" + encodeURIComponent(kw);
				return;
			}
			for(var i=0;i<routeRules.length;i++){
				var rule = routeRules[i];
				for(var j=0;j<rule.words.length;j++){
					if(kw.indexOf(rule.words[j]) >= 0){
						window.location.href = ctx + rule.url;
						return;
					}
				}
			}
			// 未匹配：按城市关键字检索航班
			window.location.href = ctx + "/flights?startCity=" + encodeURIComponent(kw);
		}

		var $gs = $("#globalSearch"), $kw = $("#globalKw");
		$kw.on("focus", function(){ $gs.addClass("open"); });
		$(document).on("click", function(e){
			if(!$(e.target).closest("#globalSearch").length) $gs.removeClass("open");
		});
		// 鼠标移到导航菜单时收起搜索下拉，避免面板遮挡右侧菜单导致悬停/点击失效
		$(".main-nav li").on("mouseenter", function(){ $gs.removeClass("open"); });
		$(".gs-col span").on("click", function(){
			var k = $(this).data("kw");
			$kw.val(k);
			routeByKeyword(k);
		});
		$("#gsBtn").on("click", function(){ routeByKeyword($kw.val()); });
		$kw.on("keydown", function(e){ if(e.key === "Enter") routeByKeyword($kw.val()); });
	});

	// 为你推荐：调后台 /recommend，后台再转 Python 协同过滤服务
	(function(){
		var card = document.getElementById("recCard");
		if (!card) return;
		fetch("${ctx}/recommend", { credentials: "same-origin" })
			.then(function(r){ return r.json(); })
			.then(function(d){
				if (!d || !d.items || !d.items.length) return;
				var sub = document.getElementById("recSub");
				sub.textContent = d.mode === "user-cf"
					? "按 " + d.neighborCount + " 位相似旅客的订票记录算出"
					: "还没有相似旅客，先按全站热度推荐";
				var html = "";
				d.items.forEach(function(it){
					html += '<a class="rec-item" href="${ctx}/book?flightId=' + it.flightId + '">'
						+ '<span class="rec-no">' + it.flightNumber + '</span>'
						+ '<span class="rec-route">' + it.startCity + ' → ' + it.endCity + '</span>'
						+ '<span class="rec-time">' + it.startTime + '</span>'
						+ '<span class="rec-price">¥' + it.price + '</span>'
						+ '<span class="rec-reason">' + it.reason + '</span></a>';
				});
				document.getElementById("recList").innerHTML = html;
				card.style.display = "block";
			})
			.catch(function(){ /* 算法服务没启动就不显示，不影响页面 */ });
	})();

</script>
</body>
</html>
