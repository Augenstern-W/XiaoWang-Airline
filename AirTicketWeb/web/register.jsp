<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>注册 - 小汪航空</title>
<link rel="icon" type="image/png" href="${ctx}/default/images/logo-mark.png">
<link href="${ctx}/default/css/bootstrap.min.css" rel="stylesheet">
<style>
	html,body{height:100%;}
	body{margin:0;font-family:"Microsoft YaHei",Arial,sans-serif;
		background:url('${ctx}/default/images/banner.jpg') center/cover no-repeat fixed;position:relative;}
	body::before{content:"";position:absolute;inset:0;background:linear-gradient(135deg,rgba(22,50,79,.55),rgba(108,92,231,.35));}
	.register-wrap{position:relative;min-height:100%;display:flex;align-items:center;justify-content:center;padding:30px 15px;}
	.register-card{width:460px;background:rgba(255,255,255,.96);border-radius:14px;box-shadow:0 18px 50px rgba(0,0,0,.35);padding:30px 34px 28px;}
	.register-card h3{text-align:center;color:#6c5ce7;font-weight:700;margin:0 0 4px;}
	.register-card .sub{text-align:center;color:#999;font-size:13px;margin-bottom:22px;}
	.form-group{margin-bottom:15px;}
	.form-control{height:42px;border-radius:8px;border:1px solid #ddd;}
	.btn-register{width:100%;height:46px;border:none;border-radius:8px;font-size:17px;letter-spacing:4px;background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;}
	.btn-register:hover{opacity:.93;color:#fff;}
	.side-link{margin-top:16px;text-align:center;font-size:13px;color:#666;}
	.side-link a{color:#6c5ce7;text-decoration:none;}
	.alert{margin-bottom:16px;font-size:13px;}
</style>
</head>
<body>
<div class="register-wrap">
	<div class="register-card">
		<img src="${ctx}/default/images/logo-mark.png" alt="小汪航空" style="height:58px;width:auto;display:block;margin:0 auto 4px;">
		<h3>乘客注册</h3>
		<div class="sub">填写以下信息即可开通订票账号</div>
		<c:if test="${not empty msg}">
			<div class="alert alert-danger" role="alert">${msg}</div>
		</c:if>
		<form action="${ctx}/register" method="post"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
			<div class="form-group">
				<label class="text-muted" style="font-size:13px;">登录账号</label>
				<input type="text" name="username" class="form-control" placeholder="字母或数字，15位以内" required>
			</div>
			<div class="row">
				<div class="col-sm-6 form-group">
					<label class="text-muted" style="font-size:13px;">密码</label>
					<input type="password" name="password" class="form-control" placeholder="请输入密码" required>
				</div>
				<div class="col-sm-6 form-group">
					<label class="text-muted" style="font-size:13px;">确认密码</label>
					<input type="password" name="confirm" class="form-control" placeholder="再次输入密码" required>
				</div>
			</div>
			<div class="form-group">
				<label class="text-muted" style="font-size:13px;">真实姓名</label>
				<input type="text" name="realName" class="form-control" placeholder="乘机人真实姓名">
			</div>
			<div class="row">
				<div class="col-sm-6 form-group">
					<label class="text-muted" style="font-size:13px;">证件号码</label>
					<input type="text" name="idCard" class="form-control" placeholder="身份证号">
				</div>
				<div class="col-sm-6 form-group">
					<label class="text-muted" style="font-size:13px;">联系电话</label>
					<input type="text" name="phone" class="form-control" placeholder="手机号码">
				</div>
			</div>
			<button type="submit" class="btn-register">注 册</button>
			<div class="side-link">已有账号？<a href="${ctx}/login.jsp">返回登录</a></div>
		</form>
	</div>
</div>
<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script src="${ctx}/default/js/bootstrap.min.js"></script>
</body>
</html>
