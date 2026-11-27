<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>订单信息列表</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:22px;}
	table thead th{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border:none;}
	table th,table td{text-align:center;vertical-align:middle;}
	.search-bar{display:flex;gap:10px;margin-bottom:18px;align-items:center;flex-wrap:wrap;}
	.search-bar input{height:40px;border:1px solid #d7dee8;border-radius:8px;padding:0 14px;font-size:14px;}
	.search-bar input[name=orderNo]{flex:0 0 300px;}
	.search-bar input[name=orderDate]{flex:0 0 180px;}
	.search-bar input:focus{outline:none;border-color:#6c5ce7;box-shadow:0 0 0 3px rgba(108,92,231,.12);}
	.btn-search{background:#6c5ce7;color:#fff;border:none;border-radius:8px;padding:10px 24px;font-size:14px;}
	.btn-search:hover{background:#5a4bd1;color:#fff;}
	.btn-reset{color:#888;text-decoration:none;font-size:14px;}
	.btn-reset:hover{color:#6c5ce7;}
	.result-tip{color:#888;font-size:13px;margin-bottom:10px;}
	.inline-form{display:inline-block;margin:0;}
	.inline-form button{cursor:pointer;font-family:inherit;}
	.btn-clean{background:#fff;color:#c0392b;border:1px solid #e8b3ad;border-radius:6px;padding:6px 14px;font-size:13px;cursor:pointer;}
	.btn-clean:hover{background:#fdf2f2;}
	.msg-ok{background:#eafaf1;border-left:4px solid #27ae60;color:#1e8449;padding:10px 14px;border-radius:8px;font-size:13px;margin-bottom:12px;}</style>
</head>
<body>
		<div class="crumb" style="display:flex;justify-content:space-between;align-items:center;">
		<span>系统首页 › 订单管理 › 订单信息列表</span>
		<form method="post" action="${ctx}/admin/releaseExpired" class="inline-form"
			onsubmit="return confirm('清理「下单超过指定分钟数仍未支付」的订单？\n\n这些订单会被置为「已超时取消」，占用的座位立即释放，并按优先级补给候补。')">
			<input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
			<span style="font-size:13px;color:#8a97a8;">超时阈值</span>
			<input type="number" name="minutes" value="30" min="0" max="1440"
				style="width:70px;height:30px;border:1px solid #dfe6ef;border-radius:6px;padding:0 8px;">
			<span style="font-size:13px;color:#8a97a8;">分钟</span>
			<button type="submit" class="btn-clean">清理超时未支付</button>
		</form>
	</div>
	<div class="panel-card">
		<form class="search-bar" method="get" action="${ctx}/admin/orders">
			<input type="text" name="orderNo" value="${orderNo}" placeholder="输入订单号查找">
			<input type="date" name="orderDate" value="${orderDate}" title="按下单日期筛选">
			<button type="submit" class="btn-search"><i class="fa fa-search"></i> 搜索</button>
			<c:if test="${not empty orderNo or not empty orderDate}"><a class="btn-reset" href="${ctx}/admin/orders">清除条件</a></c:if>
		</form>
		<c:if test="${not empty orderNo or not empty orderDate}">
			<div class="result-tip">搜索结果，共 ${orders.size()} 条</div>
		</c:if>
		<div style="display:flex;gap:22px;flex-wrap:wrap;align-items:center;margin:0 0 12px;padding:10px 14px;background:#fdf7ee;border:1px solid #f0e0c6;border-radius:8px;font-size:13px;color:#8a5a15;">
			<span><b>退票汇总</b>（全部订单）</span>
			<span>已退票 <b>${refundCount}</b> 单</span>
			<span>累计手续费 <b>¥${refundFeeTotal}</b></span>
			<span>累计实退 <b>¥${refundAmountTotal}</b></span>
			<c:if test="${refundLegacy > 0}">
				<span style="color:#b0532f;">（其中 ${refundLegacy} 单是补手续费字段之前的旧退票，无手续费记录）</span>
			</c:if>
			<span style="color:#a98a5b;">手续费按离起飞时间阶梯收取：&gt;7天 5%、3–7天 15%、24h–3天 30%、不足24h 不退</span>
		</div>
		<table class="table table-striped table-bordered" width="100%" cellspacing="0">
			<thead>
				<tr>
					<th>订单号</th><th>下单用户</th><th>航班号</th><th>航线</th>
					<th>乘机人</th><th>证件号</th><th>舱位</th><th>票价</th>
					<th>联系电话</th><th>下单时间</th><th>状态</th><th>操作</th>
				</tr>
			</thead>
			<tbody>
				<c:forEach items="${orders}" var="o">
					<tr>
						<td>${o.orderNo}</td>
						<td>${o.username}</td>
						<td>${o.flightNumber}</td>
						<td>${o.startCity} → ${o.endCity}</td>
						<td>${o.passengerName}</td>
						<td>${o.idCard}</td>
						<td>${o.grade}</td>
						<td>¥${o.price}</td>
						<td>${o.contactPhone}</td>
						<td>${o.orderDate}</td>
						<td><span class="label label-success">${o.status}</span>
							<c:if test="${o.status == '已退票' and o.refundAmount > 0}">
								<div style="font-size:11px;color:#8a5a15;margin-top:2px;white-space:nowrap;">
									手续费 ¥${o.refundFeeText}<br>实退 ¥${o.refundAmountText}
								</div>
							</c:if>
						</td>
						<td>
							<form class="inline-form" method="post" action="${ctx}/admin/orderDelete"
								onsubmit="return confirm('确定删除该订单？')">
								<input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
								<input type="hidden" name="orderId" value="${o.orderId}">
								<button type="submit" class="btn btn-danger btn-xs">删除</button>
							</form>
						</td>
					</tr>
				</c:forEach>
					<c:if test="${param.msg == 'released'}">
		<div class="msg-ok">已清理超时未支付订单 <b>${param.n}</b> 单（阈值 ${param.min} 分钟），座位已释放并按优先级补给候补。</div>
	</c:if>
	<c:if test="${empty orders}">
					<tr><td colspan="12" style="text-align:center;color:#999;">暂无订单数据</td></tr>
				</c:if>
			</tbody>
		</table>
		<c:if test="${empty orderNo and empty orderDate}">
			<div style="display:flex;justify-content:space-between;align-items:center;gap:12px;padding-top:14px;color:#888;font-size:13px;">
				<div style="display:flex;gap:8px;">
					<c:if test="${pageNo > 1}">
						<a class="btn btn-default btn-sm" href="${ctx}/admin/orders">« 首页</a>
					</c:if>
					<c:if test="${prevId >= 0}">
						<a class="btn btn-default btn-sm" href="${ctx}/admin/orders?lastId=${prevId}&trail=${prevTrail}">‹ 上一页</a>
					</c:if>
				</div>
				<span>每页 20 条　·　第 ${pageNo} 页　·　按主键书签翻页（不扫历史行）</span>
				<div>
					<c:if test="${hasMore}">
						<a class="btn btn-primary btn-sm" href="${ctx}/admin/orders?lastId=${nextId}&trail=${nextTrail}">下一页 ›</a>
					</c:if>
				</div>
			</div>
		</c:if>
	</div>
</body>
</html>
