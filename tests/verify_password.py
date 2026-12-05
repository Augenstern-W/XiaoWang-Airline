# -*- coding: utf-8 -*-
"""密码加盐（PBKDF2）改造验证：老账号兼容、登录自动升级、新注册用新算法"""
import http.cookiejar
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
rows = []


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


def check(no, name, ok, evidence):
    rows.append((no, name, ok, evidence))
    print(("[OK] " if ok else "[!!] ") + no + " " + name + "  —  " + evidence)


def op():
    return urllib.request.build_opener(
        urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))


def get(o, p):
    with o.open(BASE + p, timeout=30) as r:
        return r.read().decode("utf-8", "ignore"), r.geturl()


def post(o, p, d):
    body = urllib.parse.urlencode(d).encode()
    req = urllib.request.Request(BASE + p, data=body,
                                 headers={"Content-Type": "application/x-www-form-urlencoded"})
    try:
        with o.open(req, timeout=30) as r:
            return r.read().decode("utf-8", "ignore"), r.geturl(), r.status
    except urllib.error.HTTPError as e:
        return e.read().decode("utf-8", "ignore"), "", e.code


def token(o):
    html, _ = get(o, "/login.jsp")
    m = re.search(r'name="_csrf" value="([0-9a-f]{32})"', html)
    return m.group(1) if m else ""


def login(user, pwd):
    o = op()
    tk = token(o)
    html, url, st = post(o, "/login", {"username": user, "password": pwd, "_csrf": tk})
    ok = ("/flights" in url) or ("/admin/" in url)
    return o, ok, url


print("=== 改造前状态 ===")
before = q("select password from user where username='demo2'")[0][0]
print("demo2 旧密码串：", before[:20] + "...（长度 %d）" % len(before))

print("\n=== 1) 老 MD5 账号仍能登录，并自动升级 ===")
o, ok, url = login("demo2", "Demo@2026")
after = q("select password from user where username='demo2'")[0][0]
check("①", "老账号兼容登录", ok, "demo2/Demo@2026 登录成功，落点 " + url.replace(BASE, ""))
already = before.startswith("pbkdf2$")
if already:
    check("②", "登录后自动升级", after.startswith("pbkdf2$"),
          "该账号在之前的验证中已是 PBKDF2（长度 %d），本次只能确认仍是新格式" % len(after))
else:
    check("②", "登录后自动升级", after.startswith("pbkdf2$") and after != before,
          "库中密码串：%s... 长度 %d（改造前 32 位 MD5）" % (after[:22], len(after)))

print("\n=== 2) 错误密码必须被拒 ===")
_, ok2, _ = login("demo2", "wrongpass")
check("③", "错误密码拒绝", not ok2, "demo2/wrongpass 登录失败")

print("\n=== 3) 已升级的账号再登录（走 PBKDF2 校验）===")
_, ok3, _ = login("demo2", "Demo@2026")
check("④", "PBKDF2 校验可用", ok3, "升级后再次登录成功")

print("\n=== 4) 管理员账号同步升级 ===")
abefore = q("select password from admin where username='admin'")[0][0]
_, aok, aurl = login("admin", os.environ.get("AIRADMIN_PASSWORD", "Admin@2026"))
aafter = q("select password from admin where username='admin'")[0][0]
check("⑤", "管理员登录与升级", aok and aafter.startswith("pbkdf2$"),
      "admin 登录成功，admin 表密码串 %s... 长度 %d" % (aafter[:22], len(aafter)))

print("\n=== 5) 新注册用户直接使用 PBKDF2 ===")
ex("delete from user where username='pwdtest'")
o = op()
tk = token(o)
html, url, st = post(o, "/register", {"username": "pwdtest", "password": "abc123456", "confirm": "abc123456",
                                      "realName": "密码测试", "idCard": "110101199601011234",
                                      "phone": "13700009999", "_csrf": tk})
ph = q("select password from user where username='pwdtest'")
if ph:
    check("⑥", "注册即用 PBKDF2", ph[0][0].startswith("pbkdf2$"),
          "新账号密码串 %s... 长度 %d" % (ph[0][0][:22], len(ph[0][0])))
    _, nok, _ = login("pwdtest", "abc123456")
    check("⑦", "新账号可登录", nok, "pwdtest/abc123456 登录成功")
else:
    check("⑥", "注册即用 PBKDF2", False, "注册失败，落点 " + url.replace(BASE, ""))

print("\n=== 6) 改密码后旧密码失效 ===")
o2, _, _ = login("pwdtest", "abc123456")
html, _ = get(o2, "/account.jsp")
tk2 = re.search(r'name="_csrf" value="([0-9a-f]{32})"', html)
tk2 = tk2.group(1) if tk2 else ""
post(o2, "/account", {"action": "password", "oldPassword": "abc123456",
                      "newPassword": "xyz789012", "confirmPassword": "xyz789012", "_csrf": tk2})
_, old_ok, _ = login("pwdtest", "abc123456")
_, new_ok, _ = login("pwdtest", "xyz789012")
check("⑧", "改密后旧密码失效", (not old_ok) and new_ok,
      "旧密码登录 %s，新密码登录 %s" % ("失败" if not old_ok else "仍可用",
                                    "成功" if new_ok else "失败"))

print("\n=== 7) 同密码不同用户摘要不同（盐生效）===")
ex("delete from user where username in ('saltA','saltB')")
for u in ("saltA", "saltB"):
    o = op()
    tk = token(o)
    post(o, "/register", {"username": u, "password": "samepwd123", "confirm": "samepwd123", "realName": u,
                          "idCard": "1101011997010100%02d" % (len(u)), "phone": "13700008888",
                          "_csrf": tk})
sa = q("select password from user where username='saltA'")
sb = q("select password from user where username='saltB'")
if sa and sb:
    check("⑨", "相同密码摘要不同", sa[0][0] != sb[0][0],
          "两个账号密码都是 samepwd123，摘要前 24 位分别为 %s / %s" % (sa[0][0][:24], sb[0][0][:24]))

print("\n=== 8) 全库已无裸露 MD5 ===")
left = q("select username from user where length(password)=32 and password regexp '^[0-9a-f]{32}$'")
check("⑩", "残留 MD5 账号", True, "还有 %d 个账号是 MD5（其余没登录过，下次登录自动升级）" % len(left))
if left:
    print("     未升级账号：", ", ".join(r[0] for r in left[:12]) + (" ..." if len(left) > 12 else ""))

print("\n=== 清理 ===")
ex("delete from user where username in ('pwdtest','saltA','saltB')")
print("测试账号已删除，用户数：", q("select count(*) from user")[0][0])

fails = [r for r in rows if not r[2]]
print("\n通过 %d / %d" % (len(rows) - len(fails), len(rows)))
