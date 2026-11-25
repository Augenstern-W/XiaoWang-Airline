<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%--
	在线客服组件（公共片段）：右下角悬浮按钮 + 聊天面板
	用法：在页面 </body> 前加 <jsp:include page="/common/chat.jsp"/>
	注意：include 是另一个 JSP 页面，拿不到父页面 page 作用域的 ctx，所以这里统一用 request.contextPath
--%>
<style>
	.chat-btn{position:fixed;right:26px;bottom:26px;width:52px;height:52px;border-radius:50%;background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;display:flex;align-items:center;justify-content:center;box-shadow:0 8px 22px rgba(108,92,231,.38);cursor:grab;z-index:1200;font-size:22px;touch-action:none;user-select:none;-webkit-user-select:none;}
	.chat-btn.dragging{cursor:grabbing;box-shadow:0 14px 30px rgba(108,92,231,.55);}
	.chat-panel{position:fixed;right:26px;bottom:90px;width:330px;height:430px;background:#fff;border-radius:14px;box-shadow:0 18px 46px rgba(0,0,0,.22);display:none;flex-direction:column;z-index:1201;overflow:hidden;}
	.chat-panel.open{display:flex;}
	.chat-head{background:linear-gradient(135deg,#6c5ce7,#8e7cf3);color:#fff;padding:14px 16px;font-weight:700;font-size:15px;display:flex;justify-content:space-between;align-items:center;}
	.chat-head span.close{cursor:pointer;font-size:18px;opacity:.85;}
	.chat-body{flex:1;overflow-y:auto;padding:14px;background:#f7f8fc;}
	.chat-msg{margin-bottom:10px;display:flex;}
	.chat-msg.bot .bubble{background:#fff;color:#333;border:1px solid #eef1f6;}
	.chat-msg.me{justify-content:flex-end;}
	.chat-msg.me .bubble{background:#6c5ce7;color:#fff;}
	.bubble{max-width:78%;padding:9px 12px;border-radius:10px;font-size:13px;line-height:1.6;word-break:break-word;}
	.chat-input{display:flex;border-top:1px solid #eef1f6;background:#fff;}
	.chat-input input{flex:1;border:none;padding:12px 14px;font-size:13px;outline:none;}
	.chat-input button{border:none;background:#6c5ce7;color:#fff;padding:0 18px;font-size:13px;}
	.chat-go{display:inline-block;margin-top:8px;background:#6c5ce7;color:#fff;border-radius:14px;padding:4px 12px;font-size:12px;text-decoration:none;white-space:nowrap;}
	.chat-go:hover{color:#fff;opacity:.9;}
	.chat-src{font-size:11px;color:#a0aac0;margin-left:6px;}
</style>

<div class="chat-btn" id="chatBtn" title="点我咨询客服；按住可以拖到任意位置，双击回到右下角">💬</div>
<div class="chat-panel" id="chatPanel">
	<div class="chat-head">在线客服<span class="close" id="chatClose">×</span></div>
	<div class="chat-body" id="chatBody">
		<div class="chat-msg bot"><div class="bubble">你好，我是小汪航空的在线客服。可以直接问我航班号（如 CA1801）、航线（北京到上海有哪些航班），退改签、行李、值机、发票也能答。</div></div>
	</div>
	<div class="chat-input">
		<input id="chatText" placeholder="例如：北京到上海有哪些航班">
		<button id="chatSend">发送</button>
	</div>
</div>

<script>
	// 在线客服：按钮可拖到任意位置（位置存本地），面板跟着按钮走
	(function(){
		var ctxPath = "${pageContext.request.contextPath}";
		var btn = document.getElementById("chatBtn");
		var panel = document.getElementById("chatPanel");
		var body = document.getElementById("chatBody");
		var input = document.getElementById("chatText");
		if (!panel || !btn || !body || !input) return;

		function add(text, me, link, src){
			var row = document.createElement("div");
			row.className = "chat-msg " + (me ? "me" : "bot");
			var b = document.createElement("div");
			b.className = "bubble";
			b.textContent = text;
			row.appendChild(b);
			if (link && link.url) {
				var a = document.createElement("a");
				a.className = "chat-go";
				a.href = ctxPath + link.url;
				a.textContent = (link.text || "去看看") + " →";
				b.appendChild(a);
			}
			if (src && src.indexOf("llm") >= 0) {
				var tag = document.createElement("span");
				tag.className = "chat-src";
				tag.textContent = "AI";
				b.appendChild(tag);
			}
			body.appendChild(row);
			body.scrollTop = body.scrollHeight;
		}

		// 面板摆在按钮旁边：按钮在上半屏就往下弹，在下半屏就往上弹
		function place(){
			if (!panel.classList.contains("open")) return;
			var r = btn.getBoundingClientRect();
			var pw = panel.offsetWidth || 330, ph = panel.offsetHeight || 430, gap = 12;
			var x = r.left + r.width / 2 - pw / 2;
			x = Math.min(Math.max(8, x), window.innerWidth - pw - 8);
			var y = (r.top + r.height / 2 > window.innerHeight / 2) ? r.top - ph - gap : r.bottom + gap;
			y = Math.min(Math.max(8, y), window.innerHeight - ph - 8);
			panel.style.left = x + "px";
			panel.style.top = y + "px";
			panel.style.right = "auto";
			panel.style.bottom = "auto";
		}

		// 按钮位置兜底：拖出屏幕、换小窗口或缩放过，都要拉回可见区域，不然就"跑没了"
		function clampBtn(){
			var w = btn.offsetWidth || 52, h = btn.offsetHeight || 52;
			var x = parseFloat(btn.style.left), y = parseFloat(btn.style.top);
			if (!isFinite(x) || !isFinite(y)) return;   // 还在默认的 right/bottom 定位
			var maxX = Math.max(6, window.innerWidth - w - 6);
			var maxY = Math.max(6, window.innerHeight - h - 6);
			btn.style.left = Math.min(Math.max(6, x), maxX) + "px";
			btn.style.top = Math.min(Math.max(6, y), maxY) + "px";
			btn.style.right = "auto";
			btn.style.bottom = "auto";
		}

		try {
			var saved = JSON.parse(localStorage.getItem("chatBtnPos") || "null");
			if (saved && isFinite(saved.x) && isFinite(saved.y)) {
				btn.style.left = saved.x + "px";
				btn.style.top = saved.y + "px";
				btn.style.right = "auto";
				btn.style.bottom = "auto";
			}
		} catch (e) {}
		clampBtn();
		window.addEventListener("resize", clampBtn);
		// 双击按钮：位置重置回右下角（万一还是找不着）
		btn.addEventListener("dblclick", function(){
			btn.style.left = "";
			btn.style.top = "";
			btn.style.right = "26px";
			btn.style.bottom = "26px";
			try { localStorage.removeItem("chatBtnPos"); } catch (e) {}
		});

		var dragging = false, moved = false, sx = 0, sy = 0, ox = 0, oy = 0;
		function down(e){
			var pt = e.touches ? e.touches[0] : e;
			var r = btn.getBoundingClientRect();
			ox = r.left; oy = r.top;
			sx = pt.clientX; sy = pt.clientY;
			dragging = true; moved = false;
			btn.classList.add("dragging");
			btn.style.left = ox + "px";
			btn.style.top = oy + "px";
			btn.style.right = "auto";
			btn.style.bottom = "auto";
			if (e.cancelable) e.preventDefault();
		}
		function move(e){
			if (!dragging) return;
			var pt = e.touches ? e.touches[0] : e;
			var dx = pt.clientX - sx, dy = pt.clientY - sy;
			if (Math.abs(dx) > 3 || Math.abs(dy) > 3) moved = true;
			var maxX = Math.max(6, window.innerWidth - btn.offsetWidth - 6);
			var maxY = Math.max(6, window.innerHeight - btn.offsetHeight - 6);
			var x = Math.min(Math.max(6, ox + dx), maxX);
			var y = Math.min(Math.max(6, oy + dy), maxY);
			btn.style.left = x + "px";
			btn.style.top = y + "px";
			if (panel.classList.contains("open")) place();
			if (e.cancelable) e.preventDefault();
		}
		function up(){
			if (!dragging) return;
			dragging = false;
			btn.classList.remove("dragging");
			var x = parseFloat(btn.style.left), y = parseFloat(btn.style.top);
			if (isFinite(x) && isFinite(y)) localStorage.setItem("chatBtnPos", JSON.stringify({x: x, y: y}));
			setTimeout(function(){ moved = false; }, 220);   // 拖完那一下的 click 要吃掉
		}
		btn.addEventListener("mousedown", down);
		btn.addEventListener("touchstart", down, {passive: false});
		document.addEventListener("mousemove", move);
		document.addEventListener("touchmove", move, {passive: false});
		document.addEventListener("mouseup", up);
		document.addEventListener("touchend", up);

		btn.addEventListener("click", function(){
			if (moved) { moved = false; return; }
			panel.classList.toggle("open");
			if (panel.classList.contains("open")) { place(); input.focus(); }
		});
		window.addEventListener("resize", place);

		function send(){
			var t = input.value.trim();
			if (!t) return;
			add(t, true);
			input.value = "";
			var fd = new URLSearchParams();
			fd.append("text", t);
			fd.append("_csrf", "${sessionScope.csrfToken}");
			fetch(ctxPath + "/chat", { method: "POST", body: fd, credentials: "same-origin" })
				.then(function(r){ return r.json(); })
				.then(function(d){ add(d.answer || "客服暂时没响应，稍后再试", false, d.link, d.source); })
				.catch(function(){ add("客服暂时没响应：算法服务可能没启动，或这次超时了。可以稍后再试，或拨打人工客服 400-800-1234（9:00–21:00）。", false); });
		}
		document.getElementById("chatClose").onclick = function(){ panel.classList.remove("open"); };
		document.getElementById("chatSend").onclick = send;
		input.addEventListener("keydown", function(e){ if (e.key === "Enter") send(); });
	})();
</script>
