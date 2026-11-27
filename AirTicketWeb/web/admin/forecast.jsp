<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>客流预测</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:22px;}
	.form-row{display:flex;gap:12px;align-items:flex-end;flex-wrap:wrap;margin-bottom:20px;}
	.form-row label{display:block;font-size:13px;color:#666;margin-bottom:6px;}
	.form-row input{height:40px;border:1px solid #d7dee8;border-radius:8px;padding:0 14px;font-size:14px;min-width:190px;}
	.btn-search{background:#6c5ce7;color:#fff;border:none;border-radius:8px;padding:10px 24px;font-size:14px;}
	#result{display:none;}
	.big{font-size:30px;font-weight:700;color:#2f6bd6;}
	.bar{height:12px;background:#eef1f6;border-radius:6px;overflow:hidden;margin:12px 0;}
	.bar span{display:block;height:100%;background:linear-gradient(90deg,#6c5ce7,#8e7cf3);}
	.meta{font-size:13px;color:#8a94a6;line-height:1.9;}
	.advice{margin-top:12px;background:#f8f9ff;border-left:4px solid #6c5ce7;padding:12px 16px;border-radius:8px;font-size:14px;color:#444;}
	.err{color:#c0392b;font-size:14px;}
</style>
</head>
<body>
	<div class="crumb">系统首页 › 算法功能 › 客流预测</div>
	<div class="panel-card">
		<form class="form-row" onsubmit="return false;">
			<div>
				<label>航班号</label>
				<input id="flightNumber" value="CA1801" placeholder="如 CA1801">
			</div>
			<div>
				<label>出行日期</label>
				<input id="date" type="date">
			</div>
			<button class="btn-search" id="go"><i class="fa fa-line-chart"></i> 预测客流</button>
		</form>

		<div id="result">
			<div class="big"><span id="idx"></span>% <small style="font-size:14px;color:#8a94a6;">预计上座率</small></div>
			<div class="bar"><span id="bar"></span></div>
			<div class="meta" id="meta"></div>
			<div class="advice" id="advice"></div>
		</div>
		<div class="err" id="err"></div>

		<div style="margin-top:18px;font-size:12px;color:#8a94a6;line-height:1.8;">
			模型说明：以「航线热度（真实订单数）+ 距起飞天数（衰减变换 1/(1+d/10)）+ 是否周末」三个特征做线性回归，
			系数用最小二乘法拟合。<br>
			天数用衰减而不是原始天数：否则预测会随天数一路下滑，远期航班会被压到 5% 的下限，衰减特征让远期结果自然趋于平稳。<br>
			由于订单量还很小，训练样本按业务规律合成，只有「热度」这一维来自真实订单，答辩时如实说明即可。
		</div>
	</div>

<script>
	document.getElementById("date").value = new Date(Date.now() + 7 * 86400000).toISOString().slice(0, 10);

	document.getElementById("go").addEventListener("click", function(){
		var no = document.getElementById("flightNumber").value.trim();
		var date = document.getElementById("date").value;
		var err = document.getElementById("err");
		var box = document.getElementById("result");
		err.textContent = "";
		fetch("${ctx}/forecast?flightNumber=" + encodeURIComponent(no) + "&date=" + date)
			.then(function(r){ return r.json(); })
			.then(function(d){
				if (d.error) { box.style.display = "none"; err.textContent = d.error; return; }
				box.style.display = "block";
				document.getElementById("idx").textContent = d.index;
				document.getElementById("bar").style.width = d.index + "%";
				document.getElementById("meta").innerHTML =
					"航班 " + d.flightNumber + "（" + d.startCity + " → " + d.endCity + "） · " + d.date
					+ "<br>距起飞 " + d.daysBefore + " 天" + (d.weekend ? "，是周末" : "，是工作日")
					+ "<br>整机座位（估算）" + d.capacity + " = 当前余票 " + d.seats + " + 已占座 " + d.occupied
					+ "（含待支付）"
					+ "；预计售出 " + d.predictSeats + " 张，售完还剩约 " + d.predictRemain + " 张（" + d.level + "客流）"
					+ "<br>模型系数：截距 " + d.model.intercept + "，热度 " + d.model.hot
					+ "，天数(衰减) " + d.model.daysBefore + "，周末 " + d.model.weekend;
				document.getElementById("advice").textContent = "运营建议：" + d.advice;
			})
			.catch(function(){ err.textContent = "算法服务没启动，先运行 AirAlgo/algo_server.py"; });
	});
</script>
</body>
</html>
