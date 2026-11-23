<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>我的行李申报 - 小汪航空</title>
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
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:24px;}
	table th{background:#f7fafc;}
	.badge-ok{background:#27ae60;color:#fff;padding:2px 10px;border-radius:10px;font-size:12px;}
	.empty{text-align:center;color:#999;padding:50px 0;}
	.account-head{background:#2f6bd6;color:#fff;padding:26px 0 30px;margin-bottom:24px;}
	.account-head h3{margin:0 0 8px;font-weight:700;}
	.account-head p{margin:0;font-size:13px;color:#dceeff;}
	.side-menu{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);overflow:hidden;}
	.side-menu .head{padding:18px 20px;color:#16324f;font-weight:700;border-bottom:1px solid #f0f3f6;}
	.side-menu a{display:block;padding:15px 22px;color:#444;text-decoration:none;border-left:4px solid transparent;font-size:15px;}
	.side-menu a:hover{background:#f4f2ff;color:#6c5ce7;}
	.side-menu a.active{border-left-color:#2f6bd6;background:#f0f4ff;color:#2f6bd6;font-weight:700;}
	.btn-purple{background:#6c5ce7;border:none;border-radius:8px;padding:9px 22px;color:#fff;display:inline-block;text-decoration:none;}
	.btn-purple:hover{background:#5b4bd6;color:#fff;text-decoration:none;}
	.claim-tip{background:#f2fbf5;border-left:3px solid #27ae60;padding:10px 14px;border-radius:6px;color:#1e8449;font-size:13px;margin-bottom:16px;}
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
				<li class="has-dropdown">
					<a href="${ctx}/flights">航班预订</a>
					<div class="dropdown-menu">
						<a href="${ctx}/search.jsp">搜索机票</a>
						<a href="${ctx}/special.jsp">特惠机票</a>
						<a href="${ctx}/faq.jsp">常见问题</a>
					</div>
				</li>
				<li class="has-dropdown active">
					<a href="${ctx}/services.jsp">服务办理</a>
					<div class="dropdown-menu mega">
						<div class="drop-col">
							<h6>查询与申报</h6>
							<a href="${ctx}/service.jsp?code=timetable">航班时刻表</a>
							<a href="${ctx}/service.jsp?code=status">航班动态查询</a>
							<a href="${ctx}/service.jsp?code=baggage">行李损坏及丢失申报</a>
							<a href="${ctx}/mybaggage">我的行李申报</a>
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

	<div class="account-head">
		<div class="container">
			<h3>我的行李申报</h3>
			<p>您的位置：首页 › 个人中心 › 行李申报</p>
		</div>
	</div>

	<div class="container" style="padding:0 15px 50px;">
		<div class="row">
			<div class="col-md-3">
				<div class="side-menu">
					<div class="head">个人中心</div>
					<a href="${ctx}/account">账户管理</a>
					<a href="${ctx}/points">里程积分</a>
					<a href="${ctx}/passengers">常用乘机人</a>
					<a href="${ctx}/mybaggage" class="active">行李申报</a>
				</div>
			</div>
			<div class="col-md-9">
				<div class="panel-card">
					<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:18px;">
						<h4 style="margin:0;color:#16324f;font-weight:700;border-left:4px solid #6c5ce7;padding-left:10px;">申报记录</h4>
						<a class="btn-purple" href="${ctx}/service.jsp?code=baggage">提交新申报</a>
					</div>
					<c:if test="${param.submitted=='1'}">
						<div class="claim-tip"><b>申报已提交。</b>地面行李查询岗会在 24 小时内与您电话联系，处理进度见下方记录。</div>
					</c:if>
					<c:if test="${empty claims}">
						<div class="empty">暂无行李申报记录，可在 <a href="${ctx}/service.jsp?code=baggage">行李损坏及丢失申报</a> 中提交申报</div>
					</c:if>
					<c:if test="${not empty claims}">
						<table class="table table-striped table-bordered" width="100%">
							<thead>
								<tr>
									<th>申报单号</th><th>航班号</th><th>申报内容</th><th>联系电话</th>
									<th>提交时间</th><th>状态</th><th>操作</th>
								</tr>
							</thead>
							<tbody>
								<c:forEach items="${claims}" var="s">
									<tr>
										<td>${s.orderNo}</td>
										<td>${s.flightNo}</td>
										<td>${s.detail}</td>
										<td>${s.contactPhone}</td>
										<td>${s.orderDate}</td>
										<td><span class="badge-ok">${s.status}</span></td>
										<td>
											<a class="btn btn-danger btn-sm" href="${ctx}/serviceOrderDelete?id=${s.id}&tab=baggage"
												onclick="return confirm('确定撤销该行李申报？')">撤销</a>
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

	<jsp:include page="/common/footer.jsp"/>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
