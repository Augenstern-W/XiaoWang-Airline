# -*- coding: utf-8 -*-
"""
小汪航空 · 数据挖掘（描述性统计 + 用户聚类）

两点说明（答辩要讲清楚）：
  1. 描述性统计用的是**真实业务数据**（orders / flight / user 表），结论可以直接解释。
  2. 用户聚类是**演示算法流程**：样本只有十几个用户，簇的意义有限，
     所以每个簇都会自动生成一句画像说明，而不是硬套"高价值客户"这种结论。

不依赖 numpy / sklearn，纯标准库实现，方便在没有科学计算环境的机器上跑。
"""
import math

import pymysql

import db_config

# 数据库参数：环境变量 > 同目录 db_local.json > 内置占位默认值（详见 db_config.py）
DB = db_config.load()


def conn():
    return pymysql.connect(**DB)


def q(sql, args=None):
    c = conn()
    try:
        with c.cursor() as cur:
            cur.execute(sql, args or ())
            return cur.fetchall()
    finally:
        c.close()


# ---------------- 描述性统计 ----------------

def overview():
    rows = q("select status, count(*) c, coalesce(sum(price),0) s from orders group by status")
    by_status = [dict(status=r[0] or "未知", count=int(r[1]), amount=round(float(r[2]), 2)) for r in rows]
    total = sum(r["count"] for r in by_status)
    paid = [r for r in by_status if r["status"] == "已支付"]
    paid_cnt = paid[0]["count"] if paid else 0
    paid_amt = paid[0]["amount"] if paid else 0
    users = q("select count(*) from user")[0][0]
    flights = q("select count(*) from flight")[0][0]
    crawl = q("select category, count(*) from crawl_item group by category")
    return dict(
        users=int(users), flights=int(flights), orders=total,
        paidOrders=paid_cnt, paidAmount=round(paid_amt, 2),
        avgPrice=round(paid_amt / paid_cnt, 2) if paid_cnt else 0,
        byStatus=by_status,
        crawl=[dict(category=r[0], count=int(r[1])) for r in crawl],
    )


def route_heat(limit=8):
    """航线热度：按成交单量排序，同时给出金额与平均票价"""
    rows = q("""select f.startCity, f.endCity, count(*) c, sum(o.price) amt
                from orders o join flight f on f.flightId=o.flightId
                where o.status='已支付'
                group by f.startCity, f.endCity order by c desc, amt desc limit %s""", (limit,))
    out = [dict(route="%s→%s" % (r[0], r[1]), count=int(r[2]),
                amount=round(float(r[3]), 0), avg=round(float(r[3]) / int(r[2]), 0)) for r in rows]
    return out


def cabin_share():
    rows = q("""select grade, count(*) c, sum(price) amt from orders
                where status='已支付' group by grade order by c desc""")
    total = sum(int(r[1]) for r in rows) or 1
    amt_total = sum(float(r[2]) for r in rows) or 1
    return [dict(cabin=r[0] or "未知", count=int(r[1]),
                 share=round(int(r[1]) * 100.0 / total, 1),
                 amount=round(float(r[2]), 0),
                 amountShare=round(float(r[2]) * 100.0 / amt_total, 1),
                 avg=round(float(r[2]) / int(r[1]), 0)) for r in rows]


def refund_analysis():
    """退票率：整体 + 按舱位 + 按提前天数分档"""
    def rate(rows):
        out = []
        for label, total, refunded in rows:
            total = int(total) or 0
            out.append(dict(label=label, total=total, refunded=int(refunded),
                            rate=round(int(refunded) * 100.0 / total, 1) if total else 0))
        return out

    overall = rate(q("""select '全部订单', count(*), sum(case when status='已退票' then 1 else 0 end)
                        from orders"""))
    by_cabin = rate(q("""select grade, count(*), sum(case when status='已退票' then 1 else 0 end)
                         from orders group by grade order by count(*) desc"""))
    # 提前购票天数分档：用 flight.startTime - orderDate
    by_advance = rate(q("""select case
                    when timestampdiff(day, o.orderDate, f.startTime) < 1 then '起飞前 <1 天'
                    when timestampdiff(day, o.orderDate, f.startTime) < 3 then '1–3 天'
                    when timestampdiff(day, o.orderDate, f.startTime) < 7 then '3–7 天'
                    when timestampdiff(day, o.orderDate, f.startTime) < 30 then '7–30 天'
                    else '30 天以上' end as bucket,
                  count(*), sum(case when o.status='已退票' then 1 else 0 end)
                  from orders o join flight f on f.flightId=o.flightId
                  group by bucket"""))
    order = ["起飞前 <1 天", "1–3 天", "3–7 天", "7–30 天", "30 天以上"]
    by_advance.sort(key=lambda x: order.index(x["label"]) if x["label"] in order else 99)
    return dict(overall=overall[0] if overall else None, byCabin=by_cabin, byAdvance=by_advance)


def price_distribution():
    """成交客单价分档"""
    buckets = [("<¥500", 0, 500), ("¥500–1000", 500, 1000), ("¥1000–2000", 1000, 2000),
               ("¥2000–5000", 2000, 5000), ("≥¥5000", 5000, 10 ** 9)]
    out = []
    for label, lo, hi in buckets:
        c = q("select count(*) from orders where status='已支付' and price>=%s and price<%s", (lo, hi))[0][0]
        out.append(dict(label=label, count=int(c)))
    return out


def order_hour():
    """下单时段分布（0–23 点）"""
    rows = q("""select hour(orderDate) h, count(*) c from orders group by h order by h""")
    m = {int(r[0]): int(r[1]) for r in rows}
    return [dict(hour=h, count=m.get(h, 0)) for h in range(24)]


def member_profile():
    """各会员等级的消费画像"""
    rows = q("""select u.id, u.username, u.points,
                       count(o.orderId) cnt,
                       coalesce(sum(case when o.status='已支付' then o.price else 0 end),0) amt,
                       coalesce(sum(case when o.status='已退票' then 1 else 0 end),0) refunded
                from user u left join orders o on o.userId=u.id
                group by u.id, u.username, u.points""")
    agg = {}
    for uid, name, points, cnt, amt, refunded in rows:
        level = "金卡会员" if points >= 5000 else ("银卡会员" if points >= 1000 else "普通会员")
        a = agg.setdefault(level, dict(level=level, users=0, orders=0, amount=0.0, refunded=0))
        a["users"] += 1
        a["orders"] += int(cnt)
        a["amount"] += float(amt)
        a["refunded"] += int(refunded)
    order = ["金卡会员", "银卡会员", "普通会员"]
    out = []
    for lv in order:
        a = agg.get(lv)
        if not a:
            continue
        out.append(dict(level=lv, users=a["users"], orders=a["orders"],
                        amount=round(a["amount"], 0),
                        avgOrder=round(a["orders"] / a["users"], 1) if a["users"] else 0,
                        avgPrice=round(a["amount"] / a["orders"], 0) if a["orders"] else 0,
                        refundRate=round(a["refunded"] * 100.0 / a["orders"], 1) if a["orders"] else 0))
    return out


def stats():
    return dict(overview=overview(), routeHeat=route_heat(), cabinShare=cabin_share(),
                refund=refund_analysis(), priceDist=price_distribution(),
                orderHour=order_hour(), member=member_profile())


# ---------------- 用户聚类（手写 KMeans） ----------------

def user_features():
    """每个用户一行特征：订单数 / 平均客单价 / 退票率 / 平均提前天数 / 头等商务占比"""
    rows = q("""select u.id, u.username, u.points,
                       count(o.orderId) cnt,
                       coalesce(avg(case when o.status='已支付' then o.price end),0) avgPrice,
                       coalesce(sum(case when o.status='已退票' then 1 else 0 end),0) refunded,
                       coalesce(avg(case when o.status='已支付' then timestampdiff(day, o.orderDate, f.startTime) end),0) adv,
                       coalesce(sum(case when o.grade in ('头等舱','商务舱') then 1 else 0 end),0) prem
                from user u
                left join orders o on o.userId=u.id
                left join flight f on f.flightId=o.flightId
                group by u.id, u.username, u.points
                having cnt > 0""")
    out = []
    for uid, name, points, cnt, avg_price, refunded, adv, prem in rows:
        cnt = int(cnt)
        out.append(dict(
            userId=int(uid), username=name, points=int(points),
            orders=cnt,
            avgPrice=round(float(avg_price), 1),
            refundRate=round(int(refunded) * 100.0 / cnt, 1),
            advanceDays=round(float(adv), 1),
            premiumRatio=round(int(prem) * 100.0 / cnt, 1),
        ))
    return out


FEATURES = ["orders", "avgPrice", "refundRate", "advanceDays", "premiumRatio"]
FEATURE_LABEL = {"orders": "订单数", "avgPrice": "平均客单价", "refundRate": "退票率(%)",
                 "advanceDays": "平均提前天数", "premiumRatio": "头等/商务占比(%)"}


def _standardize(rows):
    """按列 z-score 标准化：量纲差太大（订单数 1~12，客单价几百上千）不标准化聚类会被大数值支配"""
    cols = {f: [r[f] for r in rows] for f in FEATURES}
    mean = {f: sum(cols[f]) / len(rows) for f in FEATURES}
    std = {}
    for f in FEATURES:
        var = sum((v - mean[f]) ** 2 for v in cols[f]) / len(rows)
        std[f] = math.sqrt(var) or 1.0
    return [{f: (r[f] - mean[f]) / std[f] for f in FEATURES} for r in rows], mean, std


def _dist(a, b):
    return sum((a[f] - b[f]) ** 2 for f in FEATURES)


def kmeans(points, k, iters=100):
    """最远点初始化的 KMeans：第一个中心取第一个样本，之后每次取离已有中心最远的点，避免随机种子导致结果抖动"""
    k = max(1, min(k, len(points)))
    centers = [dict(points[0])]
    while len(centers) < k:
        far, best = 0, -1.0
        for i, p in enumerate(points):
            d = min(_dist(p, c) for c in centers)
            if d > best:
                best, far = d, i
        centers.append(dict(points[far]))
    assign = [-1] * len(points)
    for _ in range(iters):
        changed = False
        for i, p in enumerate(points):
            best, bi = 1e18, 0
            for ci, c in enumerate(centers):
                d = _dist(p, c)
                if d < best:
                    best, bi = d, ci
            if assign[i] != bi:
                assign[i] = bi
                changed = True
        for ci in range(k):
            members = [points[i] for i in range(len(points)) if assign[i] == ci]
            if not members:
                continue
            centers[ci] = {f: sum(m[f] for m in members) / len(members) for f in FEATURES}
        if not changed:
            break
    return assign, centers


def _persona(centroid, avg):
    """用绝对分档描述簇中心，避免“相对均值说下单少”这种反常识表述"""
    bits = []
    o = centroid["orders"]
    bits.append("高频(%d单)" % round(o) if o >= 8 else ("中频(%d单)" % round(o) if o >= 5 else "低频(%d单)" % round(o)))
    p = centroid["avgPrice"]
    bits.append("高客单(¥%d)" % round(p) if p >= 1500 else ("中客单(¥%d)" % round(p) if p >= 800 else "低客单(¥%d)" % round(p)))
    if centroid["premiumRatio"] >= 25:
        bits.append("偏好头等/商务")
    if centroid["refundRate"] >= 10:
        bits.append("有退票记录")
    if centroid["advanceDays"] >= 10:
        bits.append("提前规划")
    elif centroid["advanceDays"] <= 5:
        bits.append("临近购买")
    return "、".join(bits)


def cluster(k=3):
    rows = user_features()
    if len(rows) < k:
        return dict(k=0, message="有订单的用户不足 %d 个，先多下几单再聚类" % k, users=[], clusters=[], sampleSize=len(rows))
    scaled, mean, std = _standardize(rows)
    assign, centers = kmeans(scaled, k)

    # 用原始量纲还原簇中心，方便解释
    centroids = []
    for ci, c in enumerate(centers):
        raw = {f: c[f] * std[f] + mean[f] for f in FEATURES}
        members = [rows[i] for i in range(len(rows)) if assign[i] == ci]
        centroids.append(dict(
            id=ci, size=len(members),
            centroid={FEATURE_LABEL[f]: round(raw[f], 1) for f in FEATURES},
            persona=_persona(raw, mean),
            members=[m["username"] for m in members],
        ))
    centroids.sort(key=lambda x: -x["size"])
    # 重新编号，让簇 0 是最大簇
    remap = {c["id"]: i for i, c in enumerate(centroids)}
    for c in centroids:
        c["id"] = remap[c["id"]]
    for i, r in enumerate(rows):
        r["cluster"] = remap[assign[i]]
    return dict(k=k, users=rows, clusters=centroids, sampleSize=len(rows))


# ---------------- 对外：一次取全部 ----------------

def all_data(k=3):
    return dict(stats=stats(), cluster=cluster(k))


if __name__ == "__main__":
    import json
    import sys
    try:                       # Windows 控制台默认 GBK，¥ 之类字符会报错
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass
    print(json.dumps(all_data(), ensure_ascii=False, indent=1))
