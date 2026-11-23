<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>预订机票 - 小汪航空</title>
<link rel="icon" type="image/png" href="${ctx}/default/images/logo-mark.png">
<link href="${ctx}/default/css/bootstrap.min.css" rel="stylesheet">
<link href="${ctx}/admin/asset/css/plugins/font-awesome.min.css" rel="stylesheet">
<style>
	body{background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;margin:0;}
	.brand-bar{background:#16324f;color:#fff;padding:14px 0;}
	.brand-bar .brand{display:flex;align-items:center;font-size:20px;font-weight:700;}
	.brand-bar .brand .fa{margin-right:10px;color:#8e7cf3;}
	.brand-bar .right{display:flex;align-items:center;justify-content:flex-end;}
	.brand-bar a.link{color:#dceeff;margin-left:18px;text-decoration:none;font-size:14px;}
	.main-nav{background:#2f6bd6;}
	.main-nav ul{list-style:none;margin:0;padding:0;display:flex;justify-content:center;}
	.main-nav li a{display:block;color:#fff;padding:14px 26px;font-size:15px;text-decoration:none;}
	.main-nav li a .fa{margin-right:8px;}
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
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:24px;margin-bottom:20px;}
	.panel-card h4{margin-top:0;color:#16324f;border-left:4px solid #6c5ce7;padding-left:10px;}
	.form-control{height:42px;border-radius:8px;}
	.btn-submit{background:#6c5ce7;border:none;border-radius:8px;padding:12px 30px;color:#fff;font-size:16px;font-weight:600;}
	.btn-submit:hover{background:#5a4bd1;color:#fff;}
	.trip{background:#f7fafc;border-radius:10px;padding:18px;}
	.trip .flight-no{font-size:20px;font-weight:700;color:#222;}
	.trip .route{display:flex;align-items:center;justify-content:space-between;margin:16px 0;}
	.trip .route .time{font-size:22px;font-weight:700;}
	.trip .route .line{flex:1;text-align:center;color:#bbb;margin:0 12px;}
	.price-box{display:flex;justify-content:space-between;align-items:center;margin-top:16px;padding-top:16px;border-top:1px dashed #ddd;}
	.price-box .amount{color:#ff6a00;font-size:26px;font-weight:700;}
	.alert{font-size:13px;}
</style>
</head>
<body>
	<div class="brand-bar">
		<div class="container" style="display:flex;justify-content:space-between;align-items:center;">
			<div class="brand"><img src="${ctx}/default/images/logo-mark.png" alt="小汪航空" style="height:36px;width:auto;margin-right:10px;border-radius:6px;background:#fff;padding:3px 8px;">小汪航空</div>
			<div class="right">
				<c:choose><c:when test="${not empty sessionScope.user.avatar}"><img class="avatar" src="data:image/jpeg;base64,${sessionScope.user.avatar}" alt="头像" style="object-fit:cover;"></c:when><c:otherwise><span class="avatar" style="width:36px;height:36px;border-radius:50%;background:#6c5ce7;display:inline-flex;align-items:center;justify-content:center;margin-right:8px;">人</span></c:otherwise></c:choose>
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

	<div class="container" style="padding:20px 15px 50px;">
		<h3 class="page-title">填写订票信息</h3>
		<c:if test="${not empty msg}"><div class="alert alert-danger">${msg}</div></c:if>

		<c:if test="${not empty soldOut and soldOut}">
			<div class="alert alert-warning" style="display:flex;justify-content:space-between;align-items:center;">
				<span>座位已售完。可以先登记<b>超售候补</b>：航班放出座位（换大机型）后，系统按登记顺序自动转正。</span>
				<button type="button" class="btn btn-warning btn-sm" onclick="postExtra('waitlist', ${flight.flightId})">登记超售候补</button>
			</div>
		</c:if>

		<c:if test="${not empty recommends}">
			<div class="panel-card">
				<h4>同航线其他有票航班</h4>
				<table class="table">
					<thead>
						<tr>
							<th>航班</th>
							<th>起飞 / 到达</th>
							<th>剩余座位</th>
							<th>票价</th>
							<th></th>
						</tr>
					</thead>
					<tbody>
						<c:forEach items="${recommends}" var="r">
							<tr>
								<td><strong>${r.flightNumber}</strong><br>
									<small class="text-muted">${r.startAir} → ${r.endAir}</small></td>
								<td>${r.startTime}<br>${r.endTime}</td>
								<td>
									<c:choose>
										<c:when test="${grade eq '头等舱'}">${r.highSeat} 座</c:when>
										<c:when test="${grade eq '商务舱'}">${r.midSeat} 座</c:when>
										<c:otherwise>${r.lowSeat} 座</c:otherwise>
									</c:choose>
								</td>
								<td style="color:#ff6a00;font-weight:700;">¥
									<c:choose>
										<c:when test="${grade eq '头等舱'}">${r.highPrice}</c:when>
										<c:when test="${grade eq '商务舱'}">${r.midPrice}</c:when>
										<c:otherwise>${r.lowPrice}</c:otherwise>
									</c:choose>
								</td>
								<td><button type="button" class="btn btn-primary btn-sm" onclick="postExtra('change', ${r.flightId})">改签此航班</button></td>
							</tr>
						</c:forEach>
					</tbody>
				</table>
			</div>
		</c:if>

		<form id="bookForm" action="${ctx}/book" method="post" novalidate><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
			<input type="hidden" name="flightId" value="${flight.flightId}">
			<div class="row">
				<div class="col-md-7">
					<div class="panel-card">
						<h4>乘机人信息</h4>
						<div class="form-group">
							<label class="text-muted" style="font-size:13px;">选择常用乘机人</label>
							<select id="passengerPicker" class="form-control">
								<option value="">手动输入新乘机人</option>
								<c:forEach items="${passengers}" var="p">
									<option data-name="${p.name}" data-idcard="${p.idCard}" data-phone="${p.phone}">${p.name}（${p.idCard}）</option>
								</c:forEach>
							</select>
							<small class="text-muted" id="paxHint">没有合适的乘机人？保持「手动输入新乘机人」，直接在下方填写姓名和证件号即可，提交后会自动加入常用乘机人。</small>
						</div>
						<div class="form-group">
							<label class="text-muted" style="font-size:13px;">舱位等级</label>
							<select id="grade" name="grade" class="form-control">
								<option value="头等舱" data-price="${flight.highPrice}" data-seat="${flight.highSeat}">头等舱（剩余 ${flight.highSeat} 座）</option>
								<option value="商务舱" data-price="${flight.midPrice}" data-seat="${flight.midSeat}">商务舱（剩余 ${flight.midSeat} 座）</option>
								<option value="经济舱" selected data-price="${flight.lowPrice}" data-seat="${flight.lowSeat}">经济舱（剩余 ${flight.lowSeat} 座）</option>
							</select>
						</div>
						<div class="form-group">
							<label class="text-muted" style="font-size:13px;">乘机人姓名</label>
							<input type="text" name="passengerName" class="form-control" value="${sessionScope.user.realName}" placeholder="与证件一致的姓名" required>
						</div>
						<div class="form-group">
							<label class="text-muted" style="font-size:13px;">证件号码</label>
							<input type="text" name="idCard" class="form-control" value="${sessionScope.user.idCard}" placeholder="身份证号" required>
						</div>
						<div class="form-group">
							<label class="text-muted" style="font-size:13px;">联系电话</label>
							<input type="text" name="contactPhone" class="form-control" value="${sessionScope.user.phone}" placeholder="手机号码" required>
						</div>
					</div>
				</div>

				<div class="col-md-5">
					<div class="panel-card">
						<h4>行程信息</h4>
						<div class="trip">
							<div class="flight-no">${flight.flightNumber}</div>
							<div class="text-muted" style="font-size:13px;margin-top:4px;">航班日期：${flight.startTime}</div>
							<div class="route">
								<div>
									<div class="time">${flight.startTime}</div>
									<div class="text-muted" style="font-size:13px;">${flight.startCity} · ${flight.startAir}</div>
								</div>
								<div class="line">✈</div>
								<div style="text-align:right;">
									<div class="time">${flight.endTime}</div>
									<div class="text-muted" style="font-size:13px;">${flight.endCity} · ${flight.endAir}</div>
								</div>
							</div>
							<div class="price-box">
								<span class="text-muted">票价（含税）</span>
								<span class="amount">¥<span id="price">${flight.lowPrice}</span></span>
							</div>
						</div>
						<div style="margin-top:20px;text-align:center;">
							<button type="submit" class="btn-submit">提交订单</button>
						</div>
					</div>
				</div>
			</div>
		</form>
	</div>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script src="${ctx}/default/js/bootstrap.min.js"></script>
<script>
	$(function(){
		$("#grade").change(function(){
			$("#price").text($(this).find("option:selected").data("price"));
		});
		$("#passengerPicker").change(function(){
			var opt=$(this).find("option:selected");
			var $name=$("input[name=passengerName]"), $card=$("input[name=idCard]"), $phone=$("input[name=contactPhone]");
			if($(this).val()===""){
				// 手动录入：只清姓名和证件号，联系电话保留（那是订票人自己的手机，不是乘机人的）
				$name.val("").attr("placeholder","请填写乘机人真实姓名");
				$card.val("").attr("placeholder","18 位身份证号");
				$name.css({"border-color":"#8e7cf3","box-shadow":"0 0 0 3px rgba(142,124,243,.15)"}).focus();
				$("#paxHint").html("已切换为手动录入：请填写下方「乘机人姓名」和「证件号码」；联系电话默认用您自己的手机号。提交后会自动加入常用乘机人。");
			}else{
				$name.val(opt.data("name")).css({"border-color":"","box-shadow":""});
				$card.val(opt.data("idcard")).css({"border-color":"","box-shadow":""});
				if(opt.data("phone")) $phone.val(opt.data("phone"));
				$("#paxHint").text("同一证件号在同一航班只能购买一张机票；切换回「手动输入新乘机人」可为他人购票。");
			}
		});
		// 提交前做一次中文提示的校验，避免只弹出浏览器默认的“请填写此字段”
		$("#bookForm").on("submit", function(){
			var name=$.trim($("input[name=passengerName]").val());
			var card=$.trim($("input[name=idCard]").val());
			var phone=$.trim($("input[name=contactPhone]").val());
			if(!name){ alert("请填写乘机人姓名"); $("input[name=passengerName]").focus(); return false; }
			if(!/^\d{15}$|^\d{17}[\dXx]$/.test(card)){ alert("证件号码格式不对：身份证应为 15 位或 18 位（末位可为 X）"); $("input[name=idCard]").focus(); return false; }
			if(!/^1\d{10}$/.test(phone)){ alert("联系电话请填 11 位手机号"); $("input[name=contactPhone]").focus(); return false; }
			return true;
		});
	});

	function postExtra(action, flightId){
		var name=$("input[name=passengerName]").val();
		var card=$("input[name=idCard]").val();
		if(!name || !card){ alert("请先填写乘机人姓名和证件号"); return; }
		var tip = action==="waitlist" ? "确认登记超售候补？" : "确认改签到该航班？";
		if(!confirm(tip)) return;
		var data={action:action, flightId:flightId, oldFlightId:"${flight.flightId}",
			grade:$("#grade").val(), passengerName:name, idCard:card,
			contactPhone:$("input[name=contactPhone]").val()};
		var f=$("<form method='post'></form>").attr("action","${ctx}/book");
		f.append($("<input type='hidden'>").attr("name","_csrf").attr("value","${sessionScope.csrfToken}"));
		$.each(data,function(k,v){
			f.append($("<input type='hidden'>").attr("name",k).attr("value",v));
		});
		f.appendTo("body").submit();
	}
</script>
	<jsp:include page="/common/footer.jsp"/>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
