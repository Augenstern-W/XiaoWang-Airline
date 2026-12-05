# -*- coding: utf-8 -*-
"""补单：把差额补齐到目标单量，并记录每单失败的真实原因（页面提示文案）"""
import http.cookiejar
import json
import random
import re
import sys
import time
import urllib.parse
import urllib.request

import pymysql

BASE = "http://127.0.0.1:8082/AirTicketWeb"
_sys_path = __import__('os').path.dirname(__import__('os').path.abspath(__file__))
if _sys_path not in __import__('sys').path:
    __import__('sys').path.insert(0, _sys_path)
from _dbcfg import load as _load_db
DB = _load_db()
SURNAME = "赵钱孙李周吴郑王冯陈褚卫蒋沈韩杨朱秦尤许何吕施张孔曹严华金魏陶姜"
GIVEN = "伟芳娜敏静秀丽强磊军洋勇艳杰娟涛明超秀霞平刚桂英华玉兰"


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


def opener():
    cj = http.cookiejar.CookieJar()
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))


def post(op, path, data):
    body = urllib.parse.urlencode(data).encode("utf-8")
    req = urllib.request.Request(BASE + path, data=body,
                                 headers={"Content-Type": "application/x-www-form-urlencoded"})
    with op.open(req, timeout=30) as r:
        return r.read().decode("utf-8", "ignore"), r.geturl()


def reason_of(html):
    m = re.search(r'alert-danger[^>]*>([^<]+)', html)
    if m:
        return m.group(1).strip()
    if "已售完" in html or "售罄" in html:
        return "该舱位已售完"
    return "未知"


def main(target_new=500, already_new=445):
    need = max(0, target_new - already_new)
    print("需要补单:", need)
    flights = q("select flightId, flightNumber, startCity, endCity, highSeat, midSeat, lowSeat "
                "from flight where startTime>now() and (highSeat+midSeat+lowSeat)>0")
    flights = [dict(fid=int(r[0]), no=r[1], sc=r[2], ec=r[3], high=int(r[4]), mid=int(r[5]), low=int(r[6]))
               for r in flights]
    users = [(r[0], r[1]) for r in q("select id, username from user where username like %s order by id", ("sim%",))]
    rnd = random.Random(20261205)
    ok = 0
    fails = {}
    i = 0
    while ok < need and i < need * 6:
        i += 1
        uid, uname = users[i % len(users)]
        f = rnd.choice(flights)
        if f["low"] <= 0 and f["mid"] <= 0 and f["high"] <= 0:
            continue
        r = rnd.random()
        grade = "经济舱" if r < 0.75 else ("商务舱" if r < 0.95 else "头等舱")
        key = {"经济舱": "low", "商务舱": "mid", "头等舱": "high"}[grade]
        if f[key] <= 0:
            grade = "经济舱" if f["low"] > 0 else ("商务舱" if f["mid"] > 0 else "头等舱")
            key = {"经济舱": "low", "商务舱": "mid", "头等舱": "high"}[grade]
            if f[key] <= 0:
                continue
        name = rnd.choice(SURNAME) + rnd.choice(GIVEN) + (rnd.choice(GIVEN) if rnd.random() < 0.4 else "")
        idc = "".join(rnd.choice("0123456789") for _ in range(17)) + rnd.choice("0123456789X")
        phone = "13" + "".join(rnd.choice("0123456789") for _ in range(9))
        op = opener()
        post(op, "/login", {"username": uname, "password": "Demo@2026"})
        html, url = post(op, "/book", {"flightId": f["fid"], "grade": grade, "passengerName": name,
                                       "idCard": idc, "contactPhone": phone})
        if "/myorders" in url:
            post(op, "/pay", {})
            ok += 1
            f[key] -= 1
        else:
            why = reason_of(html)
            fails[why] = fails.get(why, 0) + 1
            time.sleep(0.05)
        if ok % 20 == 0 and ok:
            print("  已补", ok, "单")
    print("补单完成:", ok, "单；失败原因分布:", json.dumps(fails, ensure_ascii=False))
    print("当前订单总数:", q("select count(*) from orders")[0][0])
    print("当前用户数:", q("select count(*) from user")[0][0])


if __name__ == "__main__":
    main()
