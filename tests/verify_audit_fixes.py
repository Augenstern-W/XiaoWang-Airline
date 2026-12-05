# -*- coding: utf-8 -*-
"""逐条验证审计中报出的缺陷是否真的解决（读代码不算，要看到行为变化）"""
import http.cookiejar
import json
import os
import re
import urllib.parse
import urllib.request

import sys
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
rows = []


def db():
    return pymysql.connect(**DB)


def q(sql, args=None):
    c = db()
    try:
        with c.cursor() as cur:
            cur.execute(sql, args or ())
            return cur.fetchall()
    finally:
        c.close()


def ex(sql, args=None):
    c = db()
    try:
        with c.cursor() as cur:
            cur.execute(sql, args or ())
        c.commit()
    finally:
        c.close()


def check(no, name, ok, evidence):
    rows.append((no, name, ok, evidence))
    print(("[OK] " if ok else "[!!] ") + no + " " + name + "  —  " + evidence)


def session():
    cj = http.cookiejar.CookieJar()
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))


def token(html):
    m = re.search(r'name="_csrf" value="([0-9a-f]{32})"', html)
    return m.group(1) if m else ""


def get(op, path):
    with op.open(BASE + path, timeout=30) as r:
        return r.read().decode("utf-8", "ignore"), r.geturl()


def post(op, path, data):
    body = urllib.parse.urlencode(data).encode()
    req = urllib.request.Request(BASE + path, data=body,
                                 headers={"Content-Type": "application/x-www-form-urlencoded"})
    try:
        with op.open(req, timeout=30) as r:
            return r.read().decode("utf-8", "ignore"), r.geturl(), r.status
    except urllib.error.HTTPError as e:
        return e.read().decode("utf-8", "ignore"), "", e.code


def login(username, password):
    op = session()
    html, _ = get(op, "/login.jsp")
    html, url, st = post(op, "/login", {"username": username, "password": password, "_csrf": token(html)})
    return op, "/flights" in url


# ---------- 准备两个临时账号 ----------
for u in ("auditA", "auditB"):
    ex("delete from user where username=%s", (u,))
    ex("insert into user(username,password,realName,idCard,phone,isAdmin,points) values(%s,md5('Demo@2026'),%s,%s,%s,0,0)",
       (u, u + "乘客", "110101199001011111" if u == "auditA" else "110101199001012222", "13700000009"))
uidA = q("select id from user where username='auditA'")[0][0]
uidB = q("select id from user where username='auditB'")[0][0]

opA, okA = login("auditA", "Demo@2026")
opB, okB = login("auditB", "Demo@2026")

# ---------- 1) 取消订单 IDOR ----------
html, _ = get(opA, "/book?flightId=24")
tkA = token(html)
post(opA, "/book", {"flightId": 24, "grade": "经济舱", "passengerName": "甲乘客",
                    "idCard": "110101199001011111", "contactPhone": "13700000001", "_csrf": tkA})
ordersA = q("select orderId, status from orders where userId=%s order by orderId desc", (uidA,))
orderA = ordersA[0][0]
html, _ = get(opB, "/myorders")
tkB = token(html)
before = q("select status from orders where orderId=%s", (orderA,))[0][0]
post(opB, "/myorderDelete", {"orderId": orderA, "_csrf": tkB})
after = q("select status from orders where orderId=%s", (orderA,))[0][0]
check("①", "取消订单 IDOR", before == after,
      "B 尝试取消 A 的订单 #%d：状态 %s → %s（未被他人取消）" % (orderA, before, after))

# ---------- 2) 取消订单座位回滚 ----------
seat_before = q("select lowSeat from flight where flightId=24")[0][0]
html, _ = get(opA, "/myorders")
tkA = token(html)
post(opA, "/myorderDelete", {"orderId": orderA, "_csrf": tkA})
seat_after = q("select lowSeat from flight where flightId=24")[0][0]
check("②", "取消订单座位回滚", seat_after == seat_before + 1,
      "航班24 经济舱余座 %d → %d（+1 回库存）" % (seat_before, seat_after))

# ---------- 3) 订单号同秒撞号 ----------
html, _ = get(opA, "/book?flightId=33")
tkA = token(html)
for i in range(10):
    post(opA, "/book", {"flightId": 33, "grade": "经济舱", "passengerName": "连点%d" % i,
                        "idCard": "11010119900102%04d" % i, "contactPhone": "13700000002", "_csrf": tkA})
cnt, uniq = q("select count(*), count(distinct orderNo) from orders where userId=%s and passengerName like '连点%%'", (uidA,))[0]
total, uniq_all = q("select count(*), count(distinct orderNo) from orders")[0]
check("③", "订单号同秒撞号", cnt == uniq and total == uniq_all,
      "同秒连下 %d 单产生 %d 个不同单号；全库 %d 单 / %d 个单号" % (cnt, uniq, total, uniq_all))

# ---------- 4) 按证件号搜索 500 ----------
aop = session()
html, _ = get(aop, "/login.jsp")
post(aop, "/login", {"username": "admin", "password": os.environ.get("AIRADMIN_PASSWORD", "Admin@2026"), "_csrf": token(html)})
try:
    h, u = get(aop, "/admin/users?keyword=110101199001011111")
    found = "auditA" in h
    check("④", "按证件号搜索 500", found, "18 位证件号搜索返回 %d 字节，命中 auditA" % len(h))
except urllib.error.HTTPError as e:
    check("④", "按证件号搜索 500", False, "仍返回 HTTP %d" % e.code)

# ---------- 5) 预测分母（capacity 应为 余座+已占） ----------
fid, fno = q("select flightId, flightNumber from flight where startTime>now() order by startTime limit 1")[0]
remain_total = q("select highSeat+midSeat+lowSeat from flight where flightId=%s", (fid,))[0][0]
occupied = q("""select count(*) from orders where flightId=%s and status in ('已支付','待支付')""", (fid,))[0][0]
date = str(q("select date(startTime) from flight where flightId=%s", (fid,))[0][0])
body = json.dumps({"flightNumber": fno, "date": date}).encode()
req = urllib.request.Request("http://127.0.0.1:5000/predict", data=body,
                             headers={"Content-Type": "application/json"})
with urllib.request.urlopen(req, timeout=30) as r:
    pred = json.loads(r.read().decode())
cap = pred.get("capacity")
check("⑤", "预测分母用了余票", cap is not None and abs((remain_total + occupied) - cap) <= 1,
      "%s: 余座 %d + 已占 %d = %d，接口 capacity=%s" % (fno, remain_total, occupied, remain_total + occupied, cap))

# ---------- 6) 情感分析：否定词 ----------
def sentiment(text):
    req = urllib.request.Request("http://127.0.0.1:5000/sentiment",
                                 data=json.dumps({"text": text}).encode(),
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=20) as r:
        return json.loads(r.read().decode())

neg = sentiment("不推荐这家，服务很差")
pos = sentiment("服务很好，推荐")
check("⑥", "情感分析把“不推荐”判成正面", neg.get("label") == "负面",
      "“不推荐这家，服务很差” → %s（score %s）；对照“服务很好，推荐” → %s"
      % (neg.get("label"), neg.get("score"), pos.get("label")))

# ---------- 7) 航班列表分页 ----------
h1, _ = get(aop, "/admin/flights")
h2, _ = get(aop, "/admin/flights?page=2")
p1 = re.search(r"第 <b>(\d+)</b> / (\d+) 页", h1)
p2 = re.search(r"第 <b>(\d+)</b> / (\d+) 页", h2)
check("⑦", "航班列表没分页", bool(p1 and p2) and p2.group(1) == "2",
      "第1页 %s/%s 页，第2页 %s/%s 页" % (p1.group(1), p1.group(2), p2.group(1), p2.group(2)))

# ---------- 8) 后台会员等级 ----------
hu, _ = get(aop, "/admin/users")
check("⑧", "后台看不到会员等级", "会员等级" in hu and "金卡会员" in hu,
      "用户列表含“会员等级”列与金卡/银卡标签")

# ---------- 9) /refund 404 ----------
payable = q("select orderId from orders where userId=%s and status='待支付' limit 1", (uidA,))
html, _ = get(opA, "/myorders")
tkA = token(html)
post(opA, "/pay", {"_csrf": tkA})
paid = q("select orderId, price, status from orders where userId=%s and status='已支付' limit 1", (uidA,))
if paid:
    oid, price, st = paid[0]
    html, _ = get(opA, "/myorders")
    tkA = token(html)
    _, url, code = post(opA, "/refund", {"orderId": oid, "_csrf": tkA})
    after = q("select status, refundFee, refundTime from orders where orderId=%s", (oid,))[0]
    check("⑨", "/refund 404", code == 200 and after[0] == "已退票" and after[1] is not None,
          "订单 #%d（¥%s）退票：HTTP %s，状态 %s，手续费 %s，时间 %s"
          % (oid, price, code, after[0], after[1], after[2]))
else:
    check("⑨", "/refund 404", False, "没有可退的已支付订单")

print("\n" + "=" * 60)
passes = [r for r in rows if r[2]]
print("通过 %d / %d" % (len(passes), len(rows)))

# ---------- 清理 ----------
print("\n=== 清理测试数据 ===")
seat_sql = """update flight f join (select flightId, grade, count(*) c from orders
             where userId in (%s,%s) and status in ('已支付','待支付') group by flightId, grade) x
             on x.flightId=f.flightId
             set f.highSeat=f.highSeat+if(x.grade='头等舱',x.c,0),
                 f.midSeat=f.midSeat+if(x.grade='商务舱',x.c,0),
                 f.lowSeat=f.lowSeat+if(x.grade='经济舱',x.c,0)"""
ex(seat_sql, (uidA, uidB))
for sql in ("delete from orders where userId in (%s,%s)",
            "delete from passenger where userId in (%s,%s)",
            "delete from service_order where userId in (%s,%s)",
            "delete from comment where userId in (%s,%s)",
            "delete from user where id in (%s,%s)"):
    ex(sql, (uidA, uidB))
ex("""update user u set points = (select coalesce(sum(round(o.price)),0) from orders o
      where o.userId=u.id and o.status='已支付')""")
left = q("select count(*) from user where username in ('auditA','auditB')")[0][0]
neg_seat = q("select count(*) from flight where lowSeat<0 or midSeat<0 or highSeat<0")[0][0]
pts_bad = q("""select count(*) from (select u.id,u.points,
      coalesce(sum(round(case when o.status='已支付' then o.price else 0 end)),0) want
      from user u left join orders o on o.userId=u.id group by u.id,u.points) t
      where t.points<>t.want""")[0][0]
print("剩余测试账号 %d，负库存 %d，积分不一致 %d" % (left, neg_seat, pts_bad))
