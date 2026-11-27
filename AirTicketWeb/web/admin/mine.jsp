<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>数据挖掘</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:20px 22px;margin-bottom:18px;}
	.card h4{margin:0 0 4px;color:#16324f;font-weight:700;font-size:16px;border-left:4px solid #6c5ce7;padding-left:10px;}
	.card .sub{color:#93a1b3;font-size:12.5px;margin:6px 0 16px;}
	.tiles{display:flex;gap:14px;flex-wrap:wrap;}
	.tile{flex:1 1 150px;background:#f8fbfe;border:1px solid #e3ebf5;border-radius:10px;padding:14px 16px;}
	.tile .n{font-size:26px;font-weight:800;color:#16324f;}
	.tile .t{font-size:12.5px;color:#8a97a8;margin-top:2px;}
	.bar-row{display:flex;align-items:center;gap:10px;margin-bottom:8px;font-size:13px;color:#4a6b8f;}
	.bar-row .lab{flex:0 0 130px;text-align:right;color:#5b7796;}
	.bar-row .track{display:block;flex:1;height:18px;background:#f0f4f9;border-radius:9px;overflow:hidden;}
	.bar-row .fill{display:block;height:18px;background:linear-gradient(90deg,#8e7cf3,#6c5ce7);border-radius:9px;}
	.bar-row .val{flex:0 0 auto;min-width:210px;color:#7b8a9c;white-space:nowrap;}
	table.grid{width:100%;font-size:13px;}
	table.grid th{background:#f7fafc;color:#5b7796;font-weight:600;text-align:center;padding:8px;}
	table.grid td{padding:7px 8px;text-align:center;border-top:1px solid #f0f4f9;}
	.cluster-cards{display:flex;gap:14px;flex-wrap:wrap;}
	.ccard{flex:1 1 240px;border-radius:10px;padding:14px 16px;color:#fff;}
	.ccard .big{font-size:15px;font-weight:700;margin-bottom:6px;}
	.ccard .meta{font-size:12.5px;opacity:.92;line-height:1.8;}
	.note{font-size:12.5px;color:#93a1b3;line-height:1.9;margin-top:10px;}
	.cl-tools{display:flex;align-items:center;gap:8px;font-size:13px;color:#5b7796;margin:14px 0 6px;}
	.cl-tools select{height:30px;border:1px solid #dfe6ef;border-radius:6px;padding:0 8px;font-size:13px;color:#4a6b8f;}
	.cl-cnt{color:#93a1b3;margin-left:4px;}
	.pager{display:flex;justify-content:space-between;align-items:center;gap:12px;padding-top:14px;font-size:13px;color:#888;}
	.pager .btns{display:flex;gap:8px;}
	.pager a{padding:5px 13px;border:1px solid #dfe6ef;border-radius:6px;color:#4a6b8f;text-decoration:none;background:#fff;font-size:13px;}
	.pager a:hover{border-color:#c9bdf5;color:#6c5ce7;}
	.pager a.off{opacity:.4;pointer-events:none;}
	.pager .cur{color:#6c5ce7;}
	.err{background:#fdf2f2;border-left:4px solid #e74c3c;color:#c0392b;padding:12px 16px;border-radius:8px;}
</style>
</head>
<body>
	<div class="crumb">系统首页 <i class="fa fa-angle-right"></i> 算法功能 <i class="fa fa-angle-right"></i> 数据挖掘</div>
	<div id="app"></div>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script>
	var D = ${mineJson};
	var COLORS = ["#6c5ce7", "#27ae60", "#e8a33d", "#2f88bd", "#e2413a", "#8e7cf3"];

	function tile(n, t){ return "<div class='tile'><div class='n'>" + n + "</div><div class='t'>" + t + "</div></div>"; }
	function bars(rows, max, fmt){
		var h = "";
		rows.forEach(function(r){
			var w = max > 0 ? Math.max(2, Math.round(r.value * 100 / max)) : 0;
			h += "<div class='bar-row'><span class='lab'>" + r.label + "</span>" +
				"<span class='track'><span class='fill' style='width:" + w + "%;" +
				(r.color ? "background:" + r.color : "") + "'></span></span>" +
				"<span class='val'>" + (fmt ? fmt(r) : r.value) + "</span></div>";
		});
		return h;
	}

	function render(){
		if (D.error) { $("#app").html("<div class='err'>" + D.error + "</div>"); return; }
		var s = D.stats, o = s.overview, html = "";

		// 概览
		html += "<div class='card'><h4>数据总览</h4><div class='sub'>真实业务库（orders / flight / user）＋ 爬虫采集（crawl_item）</div><div class='tiles'>" +
			tile(o.users, "注册用户") + tile(o.flights, "航班数") + tile(o.orders, "订单总数") +
			tile(o.paidOrders, "成交订单") + tile("¥" + Math.round(o.paidAmount), "成交金额") +
			tile("¥" + o.avgPrice, "平均客单价") + "</div>";
		if (o.crawl && o.crawl.length) {
			var c = o.crawl.map(function(x){ return x.category + " " + x.count + " 条"; }).join("　·　");
			html += "<div class='note'>爬虫采集存量：" + c + "（crawler.py 抓取，重复内容自动去重）</div>";
		}
		html += "</div>";

		// 航线热度
		var maxRoute = Math.max.apply(null, s.routeHeat.map(function(x){ return x.count; }));
		html += "<div class='card'><h4>航线热度 Top " + s.routeHeat.length + "</h4>" +
			"<div class='sub'>按成交订单数排序，括号里是平均票价</div>" +
			bars(s.routeHeat.map(function(x){ return {label:x.route, value:x.count, avg:x.avg}; }), maxRoute,
				function(r){ return r.value + " 单（均价 ¥" + r.avg + "）"; }) + "</div>";

		// 舱位占比
		var maxCabin = Math.max.apply(null, s.cabinShare.map(function(x){ return x.count; }));
		html += "<div class='card'><h4>舱位结构</h4><div class='sub'>经济舱贡献了多数订单，但金额占比被头等/商务拉高</div>" +
			bars(s.cabinShare.map(function(x, i){ return {label:x.cabin, value:x.count, share:x.share, amt:x.amountShare, color:COLORS[i%6]}; }), maxCabin,
				function(r){ return r.value + " 单（" + r.share + "%）· 金额占 " + r.amt + "%"; }) + "</div>";

		// 退款分析
		var rf = s.refund;
		html += "<div class='card'><h4>退票分析</h4><div class='sub'>整体退票率 " + (rf.overall ? rf.overall.rate : 0) + "%（" +
			(rf.overall ? rf.overall.refunded : 0) + " / " + (rf.overall ? rf.overall.total : 0) + " 单）</div>" +
			"<table class='grid'><tr><th>舱位</th><th>订单数</th><th>退票数</th><th>退票率</th></tr>";
		rf.byCabin.forEach(function(x){ html += "<tr><td>" + x.label + "</td><td>" + x.total + "</td><td>" + x.refunded + "</td><td>" + x.rate + "%</td></tr>"; });
		html += "</table><div style='height:12px;'></div>" +
			"<table class='grid'><tr><th>距起飞</th><th>订单数</th><th>退票数</th><th>退票率</th></tr>";
		rf.byAdvance.forEach(function(x){ html += "<tr><td>" + x.label + "</td><td>" + x.total + "</td><td>" + x.refunded + "</td><td>" + x.rate + "%</td></tr>"; });
		html += "</table></div>";

		// 客单价分布 + 下单时段
		var maxPrice = Math.max.apply(null, s.priceDist.map(function(x){ return x.count; }));
		html += "<div class='card'><h4>成交客单价分布</h4><div class='sub'>分档统计已支付订单</div>" +
			bars(s.priceDist.map(function(x){ return {label:x.label, value:x.count}; }), maxPrice) + "</div>";

		var maxHour = Math.max.apply(null, s.orderHour.map(function(x){ return x.count; }));
		html += "<div class='card'><h4>下单时段分布</h4><div class='sub'>按小时聚合，能看出用户习惯集中在哪个时段</div>" +
			bars(s.orderHour.filter(function(x){ return x.count > 0; }).map(function(x){ return {label:x.hour + " 点", value:x.count}; }), maxHour) + "</div>";

		// 会员画像
		html += "<div class='card'><h4>会员等级画像</h4><div class='sub'>等级由里程积分决定（1000 银卡 / 5000 金卡）</div>" +
			"<table class='grid'><tr><th>等级</th><th>人数</th><th>订单数</th><th>成交金额</th><th>人均单数</th><th>平均客单价</th><th>退票率</th></tr>";
		s.member.forEach(function(m){
			html += "<tr><td>" + m.level + "</td><td>" + m.users + "</td><td>" + m.orders + "</td><td>¥" + m.amount +
				"</td><td>" + m.avgOrder + "</td><td>¥" + m.avgPrice + "</td><td>" + m.refundRate + "%</td></tr>";
		});
		html += "</table></div>";

		// 聚类
		var cl = D.cluster;
		if (cl.clusters && cl.clusters.length) {
			html += "<div class='card'><h4>用户聚类（KMeans，k=" + cl.k + "）</h4>" +
				"<div class='sub'>参与聚类用户 " + (cl.sampleSize || (cl.users ? cl.users.length : 0)) + " 人　·　" +
				"特征：订单数 / 平均客单价 / 退票率 / 平均提前天数 / 头等商务占比，先做 z-score 标准化再聚类</div>" +
				"<div class='cluster-cards'>";
			cl.clusters.forEach(function(c){
				var cen = c.centroid, meta = "";
				Object.keys(cen).forEach(function(key){ meta += key + "：" + cen[key] + "<br>"; });
				html += "<div class='ccard' style='background:" + COLORS[c.id%6] + "'>" +
					"<div class='big'>簇 " + c.id + "（" + c.size + " 人）</div>" +
					"<div class='meta'>" + c.persona + "<br>" + meta + "</div></div>";
			});
			html += "</div>";
			// 筛选条 + 表格容器（分页在 renderClusterTable 里单独渲染，翻页只重画表格）
			html += "<div class='cl-tools'>" +
				"<span>筛选：</span><select id='clFilter'>" +
				"<option value=''>全部簇</option>";
			cl.clusters.forEach(function(c){
				html += "<option value='" + c.id + "'>簇 " + c.id + "（" + c.size + " 人）</option>";
			});
			html += "</select><span id='clCount' class='cl-cnt'></span></div>" +
				"<div id='clusterTable'></div>";
			html += "</div>";
		}

		html += "<div class='note'>说明：描述性统计基于真实订单数据；聚类特征已做 z-score 标准化，簇中心按原始量纲还原，" +
			"参与聚类的用户数随数据增长自动变化。</div>";
		$("#app").html(html);
		renderClusterTable();
	}

	// ---------------- 聚类表格 + 分页 ----------------

	var CL = {page: 1, size: 10, filter: ""};

	function clusterRows(){
		var users = (D.cluster && D.cluster.users) || [];
		if (CL.filter === "") return users;
		return users.filter(function(u){ return String(u.cluster) === String(CL.filter); });
	}

	function renderClusterTable(){
		if (!D.cluster || !D.cluster.users || !D.cluster.users.length) return;
		var rows = clusterRows();
		var total = rows.length;
		var totalPages = Math.max(1, Math.ceil(total / CL.size));
		if (CL.page > totalPages) CL.page = totalPages;
		if (CL.page < 1) CL.page = 1;
		var start = (CL.page - 1) * CL.size;
		var pageRows = rows.slice(start, start + CL.size);

		var h = "<table class='grid'><tr><th>#</th><th>用户</th><th>簇</th><th>订单数</th><th>平均客单价</th>" +
			"<th>退票率</th><th>平均提前天数</th><th>头等商务占比</th></tr>";
		if (!pageRows.length) {
			h += "<tr><td colspan='8' style='color:#999;'>该条件下没有用户</td></tr>";
		}
		pageRows.forEach(function(u, i){
			h += "<tr><td>" + (start + i + 1) + "</td><td>" + u.username + "</td>" +
				"<td><span style='color:" + COLORS[u.cluster % 6] + ";font-weight:700;'>簇 " + u.cluster + "</span></td>" +
				"<td>" + u.orders + "</td><td>¥" + u.avgPrice + "</td><td>" + u.refundRate + "%</td>" +
				"<td>" + u.advanceDays + "</td><td>" + u.premiumRatio + "%</td></tr>";
		});
		h += "</table>";

		// 分页条：[« 首页][‹ 上一页]  第 N / M 页（第 a–b 条，共 total 人）  [下一页 ›][末页 »]
		var from = total === 0 ? 0 : start + 1;
		var to = Math.min(start + CL.size, total);
		h += "<div class='pager'>" +
			"<div class='btns'>" +
			"<a href='javascript:void(0)' data-page='1' class='" + (CL.page <= 1 ? "off" : "") + "'>« 首页</a>" +
			"<a href='javascript:void(0)' data-page='" + (CL.page > 1 ? CL.page - 1 : 1) + "' class='" + (CL.page <= 1 ? "off" : "") + "'>‹ 上一页</a>" +
			"</div>" +
			"<span>第 <b class='cur'>" + CL.page + "</b> / " + totalPages + " 页（第 " + from + "–" + to + " 条，共 " + total + " 人）</span>" +
			"<div class='btns'>" +
			"<a href='javascript:void(0)' data-page='" + (CL.page < totalPages ? CL.page + 1 : totalPages) + "' class='" + (CL.page >= totalPages ? "off" : "") + "'>下一页 ›</a>" +
			"<a href='javascript:void(0)' data-page='" + totalPages + "' class='" + (CL.page >= totalPages ? "off" : "") + "'>末页 »</a>" +
			"</div></div>";

		$("#clusterTable").html(h);
		if ($("#clCount").length) {
			$("#clCount").text(CL.filter === "" ? "共 " + total + " 人" : "筛出 " + total + " 人");
		}
	}

	$(document).on("click", "#clusterTable a[data-page]", function(){
		var p = parseInt($(this).attr("data-page"), 10);
		if (!p || $(this).hasClass("off")) return;
		CL.page = p;
		renderClusterTable();
	});

	$(document).on("change", "#clFilter", function(){
		CL.filter = $(this).val();
		CL.page = 1;          // 换筛选条件回到第一页，避免停在空页
		renderClusterTable();
	});

	$(render);
</script>
</body>
</html>
