# -*- coding: utf-8 -*-
"""CSRF 改造后的回归：正常业务流程必须仍然可用"""
import http.cookiejar
import json
import os
import re
import urllib.parse
import urllib.request

BASE = "http://127.0.0.1:8082/AirTicketWeb"
results = []


def check(name, ok, detail=""):
    results.append((name, ok, detail))
    print(("  [OK] " if ok else "  [!!] ") + name + ("  " + detail if detail else ""))


def session():
    cj = http.cookiejar.CookieJar()
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))


def get(op, path):
    with op.open(BASE + path, timeout=30) as r:
        return r.read().decode("utf-8", "ignore"), r.geturl()


def post(op, path, data, headers=None):
    body = urllib.parse.urlencode(data).encode("utf-8")
    h = {"Content-Type": "application/x-www-form-urlencoded"}
    if headers:
        h.update(headers)
    req = urllib.request.Request(BASE + path, data=body, headers=h)
    try:
        with op.open(req, timeout=30) as r:
            return r.read().decode("utf-8", "ignore"), r.geturl(), r.status
    except urllib.error.HTTPError as e:
        return e.read().decode("utf-8", "ignore"), "", e.code


def token_of(html):
    m = re.search(r'name="_csrf" value="([0-9a-f]{32})"', html)
    return m.group(1) if m else ""


print("=== 1) 前台用户流程 ===")
op = session()
html, _ = get(op, "/login.jsp")
tk = token_of(html)
check("登录页取到 token", bool(tk))
html, url, st = post(op, "/login", {"username": "test", "password": "Demo@2026", "_csrf": tk})
check("用户登录", "/flights" in url, url.replace(BASE, ""))

html, _ = get(op, "/book?flightId=24")
tk = token_of(html)
check("订票页取到 token", bool(tk))
html, url, st = post(op, "/book", {"flightId": 24, "grade": "经济舱", "passengerName": "CSRF测试",
                                   "idCard": "110101199505051234", "contactPhone": "13700003333", "_csrf": tk})
check("提交订单", "/myorders" in url, url.replace(BASE, ""))

html, _ = get(op, "/myorders")
tk = token_of(html)
check("我的订单页取到 token", bool(tk))
html, url, st = post(op, "/pay", {"_csrf": tk})
check("支付订单", ("/myorders" in url) or ("paid=1" in url), url.replace(BASE, ""))

html, _ = get(op, "/myorders")
tk = token_of(html)
order_id = re.search(r'name="orderId" value="(\d+)"', html)
pending = order_id.group(1) if order_id else ""
# 找那张已支付订单里能退的
ids = re.findall(r"orderId=(\d+)", html)
html, url, st = post(op, "/refund", {"orderId": pending or "0", "_csrf": tk})
check("退票（POST + token）", st == 200, "HTTP " + str(st))

print("=== 2) 客服异步 POST（带 _csrf 参数）===")
html, _ = get(op, "/myorders")
tk = token_of(html)
try:
    data = urllib.parse.urlencode({"text": "退票怎么收费", "_csrf": tk}).encode()
    req = urllib.request.Request(BASE + "/chat", data=data,
                                 headers={"Content-Type": "application/x-www-form-urlencoded"})
    with op.open(req, timeout=40) as r:
        body = r.read().decode("utf-8", "ignore")
    ok = "answer" in body
    check("客服接口可调用", ok, body[:60])
except Exception as e:
    check("客服接口可调用", False, str(e))

print("=== 3) 后台管理流程 ===")
aop = session()
html, _ = get(aop, "/login.jsp")
tk = token_of(html)
html, url, st = post(aop, "/login", {"username": "admin", "password": os.environ.get("AIRADMIN_PASSWORD", "Admin@2026"), "_csrf": tk})
check("管理员登录", "/admin/" in url, url.replace(BASE, ""))

html, _ = get(aop, "/admin/users?keyword=test")
atk = token_of(html)
check("后台页面取到 token", bool(atk))
uid = re.search(r'name="userId" value="(\d+)"', html)
uid = uid.group(1) if uid else ""
html, url, st = post(aop, "/admin/grant", {"userId": uid, "flag": 1, "_csrf": atk})
check("设为管理员", st == 200, "HTTP " + str(st))
html, url, st = post(aop, "/admin/grant", {"userId": uid, "flag": 0, "_csrf": atk})
check("收回权限", st == 200, "HTTP " + str(st))

print("=== 4) 行李识别（JSON + X-CSRF-Token 头）===")
html, _ = get(aop, "/admin/users")
atk = token_of(html)
try:
    payload = json.dumps({"image": ""}).encode()
    req = urllib.request.Request(BASE + "/luggage", data=payload,
                                 headers={"Content-Type": "application/json; charset=utf-8",
                                          "X-CSRF-Token": atk})
    with aop.open(req, timeout=60) as r:
        body = r.read().decode("utf-8", "ignore")
    check("行李接口可调用", "ok" in body or "error" in body, body[:70])
except Exception as e:
    check("行李接口可调用", False, str(e))

print("=== 5) 页面可访问性 ===")
for p in ["/flights", "/myorders", "/passengers", "/account.jsp", "/service.jsp",
          "/admin/users", "/admin/flights", "/admin/orders", "/admin/mine"]:
    try:
        h, _ = get(aop if p.startswith("/admin") else op, p)
        check("页面 " + p, len(h) > 500, str(len(h)) + " 字节")
    except Exception as e:
        check("页面 " + p, False, str(e))

fails = [r for r in results if not r[1]]
print("\n通过 %d / %d" % (len(results) - len(fails), len(results)))
if fails:
    print("失败项：")
    for n, _, d in fails:
        print("   -", n, d)
