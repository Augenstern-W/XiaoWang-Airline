<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.air.dao.FlightDao,com.air.dao.UserDao,com.air.dao.OrderDao,com.air.model.Flight,com.air.model.User,com.air.model.Orders,java.util.*,java.text.SimpleDateFormat" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<%
	List<Flight> flights = new FlightDao().listAll();
	List<User> users = new UserDao().findAll();
	List<Orders> orders = new OrderDao().listAll();
	Set<String> routes = new HashSet<String>();
	for (Flight f : flights) routes.add(f.getStartCity() + "-" + f.getEndCity());
	pageContext.setAttribute("flightCount", flights.size());
	pageContext.setAttribute("routeCount", routes.size());
	pageContext.setAttribute("userCount", users.size());
	pageContext.setAttribute("orderCount", orders.size());
	String today = new SimpleDateFormat("yyyy年MM月dd日 E", Locale.CHINA).format(new Date());
	pageContext.setAttribute("today", today);

	// 航线订单分布（饼图）
	Map<Integer,Flight> flightMap = new HashMap<Integer,Flight>();
	for (Flight f : flights) flightMap.put(f.getFlightId(), f);
	Map<String,Integer> routeOrders = new LinkedHashMap<String,Integer>();
	for (Orders o : orders) {
		Flight f = flightMap.get(o.getFlightId());
		String route = (f == null) ? "其他航线" : f.getStartCity() + "-" + f.getEndCity();
		Integer cnt = routeOrders.get(route);
		routeOrders.put(route, cnt == null ? 1 : cnt + 1);
	}
	StringBuilder pie = new StringBuilder("[");
	for (Map.Entry<String,Integer> e : routeOrders.entrySet()) {
		pie.append("{name:'").append(e.getKey()).append("航线',value:").append(e.getValue()).append("},");
	}
	pie.append("]");
	pageContext.setAttribute("pieData", pie.toString());

	// 航班价格统计（柱状图，经济舱）
	StringBuilder priceNames = new StringBuilder();
	StringBuilder priceVals = new StringBuilder();
	for (Flight f : flights) {
		priceNames.append("'").append(f.getFlightNumber()).append("',");
		priceVals.append((int) f.getLowPrice()).append(",");
	}
	pageContext.setAttribute("priceNames", priceNames.toString());
	pageContext.setAttribute("priceVals", priceVals.toString());

	// 近 7 天订单趋势
	SimpleDateFormat keyDf = new SimpleDateFormat("yyyy-MM-dd");
	SimpleDateFormat labelDf = new SimpleDateFormat("MM-dd");
	StringBuilder dayLabels = new StringBuilder();
	StringBuilder dayVals = new StringBuilder();
	for (int i = 6; i >= 0; i--) {
		Calendar cal = Calendar.getInstance();
		cal.add(Calendar.DATE, -i);
		String key = keyDf.format(cal.getTime());
		int cnt = 0;
		for (Orders o : orders) {
			if (o.getOrderDate() != null && o.getOrderDate().startsWith(key)) cnt++;
		}
		dayLabels.append("'").append(labelDf.format(cal.getTime())).append("',");
		dayVals.append(cnt).append(",");
	}
	pageContext.setAttribute("dayLabels", dayLabels.toString());
	pageContext.setAttribute("dayVals", dayVals.toString());
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>系统首页</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.welcome-banner{
		background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border-radius:12px;
		padding:26px 28px;display:flex;align-items:center;justify-content:space-between;
		box-shadow:0 6px 18px rgba(108,92,231,.25);
	}
	.welcome-banner .left{display:flex;align-items:center;}
	.welcome-banner h3{margin:0;font-weight:700;}
	.welcome-banner h3 .fa{margin-right:12px;}
	.welcome-banner p{margin:6px 0 0;font-size:14px;color:#e8e4ff;}
	.stat-row{display:flex;gap:20px;margin-top:24px;flex-wrap:wrap;}
	.stat-card{flex:1;min-width:200px;background:#fff;border-radius:12px;padding:22px;display:flex;align-items:center;box-shadow:0 2px 10px rgba(0,0,0,.07);border-left:4px solid #6c5ce7;}
	.stat-card .icon{width:52px;height:52px;border-radius:12px;display:flex;align-items:center;justify-content:center;font-size:24px;color:#fff;margin-right:18px;}
	.stat-card .label{color:#888;font-size:14px;}
	.stat-card .num{font-size:28px;font-weight:700;color:#222;}
	.c-purple{background:#6c5ce7;} .c-blue{background:#2f6bd6;} .c-green{background:#27ae60;} .c-orange{background:#f39c12;}
	.b-purple{border-color:#6c5ce7;} .b-blue{border-color:#2f6bd6;} .b-green{border-color:#27ae60;} .b-orange{border-color:#f39c12;}
	.chart-row{display:flex;gap:20px;margin-top:24px;flex-wrap:wrap;}
	.chart-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:18px 20px;}
	.chart-card h5{margin:0 0 10px;color:#16324f;font-weight:700;font-size:15px;}
	.chart-card h5 .fa{color:#6c5ce7;margin-right:8px;}
	.w-half{flex:1.2;min-width:340px;}
	.w-half2{flex:1;min-width:340px;}
	.w-trend{flex:2;min-width:400px;}
	.w-quick{flex:1;min-width:240px;}
	.chart-box{height:320px;}
	.quick-item{display:flex;align-items:center;gap:10px;padding:14px 12px;color:#16324f;text-decoration:none;border-bottom:1px solid #f0f0f6;font-size:14px;}
	.quick-item:last-child{border-bottom:none;}
	.quick-item .fa{color:#6c5ce7;width:18px;text-align:center;}
	.quick-item:hover{color:#6c5ce7;background:#f8f7ff;border-radius:8px;}
	.quick-item .go{margin-left:auto;color:#bbb;font-size:12px;}
</style>
</head>
<body>
	<div class="welcome-banner">
		<div class="left">
			<div>
				<h3><i class="fa fa-home"></i>欢迎使用小汪航空后台管理系统</h3>
				<p>今天是 ${today}</p>
			</div>
		</div>
	</div>

	<div class="stat-row">
		<div class="stat-card b-purple">
			<div class="icon c-purple"><i class="fa fa-plane"></i></div>
			<div><div class="label">航班总数</div><div class="num">${flightCount}</div></div>
		</div>
		<div class="stat-card b-blue">
			<div class="icon c-blue"><i class="fa fa-map-marker"></i></div>
			<div><div class="label">航线数量</div><div class="num">${routeCount}</div></div>
		</div>
		<div class="stat-card b-green">
			<div class="icon c-green"><i class="fa fa-user"></i></div>
			<div><div class="label">用户数量</div><div class="num">${userCount}</div></div>
		</div>
		<div class="stat-card b-orange">
			<div class="icon c-orange"><i class="fa fa-clipboard"></i></div>
			<div><div class="label">订单总数</div><div class="num">${orderCount}</div></div>
		</div>
	</div>

	<div class="chart-row">
		<div class="chart-card w-half">
			<h5><i class="fa fa-pie-chart"></i>航班线路分布（按订单量）</h5>
			<div class="chart-box" id="routeChart"></div>
		</div>
		<div class="chart-card w-half2">
			<h5><i class="fa fa-bar-chart"></i>航班价格统计（经济舱 / 元）</h5>
			<div class="chart-box" id="priceChart"></div>
		</div>
	</div>

	<div class="chart-row">
		<div class="chart-card w-trend">
			<h5><i class="fa fa-line-chart"></i>订单趋势（近 7 天）</h5>
			<div class="chart-box" id="trendChart" style="height:260px;"></div>
		</div>
		<div class="chart-card w-quick">
			<h5><i class="fa fa-star"></i>快捷操作</h5>
			<a class="quick-item" href="${ctx}/admin/flightAdd"><i class="fa fa-plus"></i>添加航班信息<i class="fa fa-angle-right go"></i></a>
			<a class="quick-item" href="${ctx}/admin/flights"><i class="fa fa-list"></i>航班信息列表<i class="fa fa-angle-right go"></i></a>
			<a class="quick-item" href="${ctx}/admin/orders"><i class="fa fa-clipboard"></i>订单信息列表<i class="fa fa-angle-right go"></i></a>
			<a class="quick-item" href="${ctx}/admin/users"><i class="fa fa-users"></i>用户信息与授权<i class="fa fa-angle-right go"></i></a>
			<a class="quick-item" href="${ctx}/flights" target="_top"><i class="fa fa-globe"></i>返回前台首页<i class="fa fa-angle-right go"></i></a>
		</div>
	</div>

<script src="${ctx}/default/js/echarts.min.js"></script>
<script>
	var purple = "#6c5ce7";
	var palette = ["#6c5ce7","#8e7cf3","#2f6bd6","#27ae60","#f39c12","#e74c3c","#16a085","#d35400","#7f8c8d","#c0392b","#2980b9","#9b59b6"];

	// 航线分布饼图
	var pieData = ${pieData};
	var routeChart = echarts.init(document.getElementById("routeChart"));
	var pieOption = {
		color: palette,
		tooltip: { trigger: "item", formatter: "{b}<br/>{c} 张订单（{d}%）" },
		legend: { bottom: 0, type: "scroll", textStyle: { fontSize: 11 } },
		series: [{
			type: "pie", radius: ["38%", "62%"], center: ["50%", "44%"],
			label: { formatter: "{b}\n{d}%", fontSize: 11 },
			data: pieData
		}]
	};
	if (!pieData.length) {
		pieOption.title = { text: "暂无订单数据", left: "center", top: "middle", textStyle: { color: "#999", fontSize: 14, fontWeight: "normal" } };
	}
	routeChart.setOption(pieOption);

	// 航班价格柱状图
	var priceChart = echarts.init(document.getElementById("priceChart"));
	priceChart.setOption({
		tooltip: { trigger: "axis", formatter: "{b}<br/>经济舱 ¥{c}" },
		grid: { left: 50, right: 16, top: 30, bottom: 60 },
		xAxis: { type: "category", data: [${priceNames}], axisLabel: { rotate: 35, fontSize: 11 } },
		yAxis: { type: "value", name: "价格(元)" },
		series: [{
			type: "bar", data: [${priceVals}], barMaxWidth: 34,
			itemStyle: { color: purple, borderRadius: [5, 5, 0, 0] }
		}]
	});

	// 近 7 天订单趋势
	var trendChart = echarts.init(document.getElementById("trendChart"));
	trendChart.setOption({
		tooltip: { trigger: "axis", formatter: "{b}<br/>{c} 张订单" },
		grid: { left: 40, right: 20, top: 30, bottom: 34 },
		xAxis: { type: "category", data: [${dayLabels}], boundaryGap: false },
		yAxis: { type: "value", name: "订单数", minInterval: 1 },
		series: [{
			type: "line", data: [${dayVals}], smooth: true, symbolSize: 8,
			lineStyle: { color: purple, width: 3 }, itemStyle: { color: purple },
			areaStyle: { color: { type: "linear", x: 0, y: 0, x2: 0, y2: 1,
				colorStops: [{ offset: 0, color: "rgba(108,92,231,.30)" }, { offset: 1, color: "rgba(108,92,231,.02)" }] } }
		}]
	});

	window.addEventListener("resize", function(){
		routeChart.resize(); priceChart.resize(); trendChart.resize();
	});
</script>
</body>
</html>
