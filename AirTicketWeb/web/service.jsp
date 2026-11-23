<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ page import="com.air.model.Flight,com.air.model.Orders,com.air.model.User"%>
<%@ page import="com.air.dao.FlightDao,com.air.dao.OrderDao"%>
<%@ page import="java.util.*"%>
<%
	pageContext.setAttribute("ctx", request.getContextPath());
	String today = new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date());
	pageContext.setAttribute("today", today);
	String code = request.getParameter("code");
	if (code == null || code.trim().isEmpty()) code = "timetable";

	Map<String,String> titles = new HashMap<String,String>();
	titles.put("timetable","航班时刻表");
	titles.put("status","航班动态查询");
	titles.put("baggage","行李损坏及丢失申报");
	titles.put("change","客票变更");
	titles.put("seat","预选座位");
	titles.put("travel","出行服务");
	titles.put("consign","行李托运");
	titles.put("lounge","休息室预定");
	titles.put("checkin","办理值机");
	titles.put("boarding","补打登机牌");
	String title = titles.containsKey(code) ? titles.get(code) : "服务办理";
	pageContext.setAttribute("pageTitle", title);
	pageContext.setAttribute("code", code);

	// 航班数据（时刻表 / 动态查询）
	List<Flight> allFlights = new FlightDao().listAll();
	String flightNo = request.getParameter("flightNo");
	String qStart = request.getParameter("startCity");
	String qEnd = request.getParameter("endCity");
	List<Flight> statusFlights = new ArrayList<Flight>();
	for (Flight f : allFlights) {
		boolean ok = true;
		if (flightNo != null && !flightNo.trim().isEmpty()
				&& (f.getFlightNumber() == null || !f.getFlightNumber().toLowerCase().contains(flightNo.trim().toLowerCase()))) ok = false;
		if (ok && qStart != null && !qStart.trim().isEmpty() && !f.getStartCity().contains(qStart.trim())) ok = false;
		if (ok && qEnd != null && !qEnd.trim().isEmpty() && !f.getEndCity().contains(qEnd.trim())) ok = false;
		if (ok) statusFlights.add(f);
	}
	pageContext.setAttribute("allFlights", allFlights);
	pageContext.setAttribute("statusFlights", statusFlights);

	// 选座用：每个航班的真实舱位构成（头等 / 商务 / 经济 座位数），前端据此生成座位图
	StringBuilder cabinJson = new StringBuilder("{");
	for (Flight f : allFlights) {
		if (f.getFlightNumber() == null) continue;
		if (f.getHighSeat() + f.getMidSeat() + f.getLowSeat() <= 0) continue;
		if (cabinJson.length() > 1) cabinJson.append(",");
		cabinJson.append("\"").append(f.getFlightNumber().trim().toUpperCase()).append("\":{")
			.append("\"first\":").append(f.getHighSeat()).append(",")
			.append("\"biz\":").append(f.getMidSeat()).append(",")
			.append("\"eco\":").append(f.getLowSeat()).append("}");
	}
	cabinJson.append("}");
	pageContext.setAttribute("cabinJson", cabinJson.toString());

	// 选座用：已被预选的座位（服务单 type=seat，detail 形如「23A（免费）」）→ 航班号 -> [座位号]
	StringBuilder takenJson = new StringBuilder("{");
	try {
		Map<String, List<String>> takenMap = new LinkedHashMap<String, List<String>>();
		for (com.air.model.ServiceOrder so : new com.air.dao.ServiceOrderDao().listAll("seat")) {
			if (so.getFlightNo() == null || so.getDetail() == null) continue;
			java.util.regex.Matcher mt = java.util.regex.Pattern.compile("(\\d{1,2}[A-K])").matcher(so.getDetail());
			if (!mt.find()) continue;
			String fno = so.getFlightNo().trim().toUpperCase();
			if (!takenMap.containsKey(fno)) takenMap.put(fno, new ArrayList<String>());
			takenMap.get(fno).add(mt.group(1));
		}
		boolean firstPair = true;
		for (Map.Entry<String, List<String>> en : takenMap.entrySet()) {
			if (!firstPair) takenJson.append(",");
			firstPair = false;
			takenJson.append("\"").append(en.getKey()).append("\":[");
			for (int i = 0; i < en.getValue().size(); i++) {
				if (i > 0) takenJson.append(",");
				takenJson.append("\"").append(en.getValue().get(i)).append("\"");
			}
			takenJson.append("]");
		}
	} catch (Exception ex) { }
	takenJson.append("}");
	pageContext.setAttribute("takenJson", takenJson.toString());

	// 当前乘客订单
	User su = (User) session.getAttribute("user");
	List<Orders> myOrders = su == null ? new ArrayList<Orders>() : new OrderDao().listByUser(su.getId());
	pageContext.setAttribute("myOrders", myOrders);

	String boardingNo = request.getParameter("orderNo");
	Orders boardingOrder = null;
	if (boardingNo != null && !boardingNo.trim().isEmpty()) {
		for (Orders o : myOrders) {
			if (boardingNo.trim().equals(o.getOrderNo())) { boardingOrder = o; break; }
		}
	}
	pageContext.setAttribute("boardingOrder", boardingOrder);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>${pageTitle} - 小汪航空</title>
<link rel="icon" type="image/png" href="${ctx}/default/images/logo-mark.png">
<link href="${ctx}/default/css/bootstrap.min.css" rel="stylesheet">
<link href="${ctx}/admin/asset/css/plugins/font-awesome.min.css" rel="stylesheet">
<style>
	body{background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;margin:0;}
	.brand-bar{background:#16324f;color:#fff;padding:14px 0;}
	.brand-bar .brand{display:flex;align-items:center;font-size:20px;font-weight:700;}
	.brand-bar .brand .fa{margin-right:10px;color:#8e7cf3;}
	.brand-bar .right{display:flex;align-items:center;justify-content:flex-end;}
	.avatar{width:36px;height:36px;border-radius:50%;background:#6c5ce7;display:inline-flex;align-items:center;justify-content:center;margin-right:8px;}
	.btn-portal{background:#6c5ce7;color:#fff;border:none;border-radius:20px;padding:8px 22px;}
	.brand-bar a.link{color:#dceeff;margin-left:18px;text-decoration:none;font-size:14px;}
	.main-nav{background:#2f6bd6;}
	.main-nav ul{list-style:none;margin:0;padding:0;display:flex;justify-content:center;}
	.main-nav li a{display:block;color:#fff;padding:14px 26px;font-size:15px;text-decoration:none;}
	.main-nav li a .fa{margin-right:8px;}
	.main-nav li:hover a,.main-nav li.active a{background:rgba(0,0,0,.18);}
	.main-nav li:hover .dropdown-menu a,.main-nav li.active .dropdown-menu a{background:transparent;}
	.main-nav li{position:relative;}
	.dropdown-menu{display:block;position:absolute;top:100%;left:0;background:#16324f;min-width:200px;box-shadow:0 8px 20px rgba(0,0,0,.15);z-index:1000;padding:10px 0;opacity:0;visibility:hidden;transform:translateY(-16px);transition:opacity .3s ease,transform .3s ease,visibility 0s linear .3s;pointer-events:none;will-change:transform,opacity;}
	.has-dropdown::after{content:"";position:absolute;top:100%;left:0;right:0;height:12px;}
	.has-dropdown:hover .dropdown-menu{opacity:1;visibility:visible;transform:translateY(0);pointer-events:auto;transition:opacity .3s ease,transform .3s ease,visibility 0s;}
	.main-nav .dropdown-menu a{display:block;color:#fff;padding:10px 18px;font-size:14px;background:transparent;}
	.main-nav .dropdown-menu a:hover{background:transparent;color:#e74c3c;}
	.dropdown-menu.mega{display:flex;min-width:560px;padding:18px 22px;gap:26px;}
	.drop-col{flex:1;}
	.drop-col h6{color:#e8f1ff;font-weight:700;margin:0 0 8px;font-size:14px;}
	.drop-col a{padding:6px 0;}
	.wrap{padding:26px 0 60px;}
	.crumb{color:#888;font-size:14px;margin-bottom:18px;}
	.crumb a{color:#2f6bd6;text-decoration:none;}
	.side-col{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:10px;margin-bottom:20px;}
	.svc-group{margin-bottom:4px;}
	.svc-group-title{display:flex;align-items:center;gap:8px;padding:13px 10px;color:#16324f;font-weight:700;cursor:pointer;font-size:15px;user-select:none;}
	.svc-group-title:hover{color:#6c5ce7;}
	.svc-group-title .gicon{color:#6c5ce7;width:18px;text-align:center;}
	.svc-group-title .arrow{margin-left:auto;font-size:12px;color:#999;transition:transform .2s;}
	.svc-group.open .svc-group-title .arrow{transform:rotate(180deg);}
	.svc-group-body{display:none;padding-bottom:6px;}
	.svc-group.open .svc-group-body{display:block;}
	.side-col a{display:block;padding:10px 12px 10px 30px;color:#555;text-decoration:none;font-size:14px;border-left:3px solid transparent;border-radius:0 6px 6px 0;}
	.side-col a:hover{background:#f4f2ff;color:#6c5ce7;}
	.side-col a.cur{border-left-color:#6c5ce7;background:#f0eeff;color:#6c5ce7;font-weight:600;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:26px;}
	.panel-card h3{margin-top:0;color:#16324f;font-weight:700;border-left:4px solid #6c5ce7;padding-left:10px;}
	.panel-card .desc{color:#888;font-size:14px;margin-bottom:20px;}
	.form-control{height:42px;border-radius:8px;}
	.btn-purple{background:#6c5ce7;border:none;border-radius:8px;padding:10px 26px;color:#fff;}
	.btn-purple:hover{background:#5a4bd1;color:#fff;}
	table thead th{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border:none;}
	table th,table td{text-align:center;vertical-align:middle;}
	.badge-delay{background:#e74c3c;color:#fff;padding:2px 10px;border-radius:10px;font-size:12px;}
	.badge-ok{background:#27ae60;color:#fff;padding:2px 10px;border-radius:10px;font-size:12px;}
	.empty{text-align:center;color:#999;padding:30px 0;}
	/* 座位图 */
	.flight-combo{position:relative;}
	.flight-input{padding-right:36px;}
	.flight-caret{position:absolute;right:0;top:0;width:36px;height:34px;line-height:34px;text-align:center;color:#6c5ce7;cursor:pointer;}
	.flight-caret:hover{color:#4a3fb5;}
	.flight-list{display:none;position:absolute;top:38px;left:0;right:0;background:#fff;border:1px solid #e3ddff;border-radius:8px;box-shadow:0 10px 26px rgba(0,0,0,.12);max-height:220px;overflow:auto;z-index:60;}
	.flight-list.open{display:block;}
	.flight-item{padding:10px 12px;font-size:13px;color:#16324f;cursor:pointer;border-bottom:1px solid #f4f4f8;}
	.flight-item:last-child{border-bottom:none;}
	.flight-item:hover{background:#f4f2ff;color:#6c5ce7;}
	.flight-none{padding:12px;color:#999;font-size:13px;}
	.plane{position:relative;max-width:480px;margin:10px auto 0;}
	.plane .wing{position:absolute;top:36%;width:110px;height:230px;background:#dde7f7;z-index:0;pointer-events:none;}
	.plane .wing.l{right:calc(100% - 5px);clip-path:polygon(100% 18%, 0 58%, 0 70%, 100% 64%);}
	.plane .wing.r{left:calc(100% - 5px);clip-path:polygon(0 18%, 100% 58%, 100% 70%, 0 64%);}
	.plane .stab{position:absolute;bottom:74px;width:58px;height:100px;background:#dde7f7;z-index:0;pointer-events:none;}
	.plane .stab.l{right:calc(100% - 5px);clip-path:polygon(100% 24%, 0 58%, 0 70%, 100% 78%);}
	.plane .stab.r{left:calc(100% - 5px);clip-path:polygon(0 24%, 100% 58%, 100% 70%, 0 78%);}
	.plane .nose{position:relative;z-index:2;height:110px;background:#eef2fb;margin:0 -2px -1px;
		clip-path:polygon(50% 0, 53% 6%, 58% 16%, 64% 32%, 71% 52%, 79% 76%, 100% 100%, 0 100%, 21% 76%, 29% 52%, 36% 32%, 42% 16%, 47% 6%);}
	.plane .tail{position:relative;z-index:2;height:110px;background:#eef2fb;margin:-1px -2px 0;
		clip-path:polygon(0 0, 100% 0, 78% 30%, 66% 62%, 50% 100%, 34% 62%, 22% 30%);
		color:#9aa7bd;font-size:12px;letter-spacing:1px;text-align:center;padding-top:16px;}
	.cabin{position:relative;z-index:2;background:#f6f8fc;border-left:2px solid #dde4ef;border-right:2px solid #dde4ef;padding:14px 6px 10px;}
	.cabin-head{text-align:center;color:#9aa7bd;font-size:12px;letter-spacing:2px;margin-bottom:12px;}
	.seat-head{display:flex;justify-content:center;align-items:center;margin-bottom:8px;}
	.seat-head span{width:36px;margin:0 4px;text-align:center;font-size:12px;color:#9aa7bd;font-weight:600;}
	.seat-head .gap{width:30px;}
	.seat-row{display:flex;justify-content:center;align-items:center;margin-bottom:8px;padding:2px 0;}
	.seat-row.exit{background:#f2fcf6;border-radius:8px;}
	.row-no{width:30px;text-align:center;color:#93a0b5;font-size:12px;}
	.seat{width:36px;height:30px;margin:0 4px;border:1px solid #c9d2e2;border-radius:6px;background:#fff;
		text-align:center;line-height:28px;color:#7b8a9c;cursor:pointer;font-size:12px;transition:.15s;}
	.seat:hover{border-color:#6c5ce7;color:#6c5ce7;}
	.seat.selected{background:#6c5ce7;color:#fff;border-color:#6c5ce7;}
	.seat.taken{background:#e8ebf1;border-color:#e8ebf1;color:#c3cad6;cursor:not-allowed;}
	.seat.taken:hover{border-color:#e8ebf1;color:#c3cad6;}
	.seat.exit-seat{border-color:#9fe0b8;background:#f2fcf6;}
	.exit-tag{width:56px;text-align:center;color:#27ae60;font-size:11px;font-weight:700;letter-spacing:1px;}
	.cabin-foot{text-align:center;color:#9aa7bd;font-size:12px;letter-spacing:1px;margin-top:12px;}
	.lounge-card{border:1px solid #eee;border-radius:10px;padding:18px;margin-bottom:16px;}
	.lounge-card h5{margin:0 0 6px;color:#16324f;}
	.lounge-card p{margin:0;color:#888;font-size:13px;}
	.price-tag{display:inline-block;margin-left:8px;font-size:13px;font-weight:700;}
	.price-free{color:#27ae60;}
	.price-paid{color:#e74c3c;}
	.seat.pre{border-color:#f0a13c;background:#fff7ea;color:#d47f16;}
	.seat.pre:hover{border-color:#e67e22;color:#d35400;}
	.seat.pre.selected{background:#e67e22;color:#fff;border-color:#e67e22;}
	.seat-price{font-size:11px;color:#999;margin-top:6px;}
	.price-note{background:#faf9ff;border-left:3px solid #6c5ce7;padding:10px 14px;border-radius:6px;color:#666;font-size:13px;margin-bottom:16px;}
	.price-note b{color:#16324f;}
	.pass{border:2px dashed #6c5ce7;border-radius:12px;padding:24px;margin-top:16px;background:#faf9ff;}
	.pass .pass-no{font-size:22px;font-weight:700;color:#6c5ce7;letter-spacing:2px;}
	.ai-bag{margin-top:26px;padding:18px 20px;border:1px dashed #b9c7dd;border-radius:12px;background:#f8fbff;}
	.ai-bag h5{font-size:16px;font-weight:700;color:#16324f;margin:0 0 6px;}
	.ai-bag h5 .fa{color:#6c5ce7;margin-right:6px;}
	.ai-bag .hint{color:#7b8a9c;font-size:13px;margin:0 0 14px;}
	.ai-bag img{max-width:100%;border-radius:10px;display:block;box-shadow:0 4px 14px rgba(22,50,79,.12);}
	.ai-bag #bagInfo{margin-top:12px;font-size:13px;color:#16324f;line-height:1.9;}
	.ai-bag .bag-tag{display:inline-block;background:#efeaff;color:#6c5ce7;border-radius:12px;padding:1px 10px;margin-right:6px;}
	.ai-bag .bag-next{margin-top:10px;background:#eafaf1;border-left:4px solid #27ae60;border-radius:8px;padding:9px 12px;font-size:13px;color:#1e7d4a;}
	.ai-bag .bag-next b{font-size:15px;margin:0 4px;}
	/* 行李额预检卡 */
	.bag-check{border:1px solid #dbe4f0;border-radius:12px;padding:16px 18px;margin:18px 0 16px;background:#f8fbff;transition:box-shadow .25s,border-color .25s;}
	.bag-check.flash{border-color:#27ae60;box-shadow:0 0 0 3px rgba(39,174,96,.18);}
	.bag-check .bc-head{display:flex;align-items:baseline;gap:10px;flex-wrap:wrap;margin-bottom:12px;}
	.bag-check .bc-title{font-size:15px;font-weight:700;color:#16324f;}
	.bag-check .bc-sub{font-size:12px;color:#93a1b3;}
	.bag-check .bc-grid{display:flex;flex-wrap:wrap;gap:10px;}
	.bag-check .bc-grid>div{flex:1 1 150px;background:#fff;border:1px solid #e6edf6;border-radius:9px;padding:9px 12px;}
	.bag-check .bc-grid span{display:block;font-size:11.5px;color:#8b9bb0;margin-bottom:3px;}
	.bag-check .bc-grid b{font-size:14px;color:#16324f;}
	.bag-check .bc-total{display:flex;align-items:baseline;gap:10px;flex-wrap:wrap;margin-top:12px;padding-top:12px;border-top:1px dashed #dbe4f0;}
	.bag-check .bc-total span{font-size:13px;color:#7b8a9c;}
	.bag-check .bc-total em{font-style:normal;font-size:24px;font-weight:800;color:#27ae60;letter-spacing:.5px;}
	.bag-check.over .bc-total em{color:#e74c3c;}
	.bag-check .bc-total i{font-style:normal;font-size:12px;color:#8b9bb0;}
	.bag-check .bc-note{margin-top:12px;font-size:11.8px;line-height:1.8;color:#8a97a8;background:#fff;border-radius:8px;padding:9px 12px;}
	.bag-check .bc-note b{color:#5b7796;}
	/* ===== 选座图（仿航司风格） ===== */
	.seat-wrap{display:flex;justify-content:center;align-items:flex-start;gap:20px;margin:8px 0 0;}
	.mini{position:relative;width:240px;height:480px;flex:0 0 240px;cursor:grab;user-select:none;}
	.mini.dragging{cursor:grabbing;}
	.mini svg{width:100%;height:100%;display:block;}
	.mini .fuse{fill:#e8f1fa;stroke:#b9cde4;stroke-width:1.2;}
	.mini .wing{fill:#d7e6f6;stroke:#b9cde4;stroke-width:1;}
	.mini .wing2{fill:#c9dbf0;stroke:#b9cde4;stroke-width:1;}
	.mini .wc{fill:#fff;stroke:#b9cde4;stroke-width:1;}
	.mini .wct{font-size:7px;fill:#7b8a9c;text-anchor:middle;font-family:Arial,sans-serif;}
	.mini .exitdoor{fill:#27ae60;}
	#miniSeats{position:absolute;left:50%;transform:translateX(-50%);top:19%;height:74%;width:56px;
		display:flex;flex-direction:column;justify-content:space-between;z-index:1;pointer-events:none;}
	#miniSeats .mrow{display:flex;justify-content:center;}
	#miniSeats .mdot{width:6.5px;height:6px;border-radius:2px;background:#4aa3d8;margin:0 .5px;}
	#miniSeats .mdot.pre{background:#7cc0e8;}
	#miniSeats .mdot.first{background:#d9a838;}
	#miniSeats .mdot.biz{background:#8a70e8;}
	#miniSeats .mdot.exit{background:#27ae60;}
	#miniSeats .mdot.taken{background:#17557a;}
	#miniSeats .mdot.selected{background:#e2413a;}
	#miniSeats .mgrass{width:4px;}
	.mini-window{position:absolute;left:50%;transform:translateX(-50%);width:25%;border:2px solid #e2413a;border-radius:3px;
		background:rgba(226,65,58,.10);top:0;height:33.3%;z-index:3;}
	.seat-area{flex:0 0 auto;}
	.seat-cols{display:flex;align-items:center;justify-content:center;margin-bottom:8px;}
	.seat-cols span{width:32px;margin:0 3px;text-align:center;font-size:12px;color:#8b9bb0;font-weight:600;}
	.seat-cols .gap{width:26px;}
	.srow{display:flex;align-items:center;justify-content:center;margin-bottom:6px;position:relative;}
	.rno{width:28px;text-align:center;color:#8b9bb0;font-size:12px;}
	.srow.exit .rno{color:#e2413a;font-weight:700;}
	.gapcell{width:26px;display:flex;align-items:center;justify-content:center;}
	.exitbar{display:block;width:8px;height:16px;border-radius:2px;background:#27ae60;}
	.seat{position:relative;width:32px;height:30px;margin:0 3px;border-radius:7px;background:#3f9ed6;border:1px solid #2f88bd;cursor:pointer;transition:.12s;}
	.seat::after{content:"";position:absolute;left:6px;top:5px;right:6px;height:10px;border-radius:3px;background:rgba(255,255,255,.62);}
	.seat:hover{filter:brightness(1.08);}
	.seat.taken{background:#17557a;border-color:#124665;cursor:not-allowed;}
	.seat.taken::after{background:rgba(255,255,255,.22);}
	.seat.taken:hover{filter:none;}
	.seat.selected{background:#e2413a;border-color:#c22f29;}
	.seat.pre{background:#3f9ed6;border-color:#e8a33d;box-shadow:inset 0 0 0 2px #f8d98f;}
	.seat.pre::after{background:rgba(255,255,255,.62);}
	.seat.first{background:#d9a838;border-color:#bf8f22;box-shadow:inset 0 0 0 2px #f7e6bb;}
	.seat.biz{background:#8a70e8;border-color:#7259d6;box-shadow:inset 0 0 0 2px #cbbdf8;}
	.seat.exit{border-color:#27ae60;box-shadow:inset 0 0 0 2px #a8e6bf;}
	.seat.selected{background:#e2413a;border-color:#c22f29;box-shadow:none;}
	.sec-label{text-align:center;font-size:12px;color:#8b9bb0;letter-spacing:2px;margin:10px 0 6px;position:relative;}
	.sec-label:before,.sec-label:after{content:"";position:absolute;top:50%;width:calc(50% - 60px);height:1px;background:#e3e9f2;}
	.sec-label:before{left:0;} .sec-label:after{right:0;}
	.door{position:absolute;top:50%;transform:translateY(-50%);width:30px;text-align:center;font-size:10px;font-weight:700;color:#27ae60;letter-spacing:1px;}
	.door.l{left:-2px;} .door.r{right:-2px;}
	.facility{display:flex;justify-content:center;gap:26px;color:#9aa7bd;font-size:12px;margin:6px 0;}
	.cabin-sections{text-align:center;font-size:11px;color:#8b9bb0;letter-spacing:1px;margin:0 0 4px;}
	.cockpit-space{height:56px;}
	.seat.na{background:#c3ced6;border-color:#b3bfc8;cursor:not-allowed;}
	.row-nav{flex:0 0 44px;display:flex;flex-direction:column;justify-content:center;gap:14px;height:272px;}
	.row-nav a{display:block;text-align:center;color:#6a7c92;font-size:12px;text-decoration:none;background:#eef3fa;
		border:1px solid #dde6f2;border-radius:10px;padding:10px 0;line-height:1.5;}
	.row-nav a:hover{background:#e2ebf8;color:#2f88bd;text-decoration:none;}
	.row-nav a.off{opacity:.35;pointer-events:none;}
	.seat-legend{display:flex;justify-content:center;align-items:center;gap:16px;margin:14px 0 0;font-size:12px;color:#7b8a9c;flex-wrap:wrap;}
	.seat-legend i{display:inline-block;width:18px;height:16px;border-radius:4px;background:#3f9ed6;border:1px solid #2f88bd;margin-right:6px;vertical-align:-3px;}
	.seat-legend i.taken{background:#17557a;border-color:#124665;}
	.seat-legend i.selected{background:#e2413a;border-color:#c22f29;}
	.seat-legend i.na{background:#c3ced6;border-color:#b3bfc8;}
	.seat-legend i.pre{background:#3f9ed6;border-color:#e8a33d;box-shadow:inset 0 0 0 2px #f8d98f;}
	.seat-legend i.first{background:#d9a838;border-color:#bf8f22;box-shadow:inset 0 0 0 2px #f7e6bb;}
	.seat-legend i.biz{background:#8a70e8;border-color:#7259d6;box-shadow:inset 0 0 0 2px #cbbdf8;}
	.seat-legend i.exit{background:#3f9ed6;border-color:#27ae60;box-shadow:inset 0 0 0 2px #a8e6bf;}
</style>
</head>
<body>
	<div class="brand-bar">
		<div class="container" style="display:flex;justify-content:space-between;align-items:center;">
			<div class="brand"><img src="${ctx}/default/images/logo-mark.png" alt="小汪航空" style="height:36px;width:auto;margin-right:10px;border-radius:6px;background:#fff;padding:3px 8px;">小汪航空</div>
			<div class="right">
				<c:choose>
					<c:when test="${not empty sessionScope.user}">
						<c:choose><c:when test="${not empty sessionScope.user.avatar}"><img class="avatar" src="data:image/jpeg;base64,${sessionScope.user.avatar}" alt="头像" style="object-fit:cover;"></c:when><c:otherwise><span class="avatar">人</span></c:otherwise></c:choose>
						<span>${sessionScope.user.username}</span>
						<a class="link" href="${ctx}/account">个人中心</a>
						<a class="link" href="${ctx}/logout">退出</a>
					</c:when>
					<c:otherwise>
						<a class="btn-portal" href="${ctx}/login.jsp">登录 / 注册</a>
					</c:otherwise>
				</c:choose>
			</div>
		</div>
	</div>
	<nav class="main-nav">
		<div class="container">
			<ul>
				<li><a href="${ctx}/flights">首页</a></li>
				<li class="has-dropdown">
					<a href="${ctx}/flights">航班预订</a>
					<div class="dropdown-menu">
						<a href="${ctx}/search.jsp">搜索机票</a>
						<a href="${ctx}/special.jsp">特惠机票</a>
						<a href="${ctx}/faq.jsp">常见问题</a>
						
					</div>
				</li>
				<li class="has-dropdown active">
					<a href="${ctx}/services.jsp">服务办理</a>
					<div class="dropdown-menu mega">
						<div class="drop-col">
							<h6>查询与申报</h6>
							<a href="${ctx}/service.jsp?code=timetable">航班时刻表</a>
							<a href="${ctx}/service.jsp?code=status">航班动态查询</a>
							<a href="${ctx}/service.jsp?code=baggage">行李损坏及丢失申报</a>
						</div>
						<div class="drop-col">
							<h6>客票服务</h6>
							<a href="${ctx}/service.jsp?code=change">客票变更</a>
						</div>
						<div class="drop-col">
							<h6>产品服务</h6>
							<a href="${ctx}/service.jsp?code=seat">预选座位</a>
							<a href="${ctx}/service.jsp?code=travel">出行服务</a>
							<a href="${ctx}/service.jsp?code=consign">行李托运</a>
							<a href="${ctx}/service.jsp?code=lounge">休息室预定</a>
						</div>
						<div class="drop-col">
							<h6>办理乘机</h6>
							<a href="${ctx}/service.jsp?code=checkin">办理值机</a>
							<a href="${ctx}/service.jsp?code=boarding">补打登机牌</a>
						</div>
					</div>
				</li>
				<li class="has-dropdown">
					<a href="${ctx}/myorders">我的订单</a>
					<div class="dropdown-menu">
						<a href="${ctx}/myorders?tab=ticket">机票订单</a>
						<a href="${ctx}/myorders?tab=seat">选座订单</a>
						<a href="${ctx}/myorders?tab=travel">出行服务订单</a>
					</div>
				</li>
				<li><a href="${ctx}/about">系统简介</a></li>
			</ul>
		</div>
	</nav>

	<div class="container wrap">
		<div class="crumb"><a href="${ctx}/services.jsp">服务办理</a> › ${pageTitle}</div>
		<div class="row">
			<div class="col-md-3">
				<div class="side-col">
					<div class="svc-group ${code=='timetable'||code=='status'||code=='baggage'?'open':''}">
						<div class="svc-group-title"><i class="fa fa-search gicon"></i>查询与申报<i class="fa fa-chevron-down arrow"></i></div>
						<div class="svc-group-body">
							<a href="${ctx}/service.jsp?code=timetable" class="${code=='timetable'?'cur':''}">航班时刻表</a>
							<a href="${ctx}/service.jsp?code=status" class="${code=='status'?'cur':''}">航班动态查询</a>
							<a href="${ctx}/service.jsp?code=baggage" class="${code=='baggage'?'cur':''}">行李损坏及丢失申报</a>
						</div>
					</div>
					<div class="svc-group ${code=='change'?'open':''}">
						<div class="svc-group-title"><i class="fa fa-ticket gicon"></i>客票服务<i class="fa fa-chevron-down arrow"></i></div>
						<div class="svc-group-body">
							<a href="${ctx}/service.jsp?code=change" class="${code=='change'?'cur':''}">客票变更</a>
						</div>
					</div>
					<div class="svc-group ${code=='seat'||code=='travel'||code=='consign'||code=='lounge'?'open':''}">
						<div class="svc-group-title"><i class="fa fa-gift gicon"></i>产品服务<i class="fa fa-chevron-down arrow"></i></div>
						<div class="svc-group-body">
							<a href="${ctx}/service.jsp?code=seat" class="${code=='seat'?'cur':''}">预选座位</a>
							<a href="${ctx}/service.jsp?code=travel" class="${code=='travel'?'cur':''}">出行服务</a>
							<a href="${ctx}/service.jsp?code=consign" class="${code=='consign'?'cur':''}">行李托运</a>
							<a href="${ctx}/service.jsp?code=lounge" class="${code=='lounge'?'cur':''}">休息室预定</a>
						</div>
					</div>
					<div class="svc-group ${code=='checkin'||code=='boarding'?'open':''}">
						<div class="svc-group-title"><i class="fa fa-plane gicon"></i>办理乘机<i class="fa fa-chevron-down arrow"></i></div>
						<div class="svc-group-body">
							<a href="${ctx}/service.jsp?code=checkin" class="${code=='checkin'?'cur':''}">办理值机</a>
							<a href="${ctx}/service.jsp?code=boarding" class="${code=='boarding'?'cur':''}">补打登机牌</a>
						</div>
					</div>
				</div>
			</div>
			<div class="col-md-9">
				<div class="panel-card">

					<c:choose>
						<%-- 航班时刻表 --%>
						<c:when test="${code=='timetable'}">
							<h3>航班时刻表</h3>
							<p class="desc">以下为小汪航空当前开行的全部航班计划时刻。</p>
							<table class="table table-striped table-bordered">
								<thead><tr><th>航班号</th><th>航线</th><th>起飞时刻</th><th>到达时刻</th><th>出发机场</th><th>到达机场</th><th>状态</th></tr></thead>
								<tbody>
								<c:forEach items="${allFlights}" var="f">
									<tr>
										<td>${f.flightNumber}</td>
										<td>${f.startCity} → ${f.endCity}</td>
										<td>${f.startTime}</td>
										<td>${f.endTime}</td>
										<td>${f.startAir}</td>
										<td>${f.endAir}</td>
										<td><c:if test="${f.delay=='延误'}"><span class="badge-delay">延误</span></c:if><c:if test="${f.delay!='延误'}"><span class="badge-ok">正常</span></c:if></td>
									</tr>
								</c:forEach>
								</tbody>
							</table>
						</c:when>

						<%-- 航班动态 --%>
						<c:when test="${code=='status'}">
							<h3>航班动态查询</h3>
							<p class="desc">输入航班号或出发 / 到达城市，查询航班实时状态。</p>
							<form class="row" method="get" action="${ctx}/service.jsp" style="margin-bottom:20px;">
								<input type="hidden" name="code" value="status">
								<div class="col-md-3 form-group"><input class="form-control" name="flightNo" placeholder="航班号，如 CA1801" value="${param.flightNo}"></div>
								<div class="col-md-3 form-group"><input class="form-control" name="startCity" placeholder="出发城市" value="${param.startCity}"></div>
								<div class="col-md-3 form-group"><input class="form-control" name="endCity" placeholder="到达城市" value="${param.endCity}"></div>
								<div class="col-md-3 form-group"><button class="btn-purple form-control" type="submit">查询</button></div>
							</form>
							<c:if test="${empty statusFlights}">
								<div class="empty">未查询到符合条件的航班</div>
							</c:if>
							<c:if test="${not empty statusFlights}">
								<table class="table table-striped table-bordered">
									<thead><tr><th>航班号</th><th>航线</th><th>计划起飞</th><th>计划到达</th><th>当前状态</th></tr></thead>
									<tbody>
									<c:forEach items="${statusFlights}" var="f">
										<tr>
											<td>${f.flightNumber}</td>
											<td>${f.startCity} → ${f.endCity}</td>
											<td>${f.startTime}</td>
											<td>${f.endTime}</td>
											<td><c:if test="${f.delay=='延误'}"><span class="badge-delay">延误</span></c:if><c:if test="${f.delay!='延误'}"><span class="badge-ok">正常</span></c:if></td>
										</tr>
									</c:forEach>
									</tbody>
								</table>
							</c:if>
						</c:when>

						<%-- 行李损坏及丢失申报 --%>
						<c:when test="${code=='baggage'}">
							<h3>行李损坏及丢失申报</h3>
							<p class="desc">如托运行李未按时到达或出现破损，请登记行李信息，地面服务人员将为您跟进处理。</p><c:if test="${empty sessionScope.user}"><div class="empty">请先 <a href="${ctx}/login.jsp">登录</a> 后提交行李申报</div></c:if><div class="price-note"><b>处理时效：</b>受理后 <b>24 小时内</b> 由行李查询岗联系您；国内航线行李丢失按每公斤 <b>¥100</b> 赔付上限核算，随身物品不在赔付范围。</div><c:if test="${not empty sessionScope.user}"><p style="margin:0 0 14px;"><a href="${ctx}/mybaggage">已提交过？查看我的申报记录 →</a></p></c:if>
							<form id="baggageForm" method="post" action="${ctx}/serviceOrder"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}"><input type="hidden" name="type" value="baggage"><input type="hidden" name="title" value="行李损坏及丢失申报"><input type="hidden" name="detail" id="baggageDetail" value="">
								<div class="row">
									<div class="col-md-6 form-group"><label class="text-muted" style="font-size:13px;">订单号 / 航班号</label>
									<div class="flight-picker"><div class="flight-combo"><input class="form-control flight-input" name="flightNo" placeholder="如 CA1801" autocomplete="off"><span class="flight-caret"><i class="fa fa-chevron-down"></i></span><div class="flight-list"><c:forEach var="o" items="${myOrders}"><div class="flight-item" data-no="${o.flightNumber}">${o.flightNumber}　${o.startCity} → ${o.endCity}（${o.passengerName}）</div></c:forEach><c:if test="${empty myOrders}"><div class="flight-none">暂无已订机票，可手动输入航班号</div></c:if></div></div></div>
								</div>
									<div class="col-md-6 form-group"><label class="text-muted" style="font-size:13px;">行李牌号（选填）</label><input class="form-control" name="bagNo" id="bagNo" placeholder="小票 / 行李牌条码下方的编号，找不到可留空"><p style="color:#8a97a8;font-size:12px;margin:4px 0 0;">找不到小票也没关系，地面行李查询岗会电话与您核对。</p></div>
									<div class="col-md-6 form-group"><label class="text-muted" style="font-size:13px;">姓名</label><input class="form-control" name="bagName" id="bagName" placeholder="乘机人姓名"></div>
									<div class="col-md-6 form-group"><label class="text-muted" style="font-size:13px;">联系电话</label><input class="form-control" name="contactPhone" id="bagPhone" placeholder="手机号码"></div>
									<div class="col-md-12 form-group"><label class="text-muted" style="font-size:13px;">情况描述</label><textarea class="form-control" id="bagDesc" rows="3" placeholder="行李丢失 / 延误 / 破损情况描述"></textarea></div>
								</div>
								<button class="btn-purple" type="submit">提交申报</button>
							</form>
						</c:when>

						<%-- 客票变更 --%>
						<c:when test="${code=='change'}">
							<h3>客票变更</h3>
							<p class="desc">选择需要变更的订单，可修改出行日期或舱位；变更规则以票面为准。</p>
							<c:if test="${empty sessionScope.user}">
								<div class="empty">请先 <a href="${ctx}/login.jsp">登录</a> 后办理客票变更</div>
							</c:if>
							<c:if test="${not empty sessionScope.user}">
								<c:if test="${empty myOrders}">
									<div class="empty">暂无订单，无可变更的客票</div>
								</c:if>
								<c:forEach items="${myOrders}" var="o">
									<div class="lounge-card">
										<h5>${o.flightNumber}　${o.startCity} → ${o.endCity}　${o.grade}　¥${o.price}</h5>
										<p>订单号 ${o.orderNo}　乘机人 ${o.passengerName}　下单时间 ${o.orderDate}　状态 ${o.status}</p>
										<form class="row" style="margin-top:12px;" onsubmit="return fakeSubmit('变更申请已提交，等待客服确认');">
											<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">变更后日期</label><input type="date" class="form-control" name="newDate" min="${today}"></div>
											<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">变更后舱位</label>
												<select class="form-control" name="newGrade">
													<option ${o.grade=='经济舱'?'selected':''}>经济舱</option>
													<option ${o.grade=='商务舱'?'selected':''}>商务舱</option>
													<option ${o.grade=='头等舱'?'selected':''}>头等舱</option>
												</select>
											</div>
											<div class="col-md-4 form-group" style="align-self:flex-end;"><button class="btn-purple" type="submit">申请变更</button></div>
										</form>
									</div>
								</c:forEach>
							</c:if>
						</c:when>

						<%-- 预选座位 --%>
						<c:when test="${code=='seat'}">
							<h3>预选座位</h3>
							<p class="desc">座位图按所选航班的真实舱位构成生成：<b>金色为头等舱（2-2 布局）</b>、紫色为商务舱（2-2）、蓝色为经济舱（3-3），绿色描边为紧急出口排（大空间），深色为已被旅客预选的座位。不同航班的头等/商务/经济座位数不同，换航班座位图会跟着变。</p>
							<div class="price-note">
								<b>选座费用：</b>头等舱 <span class="price-paid">¥120/座</span>；商务舱 <span class="price-paid">¥80/座</span>；紧急出口排（经济舱首排，大空间）<span class="price-paid">¥30/座</span>；经济舱其余座位 <span class="price-free">免费</span>。
							</div>
							<c:if test="${empty sessionScope.user}">
								<div class="empty">请先 <a href="${ctx}/login.jsp">登录</a> 后办理预选座位</div>
							</c:if>
							<c:if test="${not empty sessionScope.user}">
								<div class="seat-wrap">
<div class="mini">
<svg viewBox="0 0 140 280" preserveAspectRatio="xMidYMid meet">
<path class="fuse" d="M70 2 C80 6 88 16 90 30 L90 246 C90 262 82 270 70 278 C58 270 50 262 50 246 L50 30 C52 16 60 6 70 2 Z"/>
<path class="wing" d="M51 128 L1 186 L1 206 L51 172 Z"/>
<path class="wing" d="M89 128 L139 186 L139 206 L89 172 Z"/>
<path class="wing" d="M51 232 L18 254 L18 264 L51 254 Z"/>
<path class="wing" d="M89 232 L122 254 L122 264 L89 254 Z"/>
<path class="wing2" d="M70 226 L76 258 L70 268 L64 258 Z"/>
<rect class="exitdoor" x="44" y="121" width="6" height="20" rx="2"/>
<rect class="exitdoor" x="90" y="121" width="6" height="20" rx="2"/>
</svg>
<div id="miniSeats"></div>
<div class="mini-window" id="miniWindow"></div>
</div>
<div class="seat-area">
<div class="cabin-sections" id="cabinSections">按所选航班生成舱位布局</div>
<div class="cockpit-space"></div>
<div class="facility"><span>🍽 厨房</span><span>🚪 舱门</span></div>
<div class="seat-cols"><span>A</span><span>B</span><span>C</span><span class="gap"></span><span>H</span><span>J</span><span>K</span></div>
<div id="seatRows"></div>
									</div><div class="row-nav"><a href="javascript:;" id="prevRows">▲<br>前排</a><a href="javascript:;" id="nextRows">▼<br>后排</a></div>
								</div>
								<div class="seat-legend">
									<span><i class="first"></i>头等舱 ¥120</span><span><i class="biz"></i>商务舱 ¥80</span><span><i></i>经济舱</span><span><i class="exit"></i>紧急出口 ¥30</span><span><i class="taken"></i>已被预选</span><span><i class="selected"></i>选中</span><span><i class="na"></i>该舱位无此座</span>
								</div>
								<form method="post" action="${ctx}/serviceOrder" id="seatForm" style="margin-top:16px;"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
									<input type="hidden" name="type" value="seat">
									<input type="hidden" name="title" value="预选座位">
									<input type="hidden" name="detail" id="seatNo" value="">
									<div class="row">
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">航班号</label>
										<div class="flight-picker"><div class="flight-combo"><input class="form-control flight-input" name="flightNo" placeholder="如 CA1801" autocomplete="off"><span class="flight-caret"><i class="fa fa-chevron-down"></i></span><div class="flight-list"><c:forEach var="o" items="${myOrders}"><div class="flight-item" data-no="${o.flightNumber}">${o.flightNumber}　${o.startCity} → ${o.endCity}（${o.passengerName}）</div></c:forEach><c:if test="${empty myOrders}"><div class="flight-none">暂无已订机票，可手动输入航班号</div></c:if></div></div></div>
									</div>
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">联系电话</label><input class="form-control" name="contactPhone" placeholder="手机号码"></div>
									</div>
									<p style="color:#888;font-size:13px;">已选座位：<span id="pickedSeat" style="color:#6c5ce7;font-weight:600;">未选择</span>　<span id="pickedPrice" style="font-weight:600;"></span></p>
									<button class="btn-purple" type="submit">确认选座</button>
								</form>
							</c:if>
						</c:when>

						<%-- 出行服务 --%>
						<c:when test="${code=='travel'}">
							<h3>出行服务</h3>
							<p class="desc">为特殊旅客、特殊餐食与接送机提供预约支持。</p>
								<div class="price-note">
									<b>费用说明：</b>特殊餐食、轮椅、无人陪伴等帮扶服务 <span class="price-free">免费</span>；机场接送专车 <span class="price-paid">¥80/次起</span>，按车程与车型计价，不含在机票内。
								</div>
							<div class="row">
								<div class="col-md-3 lounge-card"><h5>特殊餐食<span class="price-tag price-free">免费</span></h5><p>儿童餐、素食、清真餐等特殊餐食预约</p></div>
								<div class="col-md-3 lounge-card"><h5>轮椅服务<span class="price-tag price-free">免费</span></h5><p>行动不便旅客地面轮椅与登机协助</p></div>
								<div class="col-md-3 lounge-card"><h5>无人陪伴<span class="price-tag price-free">免费</span></h5><p>无人陪伴儿童 / 老人出行陪护申请</p></div>
									<div class="col-md-3 lounge-card"><h5>接送机专车<span class="price-tag price-paid">¥80/次起</span></h5><p>机场往返市区专车预约，单独下单付费</p></div>
							</div>
							<c:if test="${empty sessionScope.user}">
								<div class="empty">请先 <a href="${ctx}/login.jsp">登录</a> 后提交出行服务申请</div>
							</c:if>
							<c:if test="${not empty sessionScope.user}">
								<form method="post" action="${ctx}/serviceOrder"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
									<input type="hidden" name="type" value="travel">
									<input type="hidden" name="detail" value="出行服务申请">
									<div class="row">
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">服务类型</label>
											<select class="form-control" name="title"><option>特殊餐食（免费）</option><option>轮椅服务（免费）</option><option>无人陪伴儿童（免费）</option><option>接送机专车（¥80/次起）</option></select>
										</div>
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">航班号</label>
										<div class="flight-picker"><div class="flight-combo"><input class="form-control flight-input" name="flightNo" placeholder="如 CA1801" autocomplete="off"><span class="flight-caret"><i class="fa fa-chevron-down"></i></span><div class="flight-list"><c:forEach var="o" items="${myOrders}"><div class="flight-item" data-no="${o.flightNumber}">${o.flightNumber}　${o.startCity} → ${o.endCity}（${o.passengerName}）</div></c:forEach><c:if test="${empty myOrders}"><div class="flight-none">暂无已订机票，可手动输入航班号</div></c:if></div></div></div>
									</div>
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">联系电话</label><input class="form-control" name="contactPhone" placeholder="手机号码"></div>
									</div>
									<button class="btn-purple" type="submit">提交申请</button>
								</form>
							</c:if>
						</c:when>

						<%-- 行李托运 --%>
						<c:when test="${code=='consign'}">
							<h3>行李托运</h3>
							<p class="desc">在线登记托运行李，免费额度内免费托运，超出部分按逾重行李收费。</p>
							<div class="price-note">
								<b>免费托运额度：</b>经济舱 <b>20kg</b>　商务舱 <b>30kg</b>　头等舱 <b>40kg</b>；超出免费额度部分按 <span class="price-paid">票价的 1.5% / 公斤</span> 收费，单件行李不得超过 32kg。
							</div>

							<div class="ai-bag">
								<h5><i class="fa fa-camera"></i> 第一步：拍照数行李（YOLO）</h5>
								<p class="hint">拍一张行李照片，自动数出件数和类型，<b>并直接更新下面的行李额预检</b>——你看到的是要补多少钱，而不是"检测到 2 个行李箱"。</p>
								<div class="row">
									<div class="col-md-6">
										<input type="file" id="bagFile" accept="image/*" class="form-control">
									</div>
									<div class="col-md-6">
										<button type="button" class="btn-purple" id="bagGo">开始识别</button>
									</div>
								</div>
								<div id="bagOut" style="display:none;margin-top:16px;">
									<img id="bagImg" alt="识别结果">
									<div id="bagInfo"></div>
								</div>
							</div>
							<c:if test="${empty sessionScope.user}">
								<div class="empty">请先 <a href="${ctx}/login.jsp">登录</a> 后办理行李托运</div>
							</c:if>
							<c:if test="${not empty sessionScope.user}">
								<form method="post" action="${ctx}/serviceOrder" id="consignForm"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
									<input type="hidden" name="type" value="travel">
									<input type="hidden" name="title" value="行李托运">
									<input type="hidden" name="detail" id="consignDetail" value="">
									<div class="row">
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">航班号</label>
										<div class="flight-picker"><div class="flight-combo"><input class="form-control flight-input" name="flightNo" placeholder="如 CA1801" autocomplete="off"><span class="flight-caret"><i class="fa fa-chevron-down"></i></span><div class="flight-list"><c:forEach var="o" items="${myOrders}"><div class="flight-item" data-no="${o.flightNumber}" data-price="${o.price}" data-grade="${o.grade}" data-name="${o.passengerName}">${o.flightNumber}　${o.startCity} → ${o.endCity}（${o.passengerName}）</div></c:forEach><c:if test="${empty myOrders}"><div class="flight-none">暂无已订机票，可手动输入航班号</div></c:if></div></div></div>
									</div>
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">乘机人姓名</label><input class="form-control" id="consignName" placeholder="与机票一致的姓名" required></div>
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">舱位</label>
											<select class="form-control" id="consignGrade"><option value="20">经济舱（免费 20kg）</option><option value="30">商务舱（免费 30kg）</option><option value="40">头等舱（免费 40kg）</option></select>
										</div>
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">行李件数</label><input type="number" class="form-control" id="consignCount" min="1" max="10" value="1" required></div>
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">总重量（kg，按行李秤填）</label><input type="number" class="form-control" id="consignWeight" min="1" max="100" value="20" required></div>
										<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">联系电话</label><input class="form-control" name="contactPhone" placeholder="手机号码" required></div>
									</div>

									<div id="bagCheck" class="bag-check">
										<div class="bc-head">
											<span class="bc-title">行李额预检 · 预估费用</span>
											<span class="bc-sub">件数来自照片识别或手填，重量按行李秤读数</span>
										</div>
										<div class="bc-grid">
											<div><span>舱位 / 免费额度</span><b id="bcQuota">经济舱 20kg</b></div>
											<div><span>件数 / 总重</span><b id="bcAmount">1 件 / 20kg</b></div>
											<div><span>单件均重</span><b id="bcPiece">20kg</b></div>
											<div><span>逾重</span><b id="bcOver">0kg</b></div>
										</div>
										<div class="bc-total">
											<span>预计补交</span>
											<em id="bcFee">¥0</em>
											<i id="bcFormula">免费额度内，不用补钱</i>
										</div>
										<div class="bc-note">
											<b>能力边界：</b>照片只能识别<b>件数和类型</b>（行李箱 / 背包 / 手提包），给不出<b>重量、尺寸、材质</b>；
											逾重费由规则引擎按「票价 × 1.5% / 公斤」算，重量以行李秤为准。
											三边和超 158cm、单件超 32kg 的需到柜台复核。
										</div>
									</div>
									<button class="btn-purple" type="submit">提交托运登记</button>
								</form>
							</c:if>
						</c:when>

						<%-- 休息室预定 --%>
						<c:when test="${code=='lounge'}">
							<h3>休息室预定</h3>
							<p class="desc">预订机场贵宾休息室，享受安静候机空间与茶饮服务。</p>
							<div class="price-note">
								<b>费用说明：</b>普通经济舱机票 <span class="price-paid">不含休息室</span>，需单独购票进入；持头等舱 / 商务舱机票及对应会员可 <span class="price-free">免费</span> 进入。
							</div>
							<div class="row">
								<div class="col-md-6 lounge-card"><h5>头等舱休息室（T2 出发层）<span class="price-tag price-paid">¥158/人</span></h5><p>茶饮、点心、独立候机区、充电工位；头等舱机票免费</p></div>
								<div class="col-md-6 lounge-card"><h5>商务舱休息室（T1 出发层）<span class="price-tag price-paid">¥128/人</span></h5><p>沙发休息区、报刊杂志、宽带上网；商务舱机票免费</p></div>
							</div>
							<form method="post" action="${ctx}/serviceOrder" id="loungeForm"><input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
								<input type="hidden" name="type" value="lounge">
								<input type="hidden" name="detail" id="loungeDetail" value="">
								<div class="row">
									<div class="col-md-3 form-group"><label class="text-muted" style="font-size:13px;">休息室</label>
										<select class="form-control" id="loungeSel"><option>头等舱休息室（T2）¥158/人</option><option>商务舱休息室（T1）¥128/人</option></select>
									</div>
									<div class="col-md-2 form-group"><label class="text-muted" style="font-size:13px;">人数</label>
										<select class="form-control" id="loungePax"><option>1</option><option>2</option><option>3</option><option>4</option><option>5</option></select>
									</div>
									<div class="col-md-4 form-group"><label class="text-muted" style="font-size:13px;">航班号</label>
									<div class="flight-picker"><div class="flight-combo"><input class="form-control flight-input" name="flightNo" placeholder="如 CA1801" autocomplete="off"><span class="flight-caret"><i class="fa fa-chevron-down"></i></span><div class="flight-list"><c:forEach var="o" items="${myOrders}"><div class="flight-item" data-no="${o.flightNumber}">${o.flightNumber}　${o.startCity} → ${o.endCity}（${o.passengerName}）</div></c:forEach><c:if test="${empty myOrders}"><div class="flight-none">暂无已订机票，可手动输入航班号</div></c:if></div></div></div>
								</div>
									<div class="col-md-3 form-group"><label class="text-muted" style="font-size:13px;">联系人电话</label><input class="form-control" name="contactPhone" placeholder="手机号码"></div>
								</div>
								<button class="btn-purple" type="submit">提交预定</button>
							</form>
						</c:when>

						<%-- 办理值机 --%>
						<c:when test="${code=='checkin'}">
							<h3>办理值机</h3>
							<p class="desc">选择订单完成网上值机，领取电子登机牌。</p>
							<c:if test="${empty sessionScope.user}">
								<div class="empty">请先 <a href="${ctx}/login.jsp">登录</a> 后办理值机</div>
							</c:if>
							<c:if test="${not empty sessionScope.user}">
								<c:if test="${empty myOrders}">
									<div class="empty">暂无订单，无法办理值机</div>
								</c:if>
								<c:forEach items="${myOrders}" var="o">
									<div class="lounge-card">
										<h5>${o.flightNumber}　${o.startCity} → ${o.endCity}　${o.grade}</h5>
										<p>订单号 ${o.orderNo}　乘机人 ${o.passengerName}　状态 ${o.status}</p>
										<button class="btn-purple" style="margin-top:10px;" onclick="return fakeSubmit('值机成功，登机牌已生成');">办理值机</button>
									</div>
								</c:forEach>
							</c:if>
						</c:when>

						<%-- 补打登机牌 --%>
						<c:when test="${code=='boarding'}">
							<h3>补打登机牌</h3>
							<p class="desc">输入订单号，查询并补打电子登机牌。</p>
							<form class="row" method="get" action="${ctx}/service.jsp" style="margin-bottom:10px;">
								<input type="hidden" name="code" value="boarding">
								<div class="col-md-8 form-group"><input class="form-control" name="orderNo" placeholder="请输入订单号" value="${param.orderNo}"></div>
								<div class="col-md-4 form-group"><button class="btn-purple form-control" type="submit">查询补打</button></div>
							</form>
							<c:if test="${boardingOrder != null}">
								<div class="pass">
									<div class="pass-no">${boardingOrder.orderNo}</div>
									<hr>
									<div class="row">
										<div class="col-md-4"><div class="text-muted" style="font-size:12px;">航班号</div><strong>${boardingOrder.flightNumber}</strong></div>
										<div class="col-md-4"><div class="text-muted" style="font-size:12px;">航线</div><strong>${boardingOrder.startCity} → ${boardingOrder.endCity}</strong></div>
										<div class="col-md-4"><div class="text-muted" style="font-size:12px;">舱位</div><strong>${boardingOrder.grade}</strong></div>
										<div class="col-md-4" style="margin-top:12px;"><div class="text-muted" style="font-size:12px;">乘机人</div><strong>${boardingOrder.passengerName}</strong></div>
										<div class="col-md-4" style="margin-top:12px;"><div class="text-muted" style="font-size:12px;">票价</div><strong>¥${boardingOrder.price}</strong></div>
										<div class="col-md-4" style="margin-top:12px;"><div class="text-muted" style="font-size:12px;">座位号</div><strong>--A</strong></div>
									</div>
									<button class="btn-purple" style="margin-top:18px;" onclick="window.print()">打印登机牌</button>
								</div>
							</c:if>
							<c:if test="${not empty param.orderNo && boardingOrder == null}">
								<div class="empty">未查询到该订单，请核对订单号后重试</div>
							</c:if>
						</c:when>
					</c:choose>

				</div>
			</div>
		</div>
	</div>

<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script src="${ctx}/default/js/bootstrap.min.js"></script>
<script>
	function fakeSubmit(msg){ alert(msg); return false; }
	$(function(){
		// 航班号选择组件：下拉选已订机票，或手动输入并校验是否属于我的订单
		var MY_FLIGHTS=[<c:forEach var="o" items="${myOrders}">"${o.flightNumber}",</c:forEach>];
		var MY_ORDERNOS=[<c:forEach var="o" items="${myOrders}">"${o.orderNo}",</c:forEach>];
		// 侧边栏分组折叠
		$(".svc-group-title").click(function(){
			var $g=$(this).parent();
			$g.toggleClass("open");
			$g.find(".svc-group-body").slideToggle(180);
		});
		// 航班号输入框：可直接输入，右侧箭头展开已订机票列表
		$(document).on("click",".flight-caret",function(e){
			e.stopPropagation();
			var $list=$(this).siblings(".flight-list");
			$(".flight-list").not($list).removeClass("open");
			$list.toggleClass("open");
		});
		$(document).on("click",".flight-item",function(){
			var $p=$(this).closest(".flight-picker");
			$p.find(".flight-input").val($(this).data("no"));
			$p.find(".flight-list").removeClass("open");
			// 行李托运：选航班后自动带出舱位、票价、乘机人，预检直接按真实票价算
			if($p.closest("#consignForm").length){
				var price=parseFloat($(this).data("price"));
				if(price>0){ CONSIGN_FARE=price; CONSIGN_FARE_SRC="你的票面价"; }
				var g=String($(this).data("grade")||"");
				$("#consignGrade").val(g.indexOf("头等")>=0?"40":(g.indexOf("商务")>=0?"30":"20"));
				var nm=$(this).data("name");
				if(nm && !$.trim($("#consignName").val())) $("#consignName").val(nm);
				calcConsign();
			}
		});
		$(document).on("click",".flight-input,.flight-list",function(e){ e.stopPropagation(); });
		$(document).click(function(){ $(".flight-list").removeClass("open"); });
		function checkFlight($form){
			var $p=$form.find(".flight-picker");
			if(!$p.length) return true;
			var v=($p.find(".flight-input").val()||"").trim().toUpperCase();
			$p.find(".flight-input").val(v);
			if(!v){ alert("请输入航班号，或点击输入框右侧箭头选择已订机票"); return false; }
			if(MY_FLIGHTS.indexOf(v)<0 && MY_ORDERNOS.indexOf(v)<0){
				alert("您预订的机票中没有「"+v+"」这趟航班，请核对后重新选择或输入");
				return false;
			}
			return true;
		}
		$("form[action$='/serviceOrder']").not("#seatForm,#consignForm").submit(function(){ return checkFlight($(this)); });
		$("#baggageForm").submit(function(){
			if(!checkFlight($(this))) return false;
			var bagNo=($("#bagNo").val()||"").trim();
			var name=($("#bagName").val()||"").trim();
			var phone=($("#bagPhone").val()||"").trim();
			var desc=($("#bagDesc").val()||"").trim();
			if(!name){ alert("请填写乘机人姓名"); $("#bagName").focus(); return false; }
			if(!desc){ alert("请描述行李丢失 / 延误 / 破损的具体情况"); $("#bagDesc").focus(); return false; }
			$("#baggageDetail").val("行李牌号："+(bagNo||"未填，待电话核对")+"；乘机人："+name+"；手机："+(phone||"未填")+"；情况："+desc);
			return true;
		});
		$("#loungeForm").submit(function(){
			if(!checkFlight($(this))) return false;
			var lounge=$("#loungeSel").val();
			var pax=$("#loungePax").val();
			$("#loungeDetail").val("休息室："+lounge+"；人数："+pax+" 人；");
			return true;
		});

		// ---------- 座位图：按所选航班的真实舱位构成生成（头等 / 商务 / 经济） ----------
		var CABINS = ${cabinJson};
		var TAKEN = ${takenJson};
		var PAGE = 10, SEAT_TOP = 19, SEAT_H = 74;          // 座位区在小飞机上的纵向范围（%）
		var COLS = ["A", "B", "C", null, "H", "J", "K"];    // null = 过道
		var seatState = { total: 0, startRow: 1, fno: "" };

		// 已占座位：直接读服务单里已经被预选过的座位（选座订单 detail 中的 23A 这类编号），不造数据
		function seatTaken(fno, code) {
			var arr = TAKEN[fno] || [];
			return arr.indexOf(code) >= 0;
		}

		// 把 count 个座位按每排 letters.length 个切开
		function chunkSeats(count, letters) {
			var out = [], row = [];
			for (var i = 0; i < count; i++) {
				row.push(letters[i % letters.length]);
				if (row.length === letters.length) { out.push(row); row = []; }
			}
			if (row.length) out.push(row);
			return out;
		}

		// 生成整机布局：头等 2-2（A C ｜ H K）、商务 2-2、经济 3-3，经济舱首排当紧急出口
		function buildPlan(fno) {
			var c = CABINS[fno];
			var first = c ? c.first : 0, biz = c ? c.biz : 0, eco = c ? c.eco : 0;
			var known = !!(c && first + biz + eco > 0);
			if (!known) { first = 12; biz = 24; eco = 132; }     // 查不到航班时用 168 座窄体默认布局
			var rows = [], no = 1;
			function push(list, cabin, price, cls) {
				list.forEach(function (letters) {
					rows.push({ no: no++, letters: letters, cabin: cabin, price: price, cls: cls });
				});
			}
			push(chunkSeats(first, ["A", "C", "H", "K"]), "头等舱", 120, "first");
			push(chunkSeats(biz, ["A", "C", "H", "K"]), "商务舱", 80, "biz");
			chunkSeats(eco, ["A", "B", "C", "H", "J", "K"]).forEach(function (letters, idx) {
				var isExit = idx === 0;
				rows.push({ no: no++, letters: letters, cabin: isExit ? "经济舱·紧急出口" : "经济舱",
					price: isExit ? 30 : 0, cls: isExit ? "exit" : "" });
			});
			return { rows: rows, total: first + biz + eco, first: first, biz: biz, eco: eco, known: known };
		}

		function renderSeatMap(fno) {
			fno = (fno || "").toUpperCase();
			var plan = buildPlan(fno);
			seatState.fno = fno; seatState.total = plan.rows.length; seatState.startRow = 1;
			var html = "";
			plan.rows.forEach(function (rw) {
				html += '<div class="srow' + (rw.cls === "exit" ? " exit" : "") + '" data-row="' + rw.no + '">';
				html += '<span class="rno">' + rw.no + '</span>';
				COLS.forEach(function (letter) {
					if (letter === null) {   // 过道
						html += '<span class="gapcell">' + (rw.cls === "exit" ? '<i class="exitbar"></i>' : '') + '</span>';
						return;
					}
					if (rw.letters.indexOf(letter) < 0) {   // 该舱位本排没这个座位（比如头等舱没有 B/J）
						html += '<span class="seat na" title="' + rw.cabin + '本排没有 ' + letter + ' 座"></span>';
						return;
					}
					var code = rw.no + letter, cls = "seat";
					if (rw.cls) cls += " " + rw.cls;
					if (seatTaken(fno, code)) cls += " taken";
					html += '<span class="' + cls + '" data-seat="' + code + '" data-cabin="' + rw.cabin
						+ '" data-price="' + rw.price + '" title="' + rw.cabin + ' ' + code + '"></span>';
				});
				html += "</div>";
			});
			$("#seatRows").html(html);
			// 舱位分布文案 + 本机座位总数
			var segs = [];
			plan.rows.forEach(function (rw) {
				var last = segs[segs.length - 1];
				if (!last || last.cabin !== rw.cabin) segs.push({ cabin: rw.cabin, from: rw.no, to: rw.no });
				else last.to = rw.no;
			});
			var txt = segs.map(function (s) {
				return s.cabin + " " + s.from + (s.to > s.from ? "–" + s.to : "") + " 排";
			}).join("　·　");
			$("#cabinSections").text(txt + "　（共 " + plan.total + " 座：头等 " + plan.first
				+ " / 商务 " + plan.biz + " / 经济 " + plan.eco + "）" + (plan.known ? "" : "　※ 未查到该航班，按默认布局显示"));
			// 换航班后原来的选择作废
			$("#seatRows .seat").removeClass("selected");
			$("#seatNo").val("");
			$("#pickedSeat").text("未选择");
			$("#pickedPrice").text("");
			buildMiniSeats();
			paintSeatWindow();
		}

		$(document).on("click", "#seatRows .seat", function () {
			if ($(this).hasClass("taken") || $(this).hasClass("na")) return;
			$("#seatRows .seat").removeClass("selected");
			$(this).addClass("selected");
			$("#miniSeats .mdot").removeClass("selected");
			$("#miniSeats .mdot[data-seat='" + $(this).attr("data-seat") + "']").addClass("selected");
			var price = $(this).data("price"), priceText = price == 0 ? "免费" : "¥" + price + "/座";
			var seat = $(this).attr("data-seat"), cabin = $(this).attr("data-cabin");
			$("#pickedSeat").text(seat);
			$("#pickedPrice").text(priceText)
				.toggleClass("price-free", price == 0)
				.toggleClass("price-paid", price != 0);
			$("#seatNo").val(cabin + " " + seat + "（" + priceText + "）");
		});

		// ---- 分页 + 左侧小飞机视窗：前后排按钮翻页，也可以直接拖红框 ----
		var dragging = false;
		var $mini = $(".mini"), $win = $("#miniWindow");
		function maxStart() { return Math.max(1, seatState.total - PAGE + 1); }
		function paintSeatWindow() {
			var s = seatState.startRow, t = Math.max(1, seatState.total);
			$("#seatRows .srow").each(function () {
				var r = parseInt($(this).attr("data-row"), 10);
				$(this).css("display", (r >= s && r < s + PAGE) ? "flex" : "none");
			});
			$win.css({ "top": (SEAT_TOP + (s - 1) / t * SEAT_H) + "%", "height": (PAGE / t * SEAT_H) + "%" });
			$("#prevRows").toggleClass("off", s <= 1);
			$("#nextRows").toggleClass("off", s + PAGE > t);
		}
		function startRowFromY(clientY) {
			var box = $mini[0].getBoundingClientRect();
			var ratio = (clientY - box.top) / box.height;
			ratio = Math.max(0, Math.min(1, ratio));
			var row = Math.round(ratio * seatState.total - PAGE / 2) + 1;
			return Math.max(1, Math.min(maxStart(), row));
		}
		$mini.on("mousedown", function (e) {
			dragging = true; $mini.addClass("dragging");
			seatState.startRow = startRowFromY(e.clientY); paintSeatWindow();
			e.preventDefault();
		});
		// 拖动时用 requestAnimationFrame 节流，避免每个 mousemove 都重排导致画面抖
		var rafPending = false;
		function schedulePaint() {
			if (rafPending) return;
			rafPending = true;
			var run = function () { rafPending = false; paintSeatWindow(); };
			if (window.requestAnimationFrame) { requestAnimationFrame(run); } else { setTimeout(run, 16); }
		}
		$(document).on("mousemove", function (e) {
			if (!dragging) return;
			seatState.startRow = startRowFromY(e.clientY); schedulePaint();
		});
		$(document).on("mouseup", function () { dragging = false; $mini.removeClass("dragging"); });
		$mini.on("touchstart", function (e) {
			dragging = true;
			seatState.startRow = startRowFromY(e.originalEvent.touches[0].clientY); paintSeatWindow();
		});
		$(document).on("touchmove", function (e) {
			if (!dragging) return;
			seatState.startRow = startRowFromY(e.originalEvent.touches[0].clientY); schedulePaint();
		});
		$(document).on("touchend", function () { dragging = false; });
		$("#prevRows").click(function () { if (seatState.startRow > 1) { seatState.startRow = Math.max(1, seatState.startRow - PAGE); paintSeatWindow(); } });
		$("#nextRows").click(function () { if (seatState.startRow + PAGE <= seatState.total) { seatState.startRow = Math.min(maxStart(), seatState.startRow + PAGE); paintSeatWindow(); } });

		// 小飞机里画整机座位缩略图（和右侧状态同步）
		function buildMiniSeats() {
			var html = "";
			$("#seatRows .srow").each(function () {
				html += '<div class="mrow">';
				$(this).find(".seat").each(function (i) {
					if (i === 3) { html += '<span class="mgrass"></span>'; }
					if ($(this).hasClass("na")) { return; }
					var cls = "mdot";
					if ($(this).hasClass("taken")) { cls += " taken"; }
					else if ($(this).hasClass("first")) { cls += " first"; }
					else if ($(this).hasClass("biz")) { cls += " biz"; }
					else if ($(this).hasClass("exit")) { cls += " exit"; }
					else if ($(this).hasClass("pre")) { cls += " pre"; }
					html += '<span class="' + cls + '" data-seat="' + $(this).attr("data-seat") + '"></span>';
				});
				html += "</div>";
			});
			$("#miniSeats").html(html);
		}

		if ($("#seatRows").length) {
			var $seatFlight = $("#seatForm .flight-input");
			var initial = ($seatFlight.val() || "").trim();
			if (!initial) { $("#seatForm .flight-item").each(function () { if (!initial) initial = $(this).attr("data-no") || ""; }); }
			if (initial) { $seatFlight.val(initial); }
			renderSeatMap(initial);
			$seatFlight.on("change blur", function () { renderSeatMap($(this).val()); });
		}
		$("#seatForm").submit(function(){
			if(!checkFlight($(this))) return false;
			if(!$("#seatNo").val()){ alert("请先选择一个座位"); return false; }
			return true;
		});
		// ---- 行李额预检：YOLO 只给「件数 + 类型」，钱由这套规则算 ----
		// 逾重单价 = 票价 × 1.5% / 公斤；票价优先取用户自己的订单，取不到用航线参考价
		var CONSIGN_FARE = 800;
		var CONSIGN_FARE_SRC = "航线参考均价";
		function consignGradeText(){
			return ($("#consignGrade option:selected").text() || "").replace(/（.*/, "");
		}
		function calcConsign(){
			if(!$("#bagCheck").length) return;
			var quota = parseInt($("#consignGrade").val(), 10) || 20;
			var weight = parseFloat($("#consignWeight").val()) || 0;
			var count = parseInt($("#consignCount").val(), 10) || 1;
			var over = Math.max(0, Math.round((weight - quota) * 10) / 10);
			var unit = Math.round(CONSIGN_FARE * 0.015 * 100) / 100;
			var fee = over > 0 ? Math.ceil(over * unit) : 0;
			var per = count > 0 ? Math.round(weight / count * 10) / 10 : weight;

			$("#bcQuota").text(consignGradeText() + " " + quota + "kg");
			$("#bcAmount").text(count + " 件 / " + weight + "kg");
			$("#bcPiece").text(per + "kg" + (per > 32 ? "（超单件 32kg 上限）" : ""));
			$("#bcOver").text(over + "kg");
			$("#bcFee").text("¥" + fee);
			$("#bcFormula").text(over > 0
				? "逾重 " + over + "kg × ¥" + unit + "/kg（票价 ¥" + CONSIGN_FARE + "，按 " + CONSIGN_FARE_SRC + " × 1.5%）"
				: "免费额度内，不用补钱");
			$("#bagCheck").toggleClass("over", fee > 0);
			$("#consignDetail").val($("#consignName").val() + "，" + count + "件/" + weight + "kg，免费额" + quota
				+ "kg，逾重" + over + "kg，单价¥" + unit + "/kg（票价¥" + CONSIGN_FARE + "×1.5%），预估费用¥" + fee);
		}
		$("#consignGrade,#consignWeight,#consignCount,#consignName").on("input change", calcConsign);
		$("#consignForm").submit(function(){ if(!checkFlight($(this))) return false; calcConsign(); return true; });
		calcConsign();

		// 行李识别：照片转 base64 发给 /luggage，回来的是画好框的图
		if($("#bagGo").length){
			$("#bagGo").click(function(){
				var f=document.getElementById("bagFile").files[0];
				if(!f){ alert("先选一张行李照片"); return; }
				var btn=$(this); btn.prop("disabled",true).text("识别中…");
				var reader=new FileReader();
				reader.onload=function(){
					$.ajax({url:"${ctx}/luggage",type:"post",dataType:"json",contentType:"application/json; charset=utf-8",
						headers:{"X-CSRF-Token":"${sessionScope.csrfToken}"},
						data:JSON.stringify({image:reader.result}),
						success:function(r){
							$("#bagOut").show();
							if(!r.ok){ $("#bagInfo").html("<span style='color:#e74c3c;'>"+(r.error||"识别失败")+"</span>"); return; }
							$("#bagImg").attr("src",r.image);
							var src=(r.source==="vision")?"YOLO 检测偏低置信，已用视觉大模型复核":"YOLO 本地检测";
							var extra=(r.countYolo!=null&&r.countYolo!=r.count)?("，检测框 "+r.countYolo+" 个"):"";
							var html="<span class='bag-tag'>共 "+r.count+" 件</span>"+r.advice
								+"<br><span style='color:#8a97a8;'>"+r.model+"，"+src+"，耗时 "+r.ms+" ms"+extra+"</span>";
							if(r.items && r.items.length){ html+="<br>"; for(var i=0;i<r.items.length;i++){ html+="<span class='bag-tag'>"+r.items[i].label+" "+Math.round(r.items[i].conf*100)+"%</span>"; } }
							$("#bagInfo").html(html);
							if(r.count>0 && $("#consignCount").length){
								$("#consignCount").val(Math.min(10,r.count)).trigger("change");
								calcConsign();
								// 把"然后呢"接上：件数填好 → 预检报价已更新 → 直接看要补多少钱
								$("#bagInfo").append("<div class='bag-next'>件数已填入并更新下方「行李额预检」："+
									"<b>"+$("#bcFee").text()+"</b>　"+$("#bcFormula").text()+"</div>");
								$("#bagCheck").addClass("flash");
								setTimeout(function(){ $("#bagCheck").removeClass("flash"); }, 1800);
								var el=document.getElementById("bagCheck");
								if(el && el.scrollIntoView) el.scrollIntoView({behavior:"smooth", block:"center"});
							}
						},
						error:function(){ $("#bagOut").show(); $("#bagInfo").html("<span style='color:#e74c3c;'>算法服务没起来，先在 PyCharm 里跑 AirAlgo/algo_server.py</span>"); },
						complete:function(){ btn.prop("disabled",false).text("开始识别"); }
					});
				};
				reader.readAsDataURL(f);
			});
		}
	});
</script>
	<jsp:include page="/common/footer.jsp"/>	<jsp:include page="/common/chat.jsp"/>
</body>
</html>
