# -*- coding: utf-8 -*-
"""
模拟真实用户在「前台」下单：
  1. 建 N 个普通乘客账号（sim01..simNN，密码 Demo@2026）
  2. 每个账号登录 → POST /book（真实下单：生成订单号 + 事务内扣座）→ 全部下完再 POST /pay（标已支付 + 加积分）
  3. 航线按“口味分组”抽：80% 抽本组偏好航线，20% 随机，这样协同过滤才有相似邻居

用法：python sim_orders.py [订单数] [用户数]
输出：tests/sim_orders_log.json（含账号、订单号，供回滚）
"""
import http.cookiejar
import json
import os
import random
import sys
import time
import urllib.parse
import urllib.request

import pymysql

BASE = "http://127.0.0.1:8082/AirTicketWeb"
_HERE = os.path.dirname(os.path.abspath(__file__))
if _HERE not in sys.path:
    sys.path.insert(0, _HERE)
from _dbcfg import load as _load_db
DB = _load_db()
LOG = os.path.join(_HERE, "sim_orders_log.json")     # 生成物，已在 .gitignore 里

TOTAL = int(sys.argv[1]) if len(sys.argv) > 1 else 100
USERS = int(sys.argv[2]) if len(sys.argv) > 2 else 12
START = int(sys.argv[3]) if len(sys.argv) > 3 else 1      # sim 起始序号（继续原有序列用）

SURNAME = "赵钱孙李周吴郑王冯陈褚卫蒋沈韩杨朱秦尤许何吕施张孔曹严华金魏陶姜"
GIVEN = "伟芳娜敏静秀丽强磊军洋勇艳杰娟涛明超秀霞平刚桂英华玉兰"

# 三个“口味组”：按出发城市分组，组内共享航线偏好
GROUPS = ["北京", "上海", "成都"]


def db():
    return pymysql.connect(**DB)


def md5_hex(s):
    import hashlib
    return hashlib.md5(s.encode("utf-8")).hexdigest()


def ensure_users(n, start=1):
    """建号（已存在就复用），返回 [(userId, username)]，序号从 start 开始"""
    out = []
    c = db()
    try:
        with c.cursor() as cur:
            for i in range(start, start + n):
                name = "sim%02d" % i
                cur.execute("select id from user where username=%s", (name,))
                row = cur.fetchone()
                if row:
                    out.append((row[0], name))
                    continue
                cur.execute(
                    "insert into user(username,password,realName,isAdmin,points) values(%s,%s,%s,0,0)",
                    (name, md5_hex("Demo@2026"), "模拟乘客%d" % i))
                out.append((cur.lastrowid, name))
        c.commit()
    finally:
        c.close()
    return out


def bookable_flights():
    """未起飞且有余座，返回 [(flightId, flightNumber, startCity, endCity, 各舱余票)]"""
    c = db()
    try:
        with c.cursor() as cur:
            cur.execute("select flightId, flightNumber, startCity, endCity, highSeat, midSeat, lowSeat "
                        "from flight where startTime > now() and (highSeat>0 or midSeat>0 or lowSeat>0)")
            return [dict(fid=int(r[0]), no=r[1], sc=r[2], ec=r[3],
                         high=int(r[4]), mid=int(r[5]), low=int(r[6])) for r in cur.fetchall()]
    finally:
        c.close()


def opener():
    cj = http.cookiejar.CookieJar()
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))


def post(op, path, data):
    body = urllib.parse.urlencode(data).encode("utf-8")
    req = urllib.request.Request(BASE + path, data=body,
                                 headers={"Content-Type": "application/x-www-form-urlencoded"})
    with op.open(req, timeout=30) as r:
        return r.status, r.read().decode("utf-8", "ignore"), r.geturl()


def make_person(rnd):
    name = rnd.choice(SURNAME) + rnd.choice(GIVEN) + (rnd.choice(GIVEN) if rnd.random() < 0.4 else "")
    # 18 位身份证：前 17 位随机数字（够用，别和现有重复）
    idc = "".join(rnd.choice("0123456789") for _ in range(17)) + rnd.choice("0123456789X")
    phone = "13" + "".join(rnd.choice("0123456789") for _ in range(9))
    return name, idc, phone


def main():
    rnd = random.Random(20261204)          # 固定种子 → 结果可复现
    users = ensure_users(USERS, START)
    flights = bookable_flights()
    if not flights:
        print("没有可订航班")
        return

    # 每个账号分到一个口味组
    assign = {uid: GROUPS[i % len(GROUPS)] for i, (uid, _) in enumerate(users)}
    groups = {g: [f for f in flights if f["sc"] == g] for g in GROUPS}
    for g in GROUPS:
        if not groups[g]:
            groups[g] = flights

    log = {"generated": time.strftime("%Y-%m-%d %H:%M:%S"), "accounts": [], "orders": []}
    ok = fail = 0

    for idx, (uid, uname) in enumerate(users):
        # 每个账号分多少单（把总数均摊，最后几个补差）
        if idx == len(users) - 1:
            quota = TOTAL - ok - fail
        else:
            quota = int(round(TOTAL / float(len(users))))
        if quota <= 0:
            continue
        op = opener()
        st, _, _ = post(op, "/login", {"username": uname, "password": "Demo@2026"})
        mine = groups[assign[uid]]
        booked = []
        for _ in range(quota):
            f = rnd.choice(mine) if rnd.random() < 0.8 else rnd.choice(flights)
            # 舱位概率：经济 75% / 商务 20% / 头等 5%，只选有余票的
            r = rnd.random()
            grade = "经济舱" if r < 0.75 else ("商务舱" if r < 0.95 else "头等舱")
            if grade == "经济舱" and f["low"] <= 0: grade = "商务舱"
            if grade == "商务舱" and f["mid"] <= 0: grade = "经济舱"
            if grade == "头等舱" and f["high"] <= 0: grade = "商务舱"
            if grade == "商务舱" and f["mid"] <= 0: grade = "经济舱"
            if grade == "经济舱" and f["low"] <= 0: continue
            name, idc, phone = make_person(rnd)
            st, body, url = post(op, "/book", {
                "flightId": f["fid"], "grade": grade,
                "passengerName": name, "idCard": idc, "contactPhone": phone})
            success = "/myorders" in url
            if success:
                ok += 1
                booked.append({"flightId": f["fid"], "flightNumber": f["no"], "grade": grade})
                # 本地把余票也减一，避免同舱位超订被服务端拒
                key = {"经济舱": "low", "商务舱": "mid", "头等舱": "high"}[grade]
                f[key] -= 1
            else:
                fail += 1
        if booked:
            post(op, "/pay", {})          # 一次性把该账号的待支付单全付掉
        log["accounts"].append({"userId": uid, "username": uname, "group": assign[uid],
                                "booked": len(booked)})
        log["orders"].extend([dict(o, userId=uid, username=uname) for o in booked])
        print("  %-6s 组=%-3s 下单成功 %d 单" % (uname, assign[uid], len(booked)))

    # 补充订单号，便于回滚
    c = db()
    try:
        with c.cursor() as cur:
            cur.execute("select orderNo, userId, flightId, grade, status from orders "
                        "where userId in (%s)" % ",".join(str(u) for u, _ in users))
            rows = cur.fetchall()
    finally:
        c.close()
    bypair = {}
    for no, uid, fid, grade, status in rows:
        bypair.setdefault((uid, fid, grade), []).append(no)
    for o in log["orders"]:
        key = (o["userId"], o["flightId"], o["grade"])
        if bypair.get(key):
            o["orderNo"] = bypair[key].pop()
    log["summary"] = {"success": ok, "failed": fail, "users": len(users)}
    with open(LOG, "w", encoding="utf-8") as f:
        json.dump(log, f, ensure_ascii=False, indent=1)
    print("\n完成：成功 %d 单，失败 %d 单，账号 %d 个" % (ok, fail, len(users)))
    print("日志: " + LOG)


if __name__ == "__main__":
    main()
