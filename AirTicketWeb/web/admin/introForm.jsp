<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>${empty intro ? '新增简介' : '编辑简介'}</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:24px;}
	.panel-card h4{color:#16324f;border-left:4px solid #6c5ce7;padding-left:10px;margin-bottom:20px;}
	.form-control{height:38px;border-radius:8px;}
	.form-group label{font-size:14px;color:#555;}
	.img-upload-row{display:flex;gap:20px;flex-wrap:wrap;margin-top:10px;}
	.img-upload{flex:1;min-width:220px;border:1px solid #eef0f5;border-radius:10px;padding:14px;}
	.img-upload .label{font-size:13px;color:#888;margin-bottom:10px;}
	.img-preview{width:100%;height:150px;border-radius:8px;background:#f0f0f5;border:1px dashed #ddd;display:flex;align-items:center;justify-content:center;color:#bbb;overflow:hidden;margin-bottom:10px;}
	.img-preview img{width:100%;height:100%;object-fit:cover;}
	.img-upload input[type=file]{width:100%;font-size:13px;}
	.btn-purple{background:#6c5ce7;border:none;border-radius:8px;padding:10px 28px;color:#fff;}
	.btn-purple:hover{background:#5a4bd1;color:#fff;}
</style>
</head>
<body>
	<div class="crumb">系统首页 <i class="fa fa-angle-right"></i> 系统简介管理 <i class="fa fa-angle-right"></i> ${empty intro ? '新增简介' : '编辑简介'}</div>

	<form method="post" action="${ctx}/admin/introSave" enctype="multipart/form-data"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
		<c:if test="${not empty intro}">
			<input type="hidden" name="id" value="${intro.id}">
		</c:if>
		<div class="panel-card">
			<h4>简介基本信息</h4>
			<div class="row" style="margin-bottom:15px;">
				<div class="col-sm-8 form-group">
					<label>标题</label>
					<input name="title" type="text" class="form-control" placeholder="请输入标题" value="${intro.title}" required>
				</div>
			</div>
			<div class="row" style="margin-bottom:15px;">
				<div class="col-sm-10 form-group">
					<label>副标题</label>
					<input name="subtitle" type="text" class="form-control" placeholder="请输入副标题" value="${intro.subtitle}">
				</div>
			</div>

			<h4 style="margin-top:24px;">配图（三张，支持本地上传）</h4>
			<div class="img-upload-row">
				<div class="img-upload">
					<div class="label">图片 1</div>
					<div class="img-preview" id="preview1">
						<c:choose>
							<c:when test="${not empty intro.img1}"><img src="${ctx}/${intro.img1}"></c:when>
							<c:otherwise>暂无图片</c:otherwise>
						</c:choose>
					</div>
					<input type="file" name="img1" accept="image/*" data-preview="preview1">
				</div>
				<div class="img-upload">
					<div class="label">图片 2</div>
					<div class="img-preview" id="preview2">
						<c:choose>
							<c:when test="${not empty intro.img2}"><img src="${ctx}/${intro.img2}"></c:when>
							<c:otherwise>暂无图片</c:otherwise>
						</c:choose>
					</div>
					<input type="file" name="img2" accept="image/*" data-preview="preview2">
				</div>
				<div class="img-upload">
					<div class="label">图片 3</div>
					<div class="img-preview" id="preview3">
						<c:choose>
							<c:when test="${not empty intro.img3}"><img src="${ctx}/${intro.img3}"></c:when>
							<c:otherwise>暂无图片</c:otherwise>
						</c:choose>
					</div>
					<input type="file" name="img3" accept="image/*" data-preview="preview3">
				</div>
			</div>

			<div style="margin-top:24px;">
				<button type="submit" class="btn-purple">提交</button>
				<a class="btn btn-default" href="${ctx}/admin/intros">返回列表</a>
			</div>
		</div>
	</form>

<script src="${ctx}/admin/asset/js/jquery.min.js"></script>
<script>
	$(function(){
		$("input[type=file]").on("change", function(){
			var previewId = $(this).data("preview");
			var file = this.files[0];
			if(!file) return;
			var reader = new FileReader();
			reader.onload = function(e){
				$("#" + previewId).html('<img src="'+e.target.result+'">');
			};
			reader.readAsDataURL(file);
		});
	});
</script>
</body>
</html>
