<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>行李识别</title>
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="${ctx}/admin/asset/css/plugins/font-awesome.min.css">
<style>
	body{margin:0;padding:24px;background:#f3f6f9;font-family:"Microsoft YaHei",Arial,sans-serif;}
	.crumb{background:#fff;border-radius:10px;padding:16px 22px;margin-bottom:18px;color:#666;font-size:15px;box-shadow:0 2px 8px rgba(0,0,0,.06);}
	.crumb .fa{margin:0 8px;color:#bbb;}
	.panel-card{background:#fff;border-radius:12px;box-shadow:0 2px 10px rgba(0,0,0,.07);padding:24px;}
	.panel-card h4{margin:0 0 6px;color:#16324f;font-weight:700;}
	.panel-card .hint{color:#8a94a6;font-size:13px;margin-bottom:16px;line-height:1.9;}
	.btn-purple{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;border:none;border-radius:8px;padding:8px 20px;}
	.btn-purple:hover{color:#fff;opacity:.93;}
	.btn-ghost{background:#fff;border:1px solid #dbe4f0;color:#4a6b8f;border-radius:8px;padding:8px 16px;text-decoration:none;display:inline-block;}
	.btn-ghost:hover{color:#6c5ce7;border-color:#c9bdf5;text-decoration:none;}
	.result{margin-top:20px;}
	.result img{max-width:100%;border-radius:10px;display:none;box-shadow:0 6px 18px rgba(22,50,79,.15);}
	.info{margin-top:12px;font-size:14px;color:#16324f;line-height:2;}
	.tag{display:inline-block;background:#efeaff;color:#6c5ce7;border-radius:12px;padding:1px 10px;margin-right:6px;}
	.tag-src{display:inline-block;border-radius:12px;padding:1px 10px;margin-right:6px;font-size:12px;}
	.src-yolo{background:#e8f5ec;color:#1e7d4a;}
	.src-vlm{background:#fdf1e3;color:#a9660f;}
	.flow{display:flex;flex-wrap:wrap;gap:10px;margin:14px 0 4px;}
	.flow .step{flex:1 1 210px;background:#f8fbff;border:1px solid #e3ebf5;border-radius:9px;padding:10px 13px;}
	.flow .step b{display:block;font-size:13px;color:#16324f;margin-bottom:3px;}
	.flow .step span{font-size:12px;color:#8a94a6;line-height:1.7;}
	.next{margin-top:18px;background:#f2fbf6;border-left:4px solid #27ae60;border-radius:8px;padding:12px 16px;font-size:13px;color:#1e7d4a;line-height:1.9;}
	.next b{color:#14663a;}
	.btns{margin-top:12px;display:flex;gap:10px;flex-wrap:wrap;}
	.note{margin-top:16px;font-size:12px;color:#93a1b3;line-height:1.9;}
</style>
</head>
<body>
	<div class="crumb">系统首页 <i class="fa fa-angle-right"></i> 算法功能 <i class="fa fa-angle-right"></i> 行李识别</div>
	<div class="panel-card">
		<h4>行李图像识别（YOLOv8s，低置信时接视觉大模型复核）</h4>
		<div class="hint">
			上传一张行李照片，模型框出行李箱 / 背包 / 手提包并数出件数。
			COCO 预训练权重，CPU 推理：热启动单张 60–140 ms，冷启动（第一次加载模型）约 8–10 秒。
		</div>

		<div class="flow">
			<div class="step"><b>① 检测</b><span>YOLOv8s，输入 640×640，置信度 ≥0.25，NMS IoU 0.45</span></div>
			<div class="step"><b>② 去重</b><span>重叠框按 IoU &gt;0.3 合并，同一个箱子只算一件</span></div>
			<div class="step"><b>③ 判据</b><span>最高置信度 ≥0.55 直接采信；低于 0.55 或没检出，才调 glm-4.1v 复核</span></div>
			<div class="step"><b>④ 输出</b><span>件数 + 类别 + 标注图，结果回给前台的行李额预检</span></div>
		</div>

		<div style="display:flex;gap:12px;flex-wrap:wrap;align-items:center;margin-top:16px;">
			<input type="file" id="file" accept="image/*" class="form-control" style="flex:0 0 auto;width:420px;max-width:100%;">
			<button class="btn-purple" id="go">开始识别</button>
			<span style="font-size:12px;color:#93a1b3;">支持 jpg / png，单张建议 &lt; 5MB</span>
		</div>

		<div class="result">
			<img id="shot">
			<div class="info" id="info"></div>
		</div>

		<div class="next">
			<b>这张照片识别完去哪：</b>件数会填进前台「服务办理 → 行李托运」的行李件数，
			再结合舱位免费额度（经济 20 / 商务 30 / 头等 40 kg）和票面价，按「票价的 1.5% / 公斤」算出逾重预估费用——
			用户看到的是"要补多少钱"，不是"检测到 2 个箱子"。
			<div class="btns">
				<a class="btn-ghost" href="${ctx}/admin/services?type=baggage" target="frame"><i class="fa fa-inbox"></i> 看行李申报受理</a>
				<a class="btn-ghost" href="${ctx}/service.jsp?code=consign" target="_blank"><i class="fa fa-external-link"></i> 打开前台行李托运页</a>
			</div>
		</div>

		<div class="note">
			能力边界：模型只输出<b>类别和边界框</b>，给不出重量、尺寸、材质，所以这里不做"是否超重/超尺寸"的判断；
			重量由旅客按行李秤填写，三边和超 158cm 或单件超 32kg 的一律提示到柜台复核。
		</div>
	</div>
<script src="${ctx}/default/js/jquery-1.9.1.min.js"></script>
<script>
	$("#go").click(function(){
		var f=document.getElementById("file").files[0];
		if(!f){ alert("先选一张图片"); return; }
		var btn=$(this);
		btn.prop("disabled",true).text("识别中…");
		$("#info").html("<span style='color:#8a94a6;'>正在识别，冷启动首次加载模型需要几秒…</span>");
		var reader=new FileReader();
		reader.onload=function(){
			$.ajax({url:"${ctx}/luggage",type:"post",dataType:"json",contentType:"application/json; charset=utf-8",
				headers:{"X-CSRF-Token":"${sessionScope.csrfToken}"},
				data:JSON.stringify({image:reader.result}),
				success:function(r){
					if(!r.ok){ $("#info").html("<span style='color:#c0392b;'>"+(r.error||"识别失败")+"</span>"); return; }
					$("#shot").attr("src",r.image).css("display","block");
					// 三种情况分开说：大模型复核出结果 / 低置信请求过复核但结论一致 / 纯本地采信
					var srcTag;
					if(r.source === "vision"){
						srcTag = "<span class='tag-src src-vlm'>置信度偏低，已用视觉大模型复核</span>";
					}else if(r.needVlm){
						srcTag = "<span class='tag-src src-vlm'>置信度偏低，已请求大模型复核（结论一致或未检出）</span>";
					}else{
						srcTag = "<span class='tag-src src-yolo'>YOLO 本地检测，直接采信</span>";
					}
					var h = "<span class='tag'>共 "+r.count+" 件</span>" + srcTag + "<br>";
					if(typeof r.countYolo !== "undefined" && r.countYolo !== r.count){
						h += "原始检测框 "+r.countYolo+" 个，去重/复核后 "+r.count+" 件　";
					}
					if(typeof r.maxConf !== "undefined" && r.maxConf !== null){
						h += "最高置信度 "+Math.round(r.maxConf*100)+"%　";
					}
					h += "<br>模型 "+r.model+"　耗时 "+r.ms+" ms" + (r.needVlm ? "（含大模型复核）" : "");
					if(r.items && r.items.length){
						h += "<br>";
						for(var i=0;i<r.items.length;i++){
							h += "<span class='tag'>"+r.items[i].label+" "+Math.round(r.items[i].conf*100)+"%</span>";
						}
					}
					if(r.advice){ h += "<br><span style='color:#8a94a6;font-size:13px;'>"+r.advice+"</span>"; }
					$("#info").html(h);
				},
				error:function(xhr){
					var msg = "识别请求失败。";
					if(xhr.status === 500) msg += "算法服务可能在跑但模型没能加载（缺少 torch/ultralytics 或权重文件）。";
					else msg += "先确认 AirAlgo/algo_server.py 已启动（127.0.0.1:5000）。";
					$("#info").html("<span style='color:#c0392b;'>"+msg+"</span>");
				},
				complete:function(){ btn.prop("disabled",false).text("开始识别"); }
			});
		};
		reader.readAsDataURL(f);
	});
</script>
</body>
</html>
