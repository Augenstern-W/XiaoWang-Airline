<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>登录 - 小汪航空</title>
<link rel="icon" type="image/png" href="${ctx}/default/images/logo-mark.png">
<link href="${ctx}/default/css/bootstrap.min.css" rel="stylesheet">
<link href="${ctx}/admin/asset/css/plugins/font-awesome.min.css" rel="stylesheet">
<style>
	html,body{height:100%;}
	body{
		margin:0;font-family:"Microsoft YaHei",Arial,sans-serif;
		position:relative;overflow:hidden;
	}
	body::before{
		content:"";position:fixed;top:-8%;left:-8%;width:116%;height:116%;z-index:0;
		background:url('${ctx}/default/images/banner.jpg') center/cover no-repeat;
		animation:bgFloat 7s ease-in-out infinite alternate;
	}
	body::after{
		content:"";position:absolute;inset:0;z-index:0;
		background:linear-gradient(135deg,rgba(22,50,79,.42),rgba(13,31,51,.28));
	}
	@keyframes bgFloat{
		0%{transform:translate(0,0) scale(1);}
		100%{transform:translate(3.5%,4.5%) scale(1.06);}
	}
	.login-wrap{position:relative;z-index:1;}
	.login-wrap{position:relative;height:100%;display:flex;align-items:center;justify-content:center;padding:20px;}
	.login-card{
		width:400px;background:rgba(255,255,255,.96);border-radius:14px;overflow:hidden;
		box-shadow:0 18px 50px rgba(0,0,0,.35);padding:34px 34px 28px;
	}
	.login-card h3{text-align:center;color:#6c5ce7;font-weight:700;letter-spacing:1px;margin:0 0 6px;}
	.login-card .sub{text-align:center;color:#999;font-size:13px;margin-bottom:24px;}
	.role-tabs{display:flex;margin-bottom:22px;border:1px solid #e3ddff;border-radius:10px;overflow:hidden;}
	.role-tabs label{flex:1;text-align:center;margin:0;padding:11px 0;cursor:pointer;color:#777;background:#f7f6ff;font-size:15px;}
	.role-tabs input{display:none;}
	.role-tabs label.active{background:#6c5ce7;color:#fff;}
	.form-group{margin-bottom:18px;}
	.form-control{height:44px;border-radius:8px;border:1px solid #ddd;}
	.input-icon{position:relative;}
	.input-icon .fa{position:absolute;left:13px;top:14px;color:#aaa;}
	.input-icon .form-control{padding-left:38px;}
	.btn-login{
		width:100%;height:46px;border:none;border-radius:8px;font-size:17px;letter-spacing:6px;
		background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;
	}
	.btn-login:hover{opacity:.93;color:#fff;}
	.side-link{margin-top:16px;text-align:center;font-size:13px;color:#666;}
	.side-link a{color:#6c5ce7;text-decoration:none;}
	.alert{margin-bottom:16px;font-size:13px;}
	.demo-tip{margin-top:14px;font-size:12px;color:#aaa;text-align:center;line-height:1.7;}
</style>
</head>
<body>
<div class="login-wrap">
	<div class="login-card">
		<img src="${ctx}/default/images/logo-mark.png" alt="小汪航空" style="height:66px;width:auto;display:block;margin:0 auto 4px;">
		<h3>小汪航空登录</h3>
		<div class="sub">XIAOWANG AIRLINES</div>
		<c:if test="${param.needLogin == '1'}">
			<div class="alert alert-warning" role="alert">该操作需要先登录，登录后即可继续。</div>
		</c:if>
		<c:if test="${not empty msg}">
			<div class="alert alert-danger" role="alert">${msg}</div>
		</c:if>
		<form action="${ctx}/login" method="post"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
			<div class="form-group">
				<input type="text" name="username" class="form-control" placeholder="请输入账号" required autofocus>
			</div>
			<div class="form-group">
				<input type="password" name="password" class="form-control" placeholder="请输入密码" required>
			</div>
			<button type="submit" class="btn-login">登 录</button>
			<div class="side-link">还没有账号？<a href="${ctx}/register.jsp">立即注册</a></div>
		</form>
	</div>
</div>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script src="${ctx}/default/js/bootstrap.min.js"></script>
</body>
</html>
