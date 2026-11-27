<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>简介详情</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:28px;}
	.detail-title{font-size:22px;font-weight:700;color:#16324f;margin:0 0 8px;}
	.detail-sub{color:#888;font-size:15px;margin-bottom:6px;}
	.detail-time{color:#aaa;font-size:13px;margin-bottom:22px;}
	.img-row{display:flex;gap:18px;flex-wrap:wrap;margin-top:10px;}
	.img-box{flex:1;min-width:240px;}
	.img-box .label{font-size:13px;color:#888;margin-bottom:8px;}
	.img-box img{width:100%;height:200px;object-fit:cover;border-radius:10px;border:1px solid #eee;}
	.img-box .empty{width:100%;height:200px;border-radius:10px;background:#f0f0f5;border:1px dashed #ddd;display:flex;align-items:center;justify-content:center;color:#bbb;}
	.btn-back{background:#6c5ce7;color:#fff;border:none;border-radius:8px;padding:10px 24px;text-decoration:none;display:inline-block;margin-top:26px;}
	.btn-back:hover{background:#5a4bd1;color:#fff;}
</style>
</head>
<body>
	<div class="crumb">系统首页 <i class="fa fa-angle-right"></i> 系统简介管理 <i class="fa fa-angle-right"></i> 详情</div>

	<div class="panel-card">
		<div class="detail-title">${intro.title}</div>
		<div class="detail-sub">${intro.subtitle}</div>
		<div class="detail-time">发布时间：${intro.createTime}</div>

		<div class="img-row">
			<div class="img-box">
				<div class="label">图片 1</div>
				<c:choose>
					<c:when test="${not empty intro.img1}"><img src="${ctx}/${intro.img1}" onerror="this.outerHTML='<div class=empty>暂无图片</div>'"></c:when>
					<c:otherwise><div class="empty">暂无图片</div></c:otherwise>
				</c:choose>
			</div>
			<div class="img-box">
				<div class="label">图片 2</div>
				<c:choose>
					<c:when test="${not empty intro.img2}"><img src="${ctx}/${intro.img2}" onerror="this.outerHTML='<div class=empty>暂无图片</div>'"></c:when>
					<c:otherwise><div class="empty">暂无图片</div></c:otherwise>
				</c:choose>
			</div>
			<div class="img-box">
				<div class="label">图片 3</div>
				<c:choose>
					<c:when test="${not empty intro.img3}"><img src="${ctx}/${intro.img3}" onerror="this.outerHTML='<div class=empty>暂无图片</div>'"></c:when>
					<c:otherwise><div class="empty">暂无图片</div></c:otherwise>
				</c:choose>
			</div>
		</div>

		<a class="btn-back" href="${ctx}/admin/intros"><i class="fa fa-arrow-left"></i> 返回列表</a>
	</div>
</body>
</html>
