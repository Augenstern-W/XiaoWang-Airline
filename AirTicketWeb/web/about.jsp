<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>系统简介 - 小汪航空</title>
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
	.dropdown-menu{display:block;position:absolute;top:100%;left:0;background:#16324f;min-width:200px;box-shadow:0 8px 20px rgba(0,0,0,.15);z-index:1000;padding:10px 0;opacity:0;visibility:hidden;transform:translateY(-16px);transition:opacity .3s ease,transform .3s ease,visibility 0s linear .3s;pointer-events:none;}
	.has-dropdown::after{content:"";position:absolute;top:100%;left:0;right:0;height:12px;}
	.has-dropdown:hover .dropdown-menu{opacity:1;visibility:visible;transform:translateY(0);pointer-events:auto;transition:opacity .3s ease,transform .3s ease,visibility 0s;}
	.main-nav .dropdown-menu a{display:block;color:#fff;padding:10px 18px;font-size:14px;background:transparent;}
	.main-nav .dropdown-menu a:hover{background:transparent;color:#e74c3c;}
	.dropdown-menu.mega{display:flex;min-width:560px;padding:18px 22px;gap:26px;}
	.drop-col{flex:1;}
	.drop-col h6{color:#e8f1ff;font-weight:700;margin:0 0 8px;font-size:14px;}
	.drop-col a{padding:6px 0;}
	/* 顶部全局搜索 */
	.global-search{position:relative;flex:0 1 380px;margin:0 24px;}
	.gs-box{display:flex;align-items:center;background:#fff;border-radius:20px;height:38px;padding:0 6px 0 18px;}
	.gs-box input{flex:1;border:none;outline:none;background:transparent;font-size:14px;color:#333;height:100%;}
	.gs-box input::placeholder{color:#9aa7b8;}
	.gs-box .gs-btn{flex:0 0 30px;height:30px;border:none;background:transparent;color:#6c5ce7;font-size:15px;cursor:pointer;}
	.gs-dropdown{display:none;position:absolute;top:46px;left:0;right:0;background:#fff;border-radius:12px;box-shadow:0 10px 30px rgba(0,0,0,.18);padding:16px 18px;z-index:1200;}
	.global-search.open .gs-dropdown{display:block;}
	.gs-hot{color:#888;font-size:13px;font-weight:700;margin-bottom:10px;}
	.gs-cols{display:flex;gap:30px;}
	.gs-col{flex:1;display:flex;flex-direction:column;gap:4px;}
	.gs-col span{padding:6px 4px;font-size:14px;color:#333;cursor:pointer;border-radius:6px;}
	.gs-col span:hover{color:#6c5ce7;background:#f4f1ff;}
	/* 简介主体 */
	.wrap{padding:36px 0 60px;}
	.section-title{text-align:center;margin:10px 0 28px;}
	.section-title h3{font-size:24px;color:#16324f;font-weight:700;}
	.section-title .line{width:60px;height:3px;background:#6c5ce7;margin:10px auto 0;border-radius:2px;}
	.intro-card{background:#fff;border-radius:14px;box-shadow:0 2px 12px rgba(0,0,0,.08);padding:34px 36px;margin-bottom:26px;}
	.intro-body{display:flex;gap:36px;align-items:flex-start;}
	.intro-left{flex:1;min-width:0;}
	.intro-left h4{color:#16324f;font-weight:700;font-size:24px;margin:0 0 8px;line-height:1.4;}
	.intro-left .sub{color:#6c5ce7;font-size:15px;margin-bottom:16px;}
	.intro-left p{color:#4a5a6a;font-size:14.5px;line-height:1.9;margin:0 0 12px;text-align:justify;}
	.intro-points{list-style:none;padding:0;margin:16px 0 22px;}
	.intro-points li{color:#2c3e50;font-size:14px;line-height:1.8;margin-bottom:6px;}
	.intro-points li::before{content:"✓";color:#6c5ce7;font-weight:700;margin-right:8px;}
	.intro-btn{display:inline-block;background:#2f6bd6;color:#fff;border-radius:22px;padding:10px 26px;font-size:14px;text-decoration:none;transition:background .2s;}
	.intro-btn:hover{background:#1f57bd;color:#fff;text-decoration:none;}
	.intro-right{flex:0 0 46%;display:flex;flex-direction:column;gap:14px;}
	.intro-right .big{height:230px;border-radius:10px;overflow:hidden;background:#f0f0f5;border:1px solid #eee;}
	.intro-right .row{display:flex;gap:14px;}
	.intro-right .row .small{flex:1;height:120px;border-radius:10px;overflow:hidden;background:#f0f0f5;border:1px solid #eee;}
	.intro-right img{width:100%;height:100%;object-fit:cover;}
	.intro-feats{display:flex;gap:16px;margin-top:28px;padding-top:26px;border-top:1px dashed #e6e9f0;}
	.feat{flex:1;background:#f7f9fc;border-radius:10px;padding:18px 18px;}
	.feat .ic{width:40px;height:40px;border-radius:10px;background:#ece8ff;color:#6c5ce7;display:flex;align-items:center;justify-content:center;font-size:20px;font-weight:700;margin-bottom:10px;}
	.feat h5{color:#16324f;font-size:15px;font-weight:700;margin:0 0 6px;}
	.feat p{color:#7b8794;font-size:13px;line-height:1.7;margin:0;}
	@media (max-width:900px){.intro-body{flex-direction:column;}.intro-right{flex:none;width:100%;}.intro-feats{flex-direction:column;}}
	.img-empty{display:flex;align-items:center;justify-content:center;color:#bbb;font-size:13px;}
	.empty{text-align:center;color:#999;padding:50px 0;}
</style>
</head>
<body>
	<div class="brand-bar">
		<div class="container" style="display:flex;justify-content:space-between;align-items:center;">
			<div class="brand"><img src="${ctx}/default/images/logo-mark.png" alt="小汪航空" style="height:36px;width:auto;margin-right:10px;border-radius:6px;background:#fff;padding:3px 8px;">小汪航空</div>
			<div class="global-search" id="globalSearch">
				<div class="gs-box">
					<input type="text" id="globalKw" placeholder="输入地点/机票/服务/商品" autocomplete="off">
					<button type="button" class="gs-btn" id="gsBtn"><i class="fa fa-search"></i></button>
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
				<li class="active"><a href="${ctx}/about">系统简介</a></li>
			</ul>
		</div>
	</nav>

	<div class="container wrap">
		<div class="section-title">
			<h3>系统简介</h3>
			<div class="line"></div>
		</div>

		<c:choose>
			<c:when test="${empty intros}">
				<div class="empty">暂无简介内容</div>
			</c:when>
			<c:otherwise>
				<c:forEach items="${intros}" var="it">
					<div class="intro-card">
						<div class="intro-body">
							<div class="intro-left">
								<h4>${it.title}</h4>
								<div class="sub">${it.subtitle}</div>
								<p>小汪航空订票系统是一个面向旅客的在线航班查询与机票预订平台，覆盖国内三十余个主要城市，以及东京、首尔、曼谷、新加坡、吉隆坡等热门国际航线，班次、机场、起飞时间、舱位价格都摆在明面上，选票不用来回比价。</p>
								<p>从检索航班、比较舱位，到填写乘机人、提交订单，整个购票流程在一个页面里走完；出票之后可以在“我的订单”里查看行程、申请改签或退票，也能顺手把值机、预选座位、行李托运、休息室这些出行服务一起办掉。</p>
								<ul class="intro-points">
									<li>按出发地、目的地和日期快速检索，班次与余票一目了然</li>
									<li>头等舱、商务舱、经济舱三档定价，公务与休闲各有合适选择</li>
									<li>订单、乘机人、积分统一管理，退改签线上提交，不必排队等待</li>
								</ul>
								<a class="intro-btn" href="${ctx}/flights">立即查询航班</a>
							</div>
							<div class="intro-right">
								<div class="big">
									<c:choose>
										<c:when test="${not empty it.img1}"><img src="${ctx}/${it.img1}" onerror="this.parentElement.className='big img-empty';this.outerHTML='<span>暂无图片</span>'"></c:when>
										<c:otherwise><span>暂无图片</span></c:otherwise>
									</c:choose>
								</div>
								<div class="row">
									<div class="small">
										<c:choose>
											<c:when test="${not empty it.img2}"><img src="${ctx}/${it.img2}" onerror="this.parentElement.className='small img-empty';this.outerHTML='<span>暂无图片</span>'"></c:when>
											<c:otherwise><span>暂无图片</span></c:otherwise>
										</c:choose>
									</div>
									<div class="small">
										<c:choose>
											<c:when test="${not empty it.img3}"><img src="${ctx}/${it.img3}" onerror="this.parentElement.className='small img-empty';this.outerHTML='<span>暂无图片</span>'"></c:when>
											<c:otherwise><span>暂无图片</span></c:otherwise>
										</c:choose>
									</div>
								</div>
							</div>
						</div>
						<div class="intro-feats">
							<div class="feat">
								<div class="ic">✈</div>
								<h5>航线覆盖广</h5>
								<p>国内主要城市直飞，国际热门目的地一站直达，出发时间从早班到夜航都有。</p>
							</div>
							<div class="feat">
								<div class="ic">¥</div>
								<h5>舱位自主选</h5>
								<p>三档舱位分别定价，预算紧就选经济舱，看重舒适度可以升商务或头等。</p>
							</div>
							<div class="feat">
								<div class="ic">✓</div>
								<h5>订单全程可查</h5>
								<p>下单后随时查看行程状态，改签退票线上办理，出行服务也能一并预约。</p>
							</div>
						</div>
					</div>
				</c:forEach>
			</c:otherwise>
		</c:choose>
	</div>

	<jsp:include page="/common/footer.jsp"/>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script>
	$(function(){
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
			window.location.href = ctx + "/flights?startCity=" + encodeURIComponent(kw);
		}

		var $gs = $("#globalSearch"), $kw = $("#globalKw");
		$kw.on("focus", function(){ $gs.addClass("open"); });
		$(document).on("click", function(e){
			if(!$(e.target).closest("#globalSearch").length) $gs.removeClass("open");
		});
		$(".main-nav li").on("mouseenter", function(){ $gs.removeClass("open"); });
		$(".gs-col span").on("click", function(){
			var k = $(this).data("kw");
			$kw.val(k);
			routeByKeyword(k);
		});
		$("#gsBtn").on("click", function(){ routeByKeyword($kw.val()); });
		$kw.on("keydown", function(e){ if(e.key === "Enter") routeByKeyword($kw.val()); });
	});
</script>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
