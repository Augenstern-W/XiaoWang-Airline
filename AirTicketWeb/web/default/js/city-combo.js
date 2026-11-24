/**
 * 城市 / 地区输入框：可以直接打字，也可以下拉选择
 * 用法：给 select 加 class="city-select"，再写上 data-ph 提示文字即可
 * 打完第一个字就会按“汉字包含”或“拼音首字母”过滤出候选
 */
(function ($) {

	var PY = {
		"北京": "bj", "上海": "sh", "广州": "gz", "深圳": "sz", "珠海": "zh",
		"成都": "cd", "厦门": "xm", "杭州": "hz", "宁波": "nb", "西安": "xa",
		"武汉": "wh", "重庆": "cq", "昆明": "km", "三亚": "sy", "南京": "nj",
		"苏州": "su", "长沙": "cs", "济南": "jn", "青岛": "qd",
		"东京": "dj", "大阪": "db", "首尔": "se", "济州": "jz", "曼谷": "mg",
		"普吉": "pj", "新加坡": "xjp", "吉隆坡": "jlp", "纽约": "ny",
		"洛杉矶": "lsj", "巴黎": "bl", "迪拜": "db"
	};

	var CSS = '.cc-box{position:relative;width:100%;}'
		+ '.cc-box .cc-input{width:100%;padding-right:26px;}'
		+ '.cc-box .cc-arrow{position:absolute;right:10px;top:50%;margin-top:-9px;color:#999;font-size:12px;line-height:18px;pointer-events:none;}'
		+ '.cc-list{position:absolute;left:0;top:100%;margin:4px 0 0;padding:4px 0;list-style:none;background:#fff;'
		+ 'border:1px solid #e6e6e6;border-radius:8px;box-shadow:0 10px 24px rgba(0,0,0,.14);max-height:238px;overflow:auto;z-index:30;width:100%;min-width:180px;display:none;}'
		+ '.cc-list li{padding:9px 14px;font-size:14px;color:#333;cursor:pointer;white-space:nowrap;}'
		+ '.cc-list li:hover,.cc-list li.on{background:#f3f0ff;color:#6c5ce7;}'
		+ '.cc-list li.cc-empty{color:#999;cursor:default;}'
		+ '.cc-list li em{font-style:normal;color:#6c5ce7;font-weight:700;}';

	function injectCss() {
		if (window.__ccCssLoaded) return;
		window.__ccCssLoaded = 1;
		var style = document.createElement("style");
		style.type = "text/css";
		(style.styleSheet ? (style.styleSheet.cssText = CSS) : style.appendChild(document.createTextNode(CSS)));
		(document.head || document.getElementsByTagName("head")[0]).appendChild(style);
	}

	function esc(s) {
		return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
	}

	function match(city, kw) {
		if (!kw) return true;
		var lower = kw.toLowerCase();
		if (city.toLowerCase().indexOf(lower) >= 0) return true;
		var py = PY[city] || "";
		return py ? py.indexOf(lower) === 0 : false;
	}

	function highlight(city, kw) {
		var i = kw ? city.toLowerCase().indexOf(kw.toLowerCase()) : -1;
		if (i < 0) return esc(city);
		return esc(city.substring(0, i)) + "<em>" + esc(city.substr(i, kw.length)) + "</em>" + esc(city.substring(i + kw.length));
	}

	$.fn.cityCombo = function () {
		injectCss();
		return this.each(function () {
			var $sel = $(this);
			if ($sel.data("ccReady")) return;
			$sel.data("ccReady", 1);

			var $box = $('<div class="cc-box"></div>');
			$sel.wrap($box);
			$sel.addClass("cc-sel").hide();

			var $in = $('<input type="text" autocomplete="off" class="cc-input form-control">');
			$in.attr("placeholder", $sel.attr("data-ph") || "输入或选择");
			var $list = $('<ul class="cc-list"></ul>');
			$sel.after($in);
			$in.after($list).after('<span class="cc-arrow">▾</span>');

			function items() {
				var arr = [], pool = $sel.attr("data-pool");
				$sel.find("option").each(function () {
					var v = $(this).val();
					if (v) arr.push(v);
				});
				if (!pool || !window.CITY_DATA) return arr;
				// 上级选项不够用时，把本模式的全部城市/地区也放进候选，打字照样能命中
				var extra = [];
				if (pool === "city") {
					var mode = $("input[name=routeMode]:checked").val();
					var src = mode ? (CITY_DATA[mode] || CITY_DATA.domestic) : CITY_DATA;
					$.each(src, function (key, val) {
						if ($.isArray(val)) {
							$.each(val, function (i, c) { extra.push(c); });
						} else {
							$.each(val, function (r, list) { $.each(list, function (i, c) { extra.push(c); }); });
						}
					});
				} else if (pool === "region") {
					$.each(CITY_DATA, function (type, regions) {
						$.each(regions, function (r) { extra.push(r); });
					});
				}
				$.each(extra, function (i, v) {
					if ($.inArray(v, arr) < 0) arr.push(v);
				});
				return arr;
			}

			function render(kw) {
				var all = items(), html = "", shown = 0;
				$.each(all, function (i, city) {
					if (shown >= 8 || !match(city, kw)) return;
					html += '<li data-v="' + esc(city) + '">' + highlight(city, kw) + '</li>';
					shown++;
				});
				if (!shown) {
					html = '<li class="cc-empty">' + (all.length ? ($sel.attr("data-empty") || "没有匹配的选项") : "请先选择上级选项") + '</li>';
				}
				$list.html(html).scrollTop(0).show();
			}

			function ensureOption(v) {
				// 打出来的城市可能不在当前地区的下拉里，先补一个选项，值才落得住
				if (!$sel.find('option[value="' + v + '"]').length) {
					$sel.append('<option value="' + esc(v) + '">' + esc(v) + '</option>');
				}
			}

			function hide() {
				$list.hide();
			}

			function pick(v) {
				ensureOption(v);
				$sel.val(v).trigger("change");
				$in.val(v);
				hide();
				$sel.trigger("cc:pick");
			}

			function syncText() {
				$in.val($sel.val() || "");
			}

			// 失焦时做一次纠错：完全匹配或唯一前缀匹配就直接补全
			function settle() {
				var txt = $.trim($in.val());
				if (!txt) {
					$sel.val("");
					return false;
				}
				var all = items(), exact = null, prefix = [], kw = txt.toLowerCase();
				$.each(all, function (i, c) {
					if (c === txt) exact = c;
					else if (match(c, txt) && c.toLowerCase().indexOf(kw) >= 0) prefix.push(c);
					else if (match(c, txt)) prefix.push(c);
				});
				if (exact) {
					ensureOption(exact);
					$sel.val(exact);
					$in.val(exact);
					return true;
				}
				if (prefix.length === 1) {
					ensureOption(prefix[0]);
					$sel.val(prefix[0]).trigger("change");
					$in.val(prefix[0]);
					$sel.trigger("cc:pick");
					return true;
				}
				$sel.val("");
				if (prefix.length > 1) {
					// 有多个候选，留着文字让用户自己挑
					return false;
				}
				$in.val("");
				return false;
			}

			$sel.data("ccResolve", settle);
			$sel.data("ccText", function (v) {
				if (v === undefined) return $in.val();
				$in.val(v);
				return $sel;
			});

			$in.on("focus", function () {
				render("");
			});
			$in.on("input", function () {
				render($.trim($in.val()));
			});
			$in.on("keydown", function (e) {
				if (e.keyCode === 38 || e.keyCode === 40) {
					var $li = $list.find("li[data-v]");
					var idx = $li.index($list.find("li.on"));
					if (e.keyCode === 38) idx = idx <= 0 ? 0 : idx - 1;
					else idx = idx < 0 || idx >= $li.length - 1 ? 0 : idx + 1;
					$li.removeClass("on").eq(idx).addClass("on");
					e.preventDefault();
				} else if (e.keyCode === 13) {
					var $on = $list.find("li.on");
					if (!$on.length) $on = $list.find("li[data-v]").first();
					if ($list.is(":visible") && $on.length) {
						pick($on.attr("data-v"));
						e.preventDefault();
					} else {
						settle();
					}
				} else if (e.keyCode === 27) {
					hide();
				}
			});
			$in.on("blur", function () {
				window.setTimeout(function () {
					hide();
					settle();
				}, 120);
			});
			$list.on("mousedown", "li[data-v]", function (e) {
				e.preventDefault();
				hide();
				pick($(this).attr("data-v"));
			});
			$box.on("click", function (e) {
				if (e.target !== $in[0]) $in.focus();
			});
			$sel.on("change", syncText);
			$sel.on("cc:refresh", function () {
				syncText();
			});

			syncText();
		});
	};

	$(function () {
		$(".city-select").cityCombo();
	});

})(jQuery);
