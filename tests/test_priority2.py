# -*- coding: utf-8 -*-
"""干净版：验证候补补位按优先级（票价/提前/金卡/联程）排序，且退票与取消都会触发"""
import http.cookiejar
import random
import re
import sys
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
TAG = "T%d" % random.randint(1000, 9999)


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


def op():
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))


def get(o, p):
    with o.open(BASE + p, timeout=30) as r:
        return r.read().decode("utf-8", "ignore")


def post(o, p, d):
    req = urllib.request.Request(BASE + p, data=urllib.parse.urlencode(d).encode(),
                                 headers={"Content-Type": "application/x-www-form-urlencoded"})
    with o.open(req, timeout=30) as r:
        return r.geturl()


def tk(o, p="/login.jsp"):
    m = re.search(r'name="_csrf" value="([0-9a-f]{32})"', get(o, p))
    return m.group(1) if m else ""


fid, fno, orig = q("select flightId, flightNumber, lowSeat from flight "
                   "where startTime>now() order by lowSeat desc limit 1")[0]
print("测试航班 %s(id=%d) 原余票 %d" % (fno, fid, orig))
ex("update flight set lowSeat=1 where flightId=%s", (fid,))

# ---- 场景 A：取消订单 -> 按优先级补位 ----
a = op()
post(a, "/login", {"username": "sim01", "password": "Demo@2026", "_csrf": tk(a)})
post(a, "/book", {"flightId": fid, "grade": "经济舱", "passengerName": TAG + "占座",
                  "idCard": "11010119980101%04d" % random.randint(1, 9999),
                  "contactPhone": "13700001111", "_csrf": tk(a, "/book?flightId=%d" % fid)})
seat_after_book = q("select lowSeat from flight where flightId=%s", (fid,))[0][0]
print("占座后余票:", seat_after_book)

# 三个候补：低(500) / 高(2000) / 中(1000)，登记顺序把高价的放中间
uids = [r[0] for r in q("select id from user where username in ('sim02','sim03','sim04')")]
for uid, price, tag in ((uids[0], 500, "低"), (uids[1], 2000, "高"), (uids[2], 1000, "中")):
    ex("""insert into orders(orderNo,userId,flightId,passengerName,idCard,grade,price,contactPhone,orderDate,status)
          values(%s,%s,%s,%s,%s,'经济舱',%s,%s,now(),'超售候补')""",
       ("WT%s%d" % (TAG, uid), uid, fid, TAG + "候补" + tag,
        "110101199902%02d%04d" % (uid % 100, uid), price, "1370000%04d" % uid))
print("候补队列:", [(r[0], r[1], float(r[2])) for r in
                 q("select orderId,passengerName,price from orders where passengerName like %s order by orderId",
                   (TAG + "候补%",))])

# 取消占座单（只取这一条，避免同名污染）
oid = q("select orderId from orders where passengerName=%s", (TAG + "占座",))[0][0]
t = tk(a, "/myorders")
url = post(a, "/myorderDelete", {"orderId": oid, "_csrf": t})
print("取消落点:", url.replace(BASE, ""), "| 取消后余票:", q("select lowSeat from flight where flightId=%s", (fid,))[0][0])
print("候补状态:")
for r in q("select passengerName,price,status from orders where passengerName like %s order by orderId",
           (TAG + "候补%",)):
    print("   %-14s ¥%-7s %s" % (r[0], float(r[1]), r[2]))
promoted = [r[0] for r in q("select passengerName from orders where passengerName like %s and status='待支付'",
                            (TAG + "候补%",))]
print("转正:", promoted, "=> 期望 [%s]" % (TAG + "候补高"))

# ---- 场景 B：退票 -> 也会补位 ----
print("\n--- 场景 B：退票触发补位 ---")
ex("delete from orders where passengerName like %s", (TAG + "候补%",))
ex("update flight set lowSeat=1 where flightId=%s", (fid,))
b = op()
post(b, "/login", {"username": "sim05", "password": "Demo@2026", "_csrf": tk(b)})
post(b, "/book", {"flightId": fid, "grade": "经济舱", "passengerName": TAG + "退票占座",
                  "idCard": "11010119980303%04d" % random.randint(1, 9999),
                  "contactPhone": "13700005555", "_csrf": tk(b, "/book?flightId=%d" % fid)})
post(b, "/pay", {"_csrf": tk(b, "/myorders")})
oid2 = q("select orderId from orders where passengerName=%s", (TAG + "退票占座",))[0][0]
ex("""insert into orders(orderNo,userId,flightId,passengerName,idCard,grade,price,contactPhone,orderDate,status)
      values(%s,%s,%s,%s,%s,'经济舱',1500,%s,now(),'超售候补')""",
   ("WT%sB" % TAG, uids[2], fid, TAG + "候补B", "110101199904040404", "13700006666"))
url = post(b, "/refund", {"orderId": oid2, "_csrf": tk(b, "/myorders")})
print("退票落点:", url.replace(BASE, ""), "| 退票后余票:", q("select lowSeat from flight where flightId=%s", (fid,))[0][0])
print("候补B状态:", q("select status from orders where passengerName=%s", (TAG + "候补B",)))

# 日志
print("\n最近的转正日志:")
for r in q("select targetId,left(detail,52) from op_log where action='waitlist_promote' order by id desc limit 3"):
    print("   #%s %s" % (r[0], r[1]))

# ---- 清理 ----
ex("update flight f join (select flightId, grade, count(*) c from orders where passengerName like %s "
   "and status in ('已支付','待支付') group by flightId, grade) x on x.flightId=f.flightId "
   "set f.lowSeat=f.lowSeat+if(x.grade='经济舱',x.c,0)", (TAG + "%",))
ex("delete from orders where passengerName like %s", (TAG + "%",))
ex("delete from passenger where name like %s", (TAG + "%",))
ex("update flight set lowSeat=%s where flightId=%s", (orig, fid))
print("\n清理完成，余票 %d（原始 %d），残留 %d 条"
      % (q("select lowSeat from flight where flightId=%s", (fid,))[0][0], orig,
         q("select count(*) from orders where passengerName like %s", (TAG + "%",))[0][0]))
