<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>${empty flight ? '添加航班信息' : '编辑航班信息'}</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:24px;}
	.panel-card h4{color:#16324f;border-left:4px solid #6c5ce7;padding-left:10px;margin-bottom:20px;}
	.form-control{height:38px;border-radius:8px;}
	.btn-purple{background:#6c5ce7;border:none;border-radius:8px;padding:10px 28px;color:#fff;}
	.btn-purple:hover{background:#5a4bd1;color:#fff;}
</style>
</head>
<body>
	<div class="crumb">系统首页 › 航班信息管理 › ${empty flight ? '添加航班信息' : '编辑航班信息'}</div>

	<form method="post" action="${ctx}${empty flight ? '/admin/flightAdd' : '/admin/flightEdit'}"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
		<c:if test="${not empty flight}">
			<input type="hidden" name="flightId" value="${flight.flightId}">
		</c:if>
		<div class="panel-card">
			<h4>航班基本信息</h4>
			<div class="row" style="margin-bottom:15px;">
				<div class="col-sm-4 form-group">
					<label style="width:100px;">航班号</label>
					<input name="flightNumber" type="text" class="form-control" placeholder="例：CA3690" value="${flight.flightNumber}" required>
				</div>
				<div class="col-sm-4 form-group">
					<label style="width:100px;">出发城市</label>
					<input name="startCity" type="text" class="form-control" placeholder="例：北京" value="${flight.startCity}" required>
				</div>
				<div class="col-sm-4 form-group">
					<label style="width:100px;">到达城市</label>
					<input name="endCity" type="text" class="form-control" placeholder="例：成都" value="${flight.endCity}" required>
				</div>
			</div>
			<div class="row" style="margin-bottom:15px;">
				<div class="col-sm-4 form-group">
					<label style="width:100px;">出发机场</label>
					<input name="startAir" type="text" class="form-control" placeholder="例：首都国际机场" value="${flight.startAir}">
				</div>
				<div class="col-sm-4 form-group">
					<label style="width:100px;">到达机场</label>
					<input name="endAir" type="text" class="form-control" placeholder="例：双流机场" value="${flight.endAir}">
				</div>
				<div class="col-sm-4 form-group">
					<label style="width:100px;">状态</label>
					<select name="delay" class="form-control">
						<option value="正常" ${flight.delay=='正常'?'selected':''}>正常</option>
						<option value="延误" ${flight.delay=='延误'?'selected':''}>延误</option>
					</select>
				</div>
			</div>
			<div class="row" style="margin-bottom:15px;">
				<div class="col-sm-6 form-group">
					<label style="width:100px;">起飞时间</label>
					<input name="startTime" type="text" class="form-control" placeholder="例：2026-12-05 08:30:00" value="${flight.startTime}" required>
				</div>
				<div class="col-sm-6 form-group">
					<label style="width:100px;">到达时间</label>
					<input name="endTime" type="text" class="form-control" placeholder="例：2026-12-05 11:20:00" value="${flight.endTime}" required>
				</div>
			</div>

			<h4 style="margin-top:24px;">舱位价格与余座</h4>
			<div class="row">
				<div class="col-sm-4 form-group">
					<label>头等舱价格</label>
					<input name="highPrice" type="number" step="0.01" class="form-control" placeholder="例：1500" value="${flight.highPrice}" required>
				</div>
				<div class="col-sm-4 form-group">
					<label>头等舱余座</label>
					<input name="highSeat" type="number" class="form-control" placeholder="例：20" value="${flight.highSeat}" required>
				</div>
			</div>
			<div class="row">
				<div class="col-sm-4 form-group">
					<label>商务舱价格</label>
					<input name="midPrice" type="number" step="0.01" class="form-control" placeholder="例：1200" value="${flight.midPrice}" required>
				</div>
				<div class="col-sm-4 form-group">
					<label>商务舱余座</label>
					<input name="midSeat" type="number" class="form-control" placeholder="例：30" value="${flight.midSeat}" required>
				</div>
			</div>
			<div class="row">
				<div class="col-sm-4 form-group">
					<label>经济舱价格</label>
					<input name="lowPrice" type="number" step="0.01" class="form-control" placeholder="例：800" value="${flight.lowPrice}" required>
				</div>
				<div class="col-sm-4 form-group">
					<label>经济舱余座</label>
					<input name="lowSeat" type="number" class="form-control" placeholder="例：120" value="${flight.lowSeat}" required>
				</div>
			</div>

			<div style="margin-top:20px;">
				<button type="submit" class="btn btn-purple">提交</button>
				<a class="btn btn-default" href="${ctx}/admin/flights">返回列表</a>
			</div>
		</div>
	</form>
</body>
</html>
