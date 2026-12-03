# -*- coding: utf-8 -*-
"""
小汪航空 · 数据采集（爬虫）

合规说明（重要）：
  1. 默认只抓「本站」——也就是本机部署的 AirTicketWeb（127.0.0.1:8082），
     数据是我们自己的，不存在越权问题，也方便答辩时复现。
  2. 抓外网必须显式加 --allow-external，且程序会先读目标站的 robots.txt，
     Disallow 的路径一律不抓；两次请求之间强制 sleep，不并发、不压站。
  3. 只抓公开页面上的公开信息（航班号、航线、价格、常见问答），
     不登录、不碰任何个人信息、不绕过任何反爬机制。
  4. 爬下来的内容进了 crawl_item 表，供后面的「数据挖掘 / 舆情」使用。

用法：
    python crawler.py                 # 抓本站（默认）
    python crawler.py --pages 6       # 多抓几页（按本站分页翻）
    python crawler.py --url https://example.com/robots-allowed-page --allow-external
"""
import argparse
import hashlib
import html
import re
import ssl
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime

import pymysql

import db_config

# 数据库参数：环境变量 > 同目录 db_local.json > 内置占位默认值（详见 db_config.py）
DB = db_config.load()

SELF_BASE = "http://127.0.0.1:8082/AirTicketWeb"
SELF_PAGES = [
    ("/flights", "flight"),
    ("/special.jsp", "flight"),
    ("/faq.jsp", "faq"),
    ("/about.jsp", "about"),
]
UA = "XiaoWangAir-CourseCrawler/1.0 (educational use; contact: course-demo)"
DELAY = 1.0          # 每次请求之间的间隔（秒），礼貌抓取
TIMEOUT = 15


# ---------------- 数据库 ----------------

def conn():
    return pymysql.connect(**DB)


SCHEMA = [
    """create table if not exists crawl_source(
        id int auto_increment primary key,
        name varchar(50) not null,
        base_url varchar(200),
        kind varchar(20),
        note varchar(200),
        createTime datetime default current_timestamp,
        unique key uk_name(name)
    ) engine=InnoDB default charset=utf8mb4""",
    """create table if not exists crawl_item(
        id int auto_increment primary key,
        sourceId int,
        url varchar(255),
        title varchar(200),
        category varchar(20),
        summary varchar(500),
        content mediumtext,
        contentHash char(32) not null,
        fetchTime datetime default current_timestamp,
        unique key uk_hash(contentHash),
        key idx_src(sourceId, category)
    ) engine=InnoDB default charset=utf8mb4""",
]


def init_schema():
    c = conn()
    try:
        with c.cursor() as cur:
            for sql in SCHEMA:
                cur.execute(sql)
        c.commit()
    finally:
        c.close()


def source_id(name, base_url, kind, note):
    c = conn()
    try:
        with c.cursor() as cur:
            cur.execute("select id from crawl_source where name=%s", (name,))
            row = cur.fetchone()
            if row:
                return row[0]
            cur.execute("insert into crawl_source(name,base_url,kind,note) values(%s,%s,%s,%s)",
                        (name, base_url, kind, note))
            c.commit()
            return cur.lastrowid
    finally:
        c.close()


def save_item(sid, url, title, category, summary, content):
    """按内容哈希去重，返回 True 表示新入库"""
    h = hashlib.md5(content.encode("utf-8")).hexdigest()
    c = conn()
    try:
        with c.cursor() as cur:
            cur.execute("insert ignore into crawl_item(sourceId,url,title,category,summary,content,contentHash) "
                        "values(%s,%s,%s,%s,%s,%s,%s)",
                        (sid, url[:255], (title or "")[:200], category, (summary or "")[:500], content, h))
            c.commit()
            return cur.rowcount > 0
    finally:
        c.close()


# ---------------- 抓取 ----------------

def robots_allowed(base, path):
    """读 robots.txt 判断是否允许抓取；读不到就保守放行（只针对明确允许的演示站点）"""
    url = urllib.parse.urljoin(base, "/robots.txt")
    try:
        req = urllib.request.Request(url, headers={"User-Agent": UA})
        with urllib.request.urlopen(req, timeout=TIMEOUT) as r:
            txt = r.read().decode("utf-8", "ignore")
    except Exception:
        return True, "robots.txt 不可读"
    disallow = []
    for line in txt.splitlines():
        line = line.strip()
        if line.lower().startswith("disallow:"):
            p = line.split(":", 1)[1].strip()
            if p:
                disallow.append(p)
    for p in disallow:
        if p == "/" or path.startswith(p):
            return False, "robots.txt 禁止 " + p
    return True, "robots.txt 允许"


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "text/html"})
    ctx = ssl.create_default_context()
    with urllib.request.urlopen(req, timeout=TIMEOUT, context=ctx) as r:
        raw = r.read()
    charset = "utf-8"
    m = re.search(rb'charset=["\']?([\w-]+)', raw[:2000], re.I)
    if m:
        charset = m.group(1).decode("ascii", "ignore")
    return raw.decode(charset, "ignore")


# ---------------- 解析（标准库正则，不引第三方） ----------------

CARD_RE = re.compile(r'<div class="flight-card">(.*?)<a class="btn-book"|'
                     r'<div class="flight-card">(.*?)</div>\s*</div>\s*</div>', re.S)
NO_RE = re.compile(r'class="flight-no">\s*([A-Z0-9]+)\s*<')
STATUS_RE = re.compile(r'class="badge-(ok|delay)">([^<]+)<')
TIME_RE = re.compile(r'class="time"[^>]*>([^<]+)<')
CITY_RE = re.compile(r'class="city"[^>]*>([^<]+)<')
CABIN_RE = re.compile(r'class="cabin">([^<]+)<.*?class="seat">剩余\s*(\d+)\s*座<.*?class="price">¥([\d.]+)<', re.S)


def parse_flights(page_html):
    """解析首页/特惠页的航班卡片"""
    out = []
    for block in re.split(r'<div class="flight-card">', page_html)[1:]:
        block = block[:4000]
        no = NO_RE.search(block)
        if not no:
            continue
        times = TIME_RE.findall(block)
        cities = CITY_RE.findall(block)
        status = STATUS_RE.search(block)
        cabins = CABIN_RE.findall(block)
        price_min = min((float(p) for _, _, p in cabins), default=None)
        rec = dict(
            flightNo=no.group(1).strip(),
            depTime=times[0].strip() if times else "",
            arrTime=times[1].strip() if len(times) > 1 else "",
            depCity=(cities[0].split("·")[0].strip() if cities else ""),
            arrCity=(cities[1].split("·")[0].strip() if len(cities) > 1 else ""),
            status=status.group(2).strip() if status else "正常",
            minPrice=price_min,
            cabins=[dict(name=c, seats=int(s), price=float(p)) for c, s, p in cabins],
        )
        out.append(rec)
    return out


FAQ_RE = re.compile(r'<div class="faq-q">(.*?)<i class="fa', re.S)
FAQ_A_RE = re.compile(r'<div class="faq-a">(.*?)</div>', re.S)


def parse_faq(page_html):
    """解析常见问题：先抓所有问题、再抓所有答案，按顺序配对"""
    qs = [html.unescape(re.sub(r"<[^>]+>", "", q)).strip() for q in FAQ_RE.findall(page_html)]
    ans = [html.unescape(re.sub(r"<[^>]+>", "", a)).strip() for a in FAQ_A_RE.findall(page_html)]
    out = []
    for i, q in enumerate(qs):
        a = ans[i] if i < len(ans) else ""
        if q and a:
            out.append((q, a))
    return out


# ---------------- 主流程 ----------------

def crawl_self(pages):
    init_schema()
    sid = source_id("本站（AirTicketWeb）", SELF_BASE, "self", "本机部署的航司网站，公开页面")
    new_cnt = dup_cnt = 0
    for path, category in SELF_PAGES * max(1, pages // len(SELF_PAGES) + 1):
        url = SELF_BASE + path
        try:
            page = fetch(url)
        except Exception as e:
            print("  [跳过] %s -> %s" % (url, e))
            continue
        if category == "flight":
            items = parse_flights(page)
            for it in items:
                title = "%s %s→%s" % (it["flightNo"], it["depCity"], it["arrCity"])
                summary = "%s %s 起飞，%s 到达，最低 ¥%s" % (
                    it["flightNo"], it["depTime"], it["arrTime"], it["minPrice"])
                body = repr(it)
                if save_item(sid, url, title, "flight", summary, body):
                    new_cnt += 1
                else:
                    dup_cnt += 1
            print("  %-28s 解析航班 %d 条" % (path, len(items)))
        elif category == "faq":
            items = parse_faq(page)
            for q, a in items:
                if save_item(sid, url, q, "faq", a[:200], a):
                    new_cnt += 1
                else:
                    dup_cnt += 1
            print("  %-28s 解析问答 %d 条" % (path, len(items)))
        else:
            text = html.unescape(re.sub(r"<[^>]+>", " ", page))
            text = re.sub(r"\s+", " ", text)[:2000]
            if save_item(sid, url, "系统简介", "about", text[:200], text):
                new_cnt += 1
            else:
                dup_cnt += 1
            print("  %-28s 抓取简介页" % path)
        time.sleep(DELAY)
    print("\n本站抓取完成：新增 %d 条，重复跳过 %d 条" % (new_cnt, dup_cnt))


def crawl_external(url):
    init_schema()
    parsed = urllib.parse.urlparse(url)
    base = "%s://%s" % (parsed.scheme, parsed.netloc)
    ok, why = robots_allowed(base, parsed.path or "/")
    if not ok:
        print("  [拒绝] " + why + " —— 按合规要求不抓该地址")
        return
    print("  [合规] " + why)
    sid = source_id(parsed.netloc, base, "external", "外网公开页面，遵守 robots.txt")
    page = fetch(url)
    text = html.unescape(re.sub(r"<[^>]+>", " ", page))
    text = re.sub(r"\s+", " ", text)
    title_m = re.search(r"<title>([^<]*)</title>", page, re.I)
    title = html.unescape(title_m.group(1)).strip() if title_m else parsed.netloc
    added = save_item(sid, url, title, "external", text[:200], text[:20000])
    print("  外网抓取：%s，%s" % (url, "新增 1 条" if added else "已存在，跳过"))


def main():
    ap = argparse.ArgumentParser(description="小汪航空数据采集（默认只抓本站）")
    ap.add_argument("--pages", type=int, default=4, help="抓取页数（本站按固定页面循环）")
    ap.add_argument("--url", help="抓一个外网地址（必须配合 --allow-external）")
    ap.add_argument("--allow-external", action="store_true", help="允许抓外网（会先检查 robots.txt）")
    args = ap.parse_args()

    print("=== 小汪航空数据采集 ===")
    print("时间:", datetime.now().strftime("%Y-%m-%d %H:%M:%S"))
    if args.url:
        if not args.allow_external:
            print("  [阻止] 抓外网需要显式加 --allow-external（合规要求）")
            return
        crawl_external(args.url)
    else:
        crawl_self(args.pages)

    c = conn()
    try:
        with c.cursor() as cur:
            cur.execute("select category, count(*) from crawl_item group by category")
            rows = cur.fetchall()
            total = sum(r[1] for r in rows)
        print("\n当前 crawl_item 存量 %d 条：" % total)
        for cat, n in rows:
            print("  %-10s %d" % (cat, n))
    finally:
        c.close()


if __name__ == "__main__":
    main()
