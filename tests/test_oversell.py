# -*- coding: utf-8 -*-
"""超卖并发实测：把某航班余票压到 1，然后 12 个并发请求同时抢，看会不会超卖"""
import http.cookiejar
import re
import sys
import threading
import urllib.parse
import urllib.request

import pymysql

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:
    pass

BASE = "http://127.0.0.1:8082/AirTicketWeb"
_sys_path = __import__('os').path.dirname(__import__('os').path.abspath(__file__))
if _sys_path not in __import__('sys').path:
    __import__('sys').path.insert(0, _sys_path)
from _dbcfg import load as _load_db
DB = _load_db()
def q(sql, a=None):
    c = pymysql.connect(**DB)
    try:
        with c.cursor() as cur:
            cur.execute(sql, a or ())
            return cur.fetchall()
    finally:
        c.close()


def ex(sql, a=None):
    c = pymysql.connect(**DB)
    try:
        with c.cursor() as cur:
            cur.execute(sql, a or ())
        c.commit()
    finally:
        c.close()


def opener():
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))


def get(o, p):
    with o.open(BASE + p, timeout=30) as r:
        return r.read().decode("utf-8", "ignore"), r.geturl()


def post(o, p, d):
    req = urllib.request.Request(BASE + p, data=urllib.parse.urlencode(d).encode(),
                                 headers={"Content-Type": "application/x-www-form-urlencoded"})
    with o.open(req, timeout=30) as r:
        return r.read().decode("utf-8", "ignore"), r.geturl()


def token(o, path="/login.jsp"):
    m = re.search(r'name="_csrf" value="([0-9a-f]{32})"', get(o, path)[0])
    return m.group(1) if m else ""


# ---------- 准备：一个余票=1 的航班 ----------
fid, fno, orig = q("select flightId, flightNumber, lowSeat from flight "
                   "where startTime>now() order by lowSeat desc limit 1")[0]
print("目标航班 %s(id=%d)，原经济舱余票 %d" % (fno, fid, orig))
ex("update flight set lowSeat=1 where flightId=%s", (fid,))
print("已把余票压到 1")

# 准备 12 个账号的会话（不同用户，避免同证件重复限制干扰）
users = [r[0] for r in q("select username from user where username like 'sim%%' order by id limit 12")]
sessions = []
for name in users:
    o = opener()
    post(o, "/login", {"username": name, "password": "Demo@2026", "_csrf": token(o)})
    sessions.append((name, o, token(o, "/book?flightId=%d" % fid)))
print("已准备 %d 个登录会话" % len(sessions))

# ---------- 并发抢票 ----------
results = []
lock = threading.Lock()
barrier = threading.Barrier(len(sessions))


def grab(idx, name, o, tk):
    try:
        barrier.wait(timeout=10)          # 尽量让请求同时发出
        html, url = post(o, "/book", {
            "flightId": fid, "grade": "经济舱", "passengerName": "并发%d" % idx,
            "idCard": "11010119990101%04d" % idx, "contactPhone": "1370000%04d" % idx,
            "_csrf": tk})
        ok = "/myorders" in url and "msg=" not in url
        with lock:
            results.append((name, ok, url.replace(BASE, "")))
    except Exception as e:
        with lock:
            results.append((name, False, "ERR " + str(e)))


threads = [threading.Thread(target=grab, args=(i, n, o, tk)) for i, (n, o, tk) in enumerate(sessions)]
for t in threads:
    t.start()
for t in threads:
    t.join()

ok_cnt = sum(1 for r in results if r[1])
left = q("select lowSeat from flight where flightId=%s", (fid,))[0][0]
created = q("select count(*) from orders where flightId=%s and passengerName like '并发%%'", (fid,))[0][0]

print("\n=== 结果 ===")
print("并发请求 %d 个，成功 %d 个，失败 %d 个" % (len(results), ok_cnt, len(results) - ok_cnt))
print("订单实际生成 %d 条" % created)
print("经济舱剩余座位 %d" % left)
oversold = left < 0 or created > 1
print("是否超卖：%s" % ("是（有问题）" if oversold else "否（正确）"))
for name, ok, url in results[:6]:
    print("   %-8s %s  %s" % (name, "成功" if ok else "失败", url))

# ---------- 清理 ----------
ex("""delete from orders where flightId=%s and passengerName like '并发%%'""", (fid,))
ex("update flight set lowSeat=%s where flightId=%s", (orig, fid))
left2 = q("select lowSeat from flight where flightId=%s", (fid,))[0][0]
print("\n清理完成：余票恢复为 %d（原始 %d），残留并发订单 %d 条"
      % (left2, orig, q("select count(*) from orders where passengerName like '并发%%'")[0][0]))
