# -*- coding: utf-8 -*-
"""验证：超时未支付订单被释放 + 座位归还 + 候补按优先级补位 + 未超时的单不受影响"""
import http.cookiejar
import random
import os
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
TAG = "E%d" % random.randint(1000, 9999)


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
    with o.open(req, timeout=60) as r:
        return r.geturl()


def tk(o, p="/login.jsp"):
    m = re.search(r'name="_csrf" value="([0-9a-f]{32})"', get(o, p))
    return m.group(1) if m else ""


fid, fno, seat0 = q("select flightId, flightNumber, lowSeat from flight "
                    "where startTime>now() order by lowSeat desc limit 1")[0]
print("测试航班 %s(id=%d) 初始经济舱余票 %d" % (fno, fid, seat0))

# 1) 超时单：sim06 下单后把 orderDate 改成 40 分钟前
a = op()
post(a, "/login", {"username": "sim06", "password": "Demo@2026", "_csrf": tk(a)})
post(a, "/book", {"flightId": fid, "grade": "经济舱", "passengerName": TAG + "超时单",
                  "idCard": "11010119990101%04d" % random.randint(1, 9999),
                  "contactPhone": "13700001111", "_csrf": tk(a, "/book?flightId=%d" % fid)})
oid_expired = q("select orderId from orders where passengerName=%s", (TAG + "超时单",))[0][0]
ex("update orders set orderDate = date_sub(now(), interval 40 minute) where orderId=%s", (oid_expired,))
print("超时单 #%d 下单时间已回拨 40 分钟" % oid_expired)

# 2) 未超时单：sim07 刚下单，应该不受影响
b = op()
post(b, "/login", {"username": "sim07", "password": "Demo@2026", "_csrf": tk(b)})
post(b, "/book", {"flightId": fid, "grade": "经济舱", "passengerName": TAG + "正常单",
                  "idCard": "11010119990202%04d" % random.randint(1, 9999),
                  "contactPhone": "13700002222", "_csrf": tk(b, "/book?flightId=%d" % fid)})
oid_fresh = q("select orderId from orders where passengerName=%s", (TAG + "正常单",))[0][0]
print("正常单 #%d 刚下单" % oid_fresh)

# 3) 放一个候补单，验证释放出来的座位会补给它
uids = [r[0] for r in q("select id from user where username='sim08'")]
ex("""insert into orders(orderNo,userId,flightId,passengerName,idCard,grade,price,contactPhone,orderDate,status)
      values(%s,%s,%s,%s,%s,'经济舱',1800,%s,now(),'超售候补')""",
   ("WT" + TAG, uids[0], fid, TAG + "候补", "110101199903030303", "13700003333"))
print("候补单已放入队列（¥1800）")

seat_before = q("select lowSeat from flight where flightId=%s", (fid,))[0][0]
print("清理前余票:", seat_before)

# 4) 后台手动触发清理（阈值 30 分钟）
admin = op()
post(admin, "/login", {"username": "admin", "password": os.environ.get("AIRADMIN_PASSWORD", "Admin@2026"), "_csrf": tk(admin)})
atk = tk(admin, "/admin/orders")
url = post(admin, "/admin/releaseExpired", {"minutes": 30, "_csrf": atk})
print("清理接口落点:", url.replace(BASE, ""))

# 5) 结果
status_exp = q("select status from orders where orderId=%s", (oid_expired,))[0][0]
status_fresh = q("select status from orders where orderId=%s", (oid_fresh,))[0][0]
status_wait = q("select status from orders where passengerName=%s", (TAG + "候补",))[0][0]
seat_after = q("select lowSeat from flight where flightId=%s", (fid,))[0][0]

print("\n=== 结果 ===")
print("超时单状态: %s  （期望 已超时取消）" % status_exp)
print("正常单状态: %s  （期望 待支付，不受影响）" % status_fresh)
print("候补单状态: %s  （期望 待支付：座位被补位）" % status_wait)
print("余票: %d → %d" % (seat_before, seat_after))

lg = q("select action,targetId,left(detail,50) from op_log where action in ('release_expired','release_expired_manual','waitlist_promote') order by id desc limit 4")
print("\n操作日志:")
for r in lg:
    print("   %-24s #%-5s %s" % (r[0], r[1], r[2]))

# 6) 清理
ex("""update flight f join (select flightId, grade, count(*) c from orders
      where passengerName like %s and status in ('已支付','待支付') group by flightId, grade) x
      on x.flightId=f.flightId set f.lowSeat=f.lowSeat+if(x.grade='经济舱',x.c,0)""",
   (TAG + "%",))
ex("delete from orders where passengerName like %s", (TAG + "%",))
ex("delete from passenger where name like %s", (TAG + "%",))
print("\n清理完成，余票 %d（初始 %d），残留 %d 条"
      % (q("select lowSeat from flight where flightId=%s", (fid,))[0][0], seat0,
         q("select count(*) from orders where passengerName like %s", (TAG + "%",))[0][0]))
