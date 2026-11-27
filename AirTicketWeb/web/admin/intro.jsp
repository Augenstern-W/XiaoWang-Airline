<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>系统简介管理</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:22px;}
	/* 搜索行 */
	.search-bar{display:flex;gap:12px;margin-bottom:20px;align-items:center;flex-wrap:wrap;}
	.search-bar label{font-size:14px;color:#555;margin:0;}
	.search-bar input{width:280px;height:40px;border:1px solid #d7dee8;border-radius:8px;padding:0 14px;font-size:14px;}
	.search-bar input:focus{outline:none;border-color:#6c5ce7;box-shadow:0 0 0 3px rgba(108,92,231,.12);}
	.btn-search{background:#6c5ce7;color:#fff;border:none;border-radius:8px;padding:10px 24px;font-size:14px;}
	.btn-search:hover{background:#5a4bd1;color:#fff;}
	.btn-add{margin-left:auto;background:#fff;color:#6c5ce7;border:1px solid #6c5ce7;border-radius:8px;padding:9px 20px;font-size:14px;text-decoration:none;}
	.btn-add:hover{background:#f4f1ff;color:#5a4bd1;}
	/* 表格 */
	table thead th{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border:none;}
	table th,table td{text-align:center;vertical-align:middle;}
	table.table-bordered{border-color:#e6e9f0;}
	.thumb{width:64px;height:44px;border-radius:6px;object-fit:cover;background:#f0f0f5;border:1px solid #eee;}
	.thumb-empty{width:64px;height:44px;border-radius:6px;background:#f0f0f5;border:1px dashed #ddd;display:inline-flex;align-items:center;justify-content:center;color:#bbb;font-size:12px;}
	/* 操作按钮 */
	.btn-detail{background:#fff;color:#2f6bd6;border:1px solid #2f6bd6;border-radius:6px;padding:6px 14px;font-size:13px;text-decoration:none;display:inline-flex;align-items:center;gap:5px;}
	.btn-detail:hover{background:#eef4ff;color:#2f6bd6;}
	.btn-edit{background:#fff;color:#f39c12;border:1px solid #f39c12;border-radius:6px;padding:6px 14px;font-size:13px;text-decoration:none;display:inline-flex;align-items:center;gap:5px;}
	.btn-edit:hover{background:#fff7ec;color:#d9820f;}
	.btn-del{background:#fff;color:#e74c3c;border:1px solid #e74c3c;border-radius:6px;padding:6px 14px;font-size:13px;text-decoration:none;display:inline-flex;align-items:center;gap:5px;}
	.btn-del:hover{background:#fdeeec;color:#e74c3c;}
	/* 分页条 */
	.pager-bar{display:flex;align-items:center;justify-content:flex-end;gap:10px;margin-top:18px;color:#666;font-size:14px;flex-wrap:wrap;}
	.pager-bar .total{margin-right:auto;color:#888;}
	.pager-bar select{height:34px;border:1px solid #d7dee8;border-radius:8px;padding:0 8px;color:#555;}
	.pager-btn{min-width:34px;height:34px;border:1px solid #d7dee8;background:#fff;border-radius:8px;color:#666;cursor:pointer;}
	.pager-btn.active{background:#6c5ce7;color:#fff;border-color:#6c5ce7;}
	.pager-btn:disabled{opacity:.4;cursor:not-allowed;}
	.pager-bar .goto input{width:50px;height:34px;border:1px solid #d7dee8;border-radius:8px;text-align:center;}
</style>
</head>
<body>
	<div class="crumb">系统首页 <i class="fa fa-angle-right"></i> 系统简介管理</div>

	<div class="panel-card">
		<form class="search-bar" method="get" action="${ctx}/admin/intros">
			<label>标题</label>
			<input type="text" name="keyword" value="${keyword}" placeholder="请输入标题搜索">
			<button type="submit" class="btn-search"><i class="fa fa-search"></i> 查询</button>
			<a class="btn-add" href="${ctx}/admin/introForm"><i class="fa fa-plus"></i> 新增简介</a>
		</form>

		<table class="table table-striped table-bordered" width="100%" cellspacing="0">
			<thead>
				<tr>
					<th style="width:5%;"><input type="checkbox" id="checkAll"></th>
					<th style="width:7%;">序号</th>
					<th style="width:20%;">标题</th>
					<th style="width:22%;">副标题</th>
					<th style="width:12%;">图片1</th>
					<th style="width:12%;">图片2</th>
					<th style="width:12%;">图片3</th>
					<th style="width:18%;">操作</th>
				</tr>
			</thead>
			<tbody id="introTbody">
				<c:forEach items="${intros}" var="it" varStatus="st">
					<tr>
						<td><input type="checkbox" class="row-check" value="${it.id}"></td>
						<td>${st.index + 1}</td>
						<td>${it.title}</td>
						<td>${it.subtitle}</td>
						<td>
							<c:choose>
								<c:when test="${not empty it.img1}"><img class="thumb" src="${ctx}/${it.img1}" onerror="this.outerHTML='<span class=thumb-empty>无图</span>'"></c:when>
								<c:otherwise><span class="thumb-empty">无图</span></c:otherwise>
							</c:choose>
						</td>
						<td>
							<c:choose>
								<c:when test="${not empty it.img2}"><img class="thumb" src="${ctx}/${it.img2}" onerror="this.outerHTML='<span class=thumb-empty>无图</span>'"></c:when>
								<c:otherwise><span class="thumb-empty">无图</span></c:otherwise>
							</c:choose>
						</td>
						<td>
							<c:choose>
								<c:when test="${not empty it.img3}"><img class="thumb" src="${ctx}/${it.img3}" onerror="this.outerHTML='<span class=thumb-empty>无图</span>'"></c:when>
								<c:otherwise><span class="thumb-empty">无图</span></c:otherwise>
							</c:choose>
						</td>
						<td>
							<a class="btn-detail" href="${ctx}/admin/introDetail?id=${it.id}"><i class="fa fa-eye"></i> 详情</a>
							<a class="btn-edit" href="${ctx}/admin/introForm?id=${it.id}"><i class="fa fa-pencil"></i> 编辑</a>
							<a class="btn-del" href="${ctx}/admin/introDelete?id=${it.id}" onclick="return confirm('确定删除该简介？')"><i class="fa fa-trash"></i></a>
						</td>
					</tr>
				</c:forEach>
				<c:if test="${empty intros}">
					<tr><td colspan="8" style="text-align:center;color:#999;padding:30px;">暂无简介数据</td></tr>
				</c:if>
			</tbody>
		</table>

		<div class="pager-bar">
			<span class="total">共 <span id="totalCount">${intros.size()}</span> 条</span>
			<select id="pageSize">
				<option value="10" selected>10条/页</option>
				<option value="20">20条/页</option>
				<option value="50">50条/页</option>
			</select>
			<button class="pager-btn" id="prevBtn"><i class="fa fa-chevron-left"></i></button>
			<span id="pageNums"></span>
			<button class="pager-btn" id="nextBtn"><i class="fa fa-chevron-right"></i></button>
			<span class="goto">前往 <input type="text" id="gotoInput"> 页</span>
		</div>
	</div>

<script src="${ctx}/admin/asset/js/jquery.min.js"></script>
<script>
	$(function(){
		// 仅统计有效数据行（排除空数据占位行）
		var allRows = $("#introTbody tr").filter(function(){
			return $(this).find(".row-check").length > 0;
		});
		var pageSize = parseInt($("#pageSize").val());
		var curPage = 1;
		var total = allRows.length;

		function totalPages(){ return Math.max(1, Math.ceil(total / pageSize)); }

		function render(){
			var tp = totalPages();
			if(curPage > tp) curPage = tp;
			var start = (curPage - 1) * pageSize;
			var end = start + pageSize;
			allRows.hide().slice(start, end).show();

			$("#pageNums").empty();
			for(var i=1;i<=tp;i++){
				$("#pageNums").append('<button class="pager-btn '+(i===curPage?'active':'')+'" data-page="'+i+'">'+i+'</button>');
			}
			$("#prevBtn").prop("disabled", curPage<=1);
			$("#nextBtn").prop("disabled", curPage>=tp);
			$("#gotoInput").val(curPage);
		}

		$("#pageSize").change(function(){ pageSize = parseInt($(this).val()); curPage = 1; render(); });
		$("#prevBtn").click(function(){ if(curPage>1){ curPage--; render(); } });
		$("#nextBtn").click(function(){ if(curPage<totalPages()){ curPage++; render(); } });
		$("#pageNums").on("click", ".pager-btn", function(){ curPage = parseInt($(this).data("page")); render(); });
		$("#gotoInput").on("keydown", function(e){
			if(e.key === "Enter"){
				var p = parseInt($(this).val());
				if(!isNaN(p) && p>=1 && p<=totalPages()){ curPage = p; render(); }
			}
		});

		// 全选
		$("#checkAll").on("change", function(){ $(".row-check").prop("checked", this.checked); });
		$(".row-check").on("change", function(){
			$("#checkAll").prop("checked", $(".row-check:checked").length === allRows.length);
		});

		render();
	});
</script>
</body>
</html>
