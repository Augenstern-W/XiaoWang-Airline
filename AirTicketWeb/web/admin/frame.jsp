<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>小汪航空 · 后台管理中心</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<style>
	html,body{height:100%;margin:0;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.topbar{
		height:60px;background:linear-gradient(135deg,#3d2b6e,#6c5ce7);color:#fff;
		display:flex;align-items:center;justify-content:space-between;padding:0 28px;
		box-shadow:0 2px 8px rgba(61,43,110,.35);
	}
	.topbar .brand{display:flex;align-items:center;font-size:19px;font-weight:700;letter-spacing:1px;}
	.topbar .brand .tag{margin-left:12px;font-size:12px;font-weight:400;background:rgba(255,255,255,.22);border-radius:10px;padding:3px 12px;}
	.topbar .user-box{display:flex;align-items:center;font-size:15px;}
	.topbar .user-box .role{font-size:12px;background:#ffd166;color:#3d2b6e;border-radius:10px;padding:3px 12px;margin-right:14px;font-weight:600;}
	.topbar .user-box a{color:#fff;margin-left:20px;text-decoration:none;}
	.body{display:flex;height:calc(100% - 60px);}
	.sidebar{width:220px;background:#2b2449;color:#cfc8ec;overflow-y:auto;}
	.sidebar .nav-title{padding:22px 22px 10px;color:#8e7cf3;font-weight:700;font-size:14px;letter-spacing:2px;}
	.sidebar ul{list-style:none;margin:0;padding:0;}
	.sidebar > ul > li > a{
		display:block;padding:14px 22px;color:#e6e1f7;font-size:15px;text-decoration:none;border-left:3px solid transparent;
	}
	.sidebar > ul > li > a:hover{background:#3d3363;border-left-color:#8e7cf3;color:#fff;}
	.sidebar .sub{display:none;background:#241d3d;}
	.sidebar li.open > .sub{display:block;}
	.sidebar > ul > li > a:after{content:"▸";float:right;transition:transform .2s ease;}
	.sidebar > ul > li.no-sub > a:after{content:"";}
	.sidebar li.open > a:after{transform:rotate(90deg);}
	.sidebar .sub li a{
		display:block;padding:11px 22px 11px 38px;color:#b7aedb;font-size:14px;text-decoration:none;
	}
	.sidebar .sub li a:hover{background:#3d3363;color:#fff;}
	.main{flex:1;background:#f3f6f9;}
	.main iframe{width:100%;height:100%;border:none;}
</style>
</head>
<body>
	<div class="topbar">
		<div class="brand"><img src="${ctx}/default/images/logo-mark.png" alt="小汪航空" style="height:30px;width:auto;margin-right:10px;border-radius:5px;background:#fff;padding:2px 6px;">小汪航空后台管理中心<span class="tag">ADMIN</span></div>
		<div class="user-box">
			<span class="role">管理员</span>
			管理员 ${sessionScope.admin.username}
			<a href="${ctx}/logout">退出登录</a>
		</div>
	</div>

	<div class="body">
		<aside class="sidebar">
			<div class="nav-title">功能导航</div>
			<ul>
				<li class="no-sub"><a target="frame" href="${ctx}/admin/welcome.jsp">系统首页</a></li>
				<li>
					<a href="javascript:void(0)">航班信息管理</a>
					<ul class="sub">
						<li><a target="frame" href="${ctx}/admin/flights">航班信息列表</a></li>
						<li><a target="frame" href="${ctx}/admin/flightAdd">添加航班信息</a></li>
					</ul>
				</li>
				<li>
					<a href="javascript:void(0)">订单管理</a>
					<ul class="sub">
						<li><a target="frame" href="${ctx}/admin/orders">订单信息列表</a></li>
						<li><a target="frame" href="${ctx}/admin/services">服务受理</a></li>
					</ul>
				</li>
				<li>
					<a href="javascript:void(0)">用户与权限管理</a>
					<ul class="sub">
						<li><a target="frame" href="${ctx}/admin/users">用户信息列表 / 授权</a></li>
					</ul>
				</li>
				<li>
					<a href="javascript:void(0)">内容管理</a>
					<ul class="sub">
						<li><a target="frame" href="${ctx}/admin/intros">系统简介管理</a></li>
					</ul>
				</li>
				<li>
					<a href="javascript:void(0)">算法功能</a>
					<ul class="sub">
						<li><a target="frame" href="${ctx}/admin/comments">舆情报表（评价情感分析）</a></li>
						<li><a target="frame" href="${ctx}/admin/forecast.jsp">客流预测</a></li>
						<li><a target="frame" href="${ctx}/admin/luggage.jsp">行李识别</a></li>
						<li><a target="frame" href="${ctx}/admin/mine">数据挖掘</a></li>
						<li><a target="frame" href="${ctx}/admin/logs">操作日志</a></li>
					</ul>
				</li>
			</ul>
		</aside>
		<div class="main">
			<iframe name="frame" scrolling="auto" src="${ctx}/admin/welcome.jsp"></iframe>
		</div>
	</div>

<script src="${ctx}/admin/asset/js/jquery.min.js"></script>
<script src="${ctx}/admin/asset/js/bootstrap.min.js"></script>
<script>
	$(function(){
		$(".sidebar > ul > li > a").on("click",function(e){
			var $li=$(this).parent("li");
			if($li.find(".sub").length){
				e.preventDefault();
				$li.toggleClass("open");
			}
		});
	});
</script>
</body>
</html>
