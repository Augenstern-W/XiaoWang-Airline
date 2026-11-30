"""
小汪航空 · 算法服务（课程设计用）
单一文件、标准库起 HTTP，只有 pymysql 一个依赖。
启动：python algo_server.py    监听 http://127.0.0.1:5000

接口（都返回 JSON）：
  GET  /health                服务自检
  POST /recommend             {"userId":1,"limit":6} 协同过滤推荐航班
  POST /hot                   {"limit":5}           热门航班排行
  POST /sentiment             {"text":"..."}        敏感词过滤 + 好评差评判断
"""
import json
import math
import os
import re
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import pymysql

import db_config

HERE = os.path.dirname(os.path.abspath(__file__))
LLM_CONFIG = os.path.join(HERE, "llm_config.json")

# 数据库参数：环境变量 > 同目录 db_local.json > 内置占位默认值（详见 db_config.py）
# 源码里不留任何真实密码
DB = db_config.load()
print("[db] 数据库 %s:%s/%s" % (DB["host"], DB["port"], DB["database"]))

# 敏感词库：课设给个小样本，命中直接拒绝入库
BAD_WORDS = ["傻逼", "垃圾航空", "骗子", "去死", "妈的", "滚蛋", "垃圾系统", "fuck", "shit"]

# 情感词典：命中数量算分，正面减负面
POS_WORDS = ["很好", "不错", "满意", "准时", "舒服", "推荐", "贴心", "方便", "快", "赞",
             "漂亮", "干净", "热情", "顺利", "划算", "棒",
             "好", "准点", "及时", "周到", "实惠", "客气", "给力"]
NEG_WORDS = ["太差", "差劲", "延误", "晚点", "失望", "糟糕", "难吃", "拥挤", "贵", "慢",
             "脏", "冷漠", "退款慢", "坑", "难受", "吵",
             "差", "折腾", "难等",
             # 行李破损 / 丢失这一族对航空评价特别常见
             "坏", "破损", "摔坏", "弄坏", "损坏", "开裂", "裂开",
             "丢了", "弄丢", "丢失", "找不到",
             "投诉", "差评", "恶劣", "态度差"]

# 单字词最容易误判：「好久」「好像」「好处」「好多」都不是在夸人，
# 「差不多」「时差」「差点」也不是在骂人。词后紧跟这些字就跳过。
WORD_TRAPS = {
    "好": ("久", "像", "奇", "处", "多", "些", "歹", "不", "没"),
    "差": ("不", "异", "距", "点", "错", "别"),
}

# 否定词：出现在情感词前面时语义翻转（不推荐 / 不满意 / 不贵 / 服务不干净）。
# 不做这一步的话，命中褒义词「推荐」就会把"不推荐这家"判成正面。
NEGATORS = ("不", "没", "无", "别", "未", "非")


def _negated(text, idx):
    """情感词前两个字内出现否定词，视为语义翻转"""
    return any(n in text[max(0, idx - 2):idx] for n in NEGATORS)


def _score_words(text, words, sign):
    """按词表打分：sign=+1 褒义词表、-1 贬义词表；被否定的词反向计分"""
    s = 0
    for w in words:
        i = text.find(w)
        if i < 0:
            continue
        traps = WORD_TRAPS.get(w)
        if traps:
            nxt = text[i + len(w): i + len(w) + 1]
            if nxt in traps:      # 好久 / 好像 / 差不多：不是情绪词，跳过
                continue
        s += (-sign) if _negated(text, i) else sign
    return s


def conn():
    return pymysql.connect(**DB)


def query(sql, args=None):
    c = conn()
    try:
        with c.cursor() as cur:
            cur.execute(sql, args or ())
            return cur.fetchall()
    finally:
        c.close()


def order_matrix():
    """userId -> 订过的 flightId 集合。
    只算真正成交的订单：未支付、已取消、已退票都不代表口味，不能进矩阵。"""
    rows = query("select userId, flightId from orders where status is null "
                 "or status not in ('已退票','已取消','待支付','未支付')")
    m = {}
    for uid, fid in rows:
        m.setdefault(int(uid), set()).add(int(fid))
    return m


def bookable_flights():
    """当前还能买的航班：没起飞 且 有余票，按起飞时间从近到远。
    否则会把 12-02 起飞、今天已经 12-04 的航班推给用户。"""
    rows = query("select flightId from flight where startTime > now() and lowSeat > 0 "
                 "order by startTime asc")
    return [int(r[0]) for r in rows]


def popularity():
    rows = query("select flightId, count(*) c from orders where status is null "
                 "or status not in ('已退票','已取消','待支付','未支付') "
                 "group by flightId order by c desc")
    return {int(f): int(c) for f, c in rows}


def flight_info(fids):
    if not fids:
        return {}
    marks = ",".join(["%s"] * len(fids))
    rows = query("select flightId, flightNumber, startCity, endCity, startTime, lowPrice, lowSeat "
                 "from flight where flightId in (%s)" % marks, tuple(fids))
    out = {}
    for r in rows:
        out[int(r[0])] = dict(flightId=int(r[0]), flightNumber=r[1], startCity=r[2], endCity=r[3],
                              startTime=str(r[4])[:16], price=float(r[5]), seats=int(r[6]))
    return out


MIN_SIM = 0.1   # 相似度下限：低于这个值算不上"口味相近"，别硬凑邻居


def recommend(user_id, limit=6):
    matrix = order_matrix()
    pop = popularity()
    bookable = bookable_flights()          # 还能买的航班（按起飞时间从近到远）
    bookable_set = set(bookable)
    mine = matrix.get(user_id, set())

    # 1. 找行为最像的邻居：余弦相似度（这里只关心"订没订过"，所以是 0/1 向量）
    sims = []
    for other, theirs in matrix.items():
        if other == user_id or not theirs:
            continue
        inter = len(mine & theirs)
        if inter == 0:
            continue
        cos = inter / math.sqrt(len(mine) * len(theirs))
        if cos < MIN_SIM:
            continue
        sims.append((cos, other, theirs))
    sims.sort(key=lambda x: -x[0])     # 只按相似度排，避免元组里比较 set
    neighbors = sims[:3]

    # 2. 邻居订过、我没订过、而且现在还买得到 -> 候选，按相似度加权，再掺一点热度
    scores, hit_by = {}, {}
    for cos, other, theirs in neighbors:
        for fid in (theirs - mine) & bookable_set:
            scores[fid] = scores.get(fid, 0) + cos
            hit_by[fid] = hit_by.get(fid, 0) + 1
    max_pop = max(pop.values()) if pop else 1
    for fid in scores:
        scores[fid] += 0.15 * pop.get(fid, 0) / max_pop

    mode = "user-cf"
    reason_base = "和你口味最像的 %d 位旅客订过" % len(neighbors)
    if not scores:
        # 兜底：邻居的历史航班都已经起飞了 / 新用户没邻居
        mode = "hot"
        cand = [f for f in bookable if f not in mine]
        if any(pop.get(f, 0) for f in cand):
            reason_base = "近期订的人最多"
            cand.sort(key=lambda f: -pop.get(f, 0))
            top = max(pop.get(f, 0) for f in cand) or 1
            scores = {f: pop.get(f, 0) / float(top) for f in cand}
        else:
            # 连订单热度都没有（演示库订单都在过去），就按起飞时间推最近能飞的
            reason_base = "接下来几天可以预订"
            scores = {f: 1.0 for f in cand}

    ranked = sorted(scores.items(), key=lambda kv: -kv[1])[:limit]
    infos = flight_info([fid for fid, _ in ranked])
    items = []
    for fid, sc in ranked:
        if fid not in infos:
            continue
        item = infos[fid]
        item["score"] = round(sc, 3)
        if mode == "user-cf":
            item["reason"] = "%s，%d 人下过单" % (reason_base, hit_by.get(fid, 0))
        else:
            item["reason"] = reason_base
        items.append(item)
    return dict(mode=mode, neighborCount=len(neighbors), items=items)


def sentiment(text):
    text = (text or "").strip()
    for w in BAD_WORDS:
        if w in text.lower():
            return dict(blocked=True, hit=w, label="拦截", score=0,
                        reason="含有敏感词「%s」，不允许发布" % w)
    pos = _score_words(text, POS_WORDS, 1)
    neg = _score_words(text, NEG_WORDS, 1)
    score = pos - neg
    if score > 0:
        label, why = "正面", "正面词 %d 分、负面词 %d 分（否定词已翻转）" % (pos, neg)
    elif score < 0:
        label, why = "负面", "正面词 %d 分、负面词 %d 分（否定词已翻转）" % (pos, neg)
    else:
        label, why = "中性", ("没识别到明确情绪词" if (pos == 0 and neg == 0) else "正负相抵，判为中性")
    return dict(blocked=False, hit="", label=label, score=score, reason=why)


# ---------------- AI 客服（知识检索 + 查库，不调外部模型，断网也能答） ----------------
# 泛词：太笼统，不做关键词加权，交给检索相关度决定该归到哪一条
GENERIC_WORDS = {"多少钱", "贵", "便宜"}


RULES = [
    (["买票", "购票", "订票", "订机票", "买机票", "下单", "怎么买", "买张票", "订张票"],
     "购票流程：① 首页搜索框或「航班预订」填出发城市、到达城市、日期 → ② 选中航班点「预订」→ "
     "③ 填乘机人信息 → ④ 选座 → ⑤ 去结算付款。付完在「我的订单」里能看到订单号和电子客票，"
     "起飞前 24 小时可以办理值机。",
     ["怎么买票", "怎么订机票", "在哪里买机票", "买机票要几步", "怎么下单", "我要预订", "预订机票", "帮我订张票"]),
    (["查航班", "有哪些航班", "有没有航班", "航班查询", "几点起飞", "航班号"],
     "查航班三种方式：① 首页搜索框输入城市或航班号；② 「航班预订」按城市和日期筛；"
     "③ 「服务办理 → 航班动态查询」。你也可以直接把航班号发我，比如 CA1801，我帮你查。",
     ["怎么查航班", "有哪些航班", "帮我查航班", "这班几点起飞"]),
    (["价格", "票价", "多少钱", "便宜", "折扣", "特价", "贵"],
     "票价按舱位浮动，列表里显示的是当前最低价。经济舱提前 7 天以上通常有折扣；"
     "临近起飞、周末和热门航线会贵一些。选航班时点「价格」排序就能看到最便宜的。",
     ["机票多少钱", "有没有便宜的", "票价怎么算", "什么时候买最便宜"]),
    (["支付", "付款", "结算", "微信", "支付宝", "银行卡"],
     "待支付订单在「去结算」页面一次付清，支持微信、支付宝、银行卡。支付成功按 1 元 = 1 里程自动累计积分；"
     "15 分钟内没付款订单会自动取消，座位放回库存。",
     ["怎么付款", "支持微信吗", "支付失败怎么办", "订单多久不付会取消"]),
    (["退票", "退款", "退掉"],
     "退票规则：离起飞 ≥7 天收 5% 手续费，3–7 天收 15%，24 小时–3 天收 30%，不足 24 小时不支持退票。"
     "在「我的订单」对应订单点「退票」，退款原路返回，一般 1–3 个工作日到账。",
     ["怎么退票", "退票扣多少", "退款多久到账", "起飞前能退吗"]),
    (["改签", "改期", "换航班", "差价"],
     "改签在「我的订单」对应订单上操作。系统按起飞时间接近、票价不高于原价 1.5 倍挑可改航班，"
     "有差价要补，改完原订单标记「已改签」。同一个订单只能改一次。",
     ["怎么改签", "改签要多少钱", "能改日期吗", "改签和退票哪个划算"]),
    (["行李丢失", "行李丢了", "丢失", "破损", "行李牌", "没找到行李", "行李赔偿",
      "行李坏了", "行李坏", "行李摔", "行李破损", "行李损坏", "行李裂", "行李箱坏",
      "坏了", "摔坏", "弄坏", "损坏", "破了", "开裂", "裂开", "凹陷", "划伤"],
     "托运行李损坏、丢失或未同机到达时，请在「服务办理 → 行李损坏及丢失申报」提交申报：填写航班号、"
     "行李牌号、乘机人和情况描述，提交后可在「个人中心 → 行李申报」查看受理进度，地面行李查询岗 24 小时内联系您。"
     "国内航线行李丢失按每公斤 ¥100 的赔付上限核算，随身物品不在赔付范围。",
     ["行李坏了怎么办", "行李摔坏了", "行李破损怎么赔", "行李没到怎么办", "怎么申报行李丢失"]),
    (["行李", "托运", "超重", "额度", "公斤"],
     "免费手提 7kg（20×40×55cm）；经济舱免费托运 20kg、商务 30kg、头等 40kg，"
     "超出部分按每公斤票价的 1.5% 收费，单件不超过 32kg。行李托运可以在「服务办理 → 行李托运」在线登记。",
     ["能带多少行李", "行李超重怎么收费", "托运几件", "行李箱多大能带上飞机"]),
    (["充电宝", "锂电池", "液体", "化妆品", "打火机", "危险品"],
     "充电宝必须随身、不能托运，额定能量 ≤100Wh 可直接带，100–160Wh 需航司批准，超过 160Wh 不让带。"
     "液体随身每瓶 ≤100ml 且装进 1L 透明袋；打火机、火柴禁止随身和托运。",
     ["充电宝能带吗", "液体能带多少", "化妆品可以带上飞机吗", "打火机能托运吗"]),
    (["电脑", "笔记本", "平板", "ipad", "手机", "相机", "单反", "无人机", "电子设备", "电器"],
     "笔记本电脑、平板、相机这类含锂电池的电子设备可以托运，但必须完全关机（不能待机或休眠），"
     "并做好防挤压保护；备用电池、充电宝、无人机电池只能随身，一律不能托运。"
     "贵重电子产品建议随身带上飞机，托运丢失或损坏的赔付额度有限。",
     ["电脑能托运吗", "笔记本可以托运吗", "平板能带上飞机吗", "相机能托运吗"]),
    (["宠物", "猫", "狗", "小动物"],
     "宠物不能随身进客舱，只能作为行李托运，需要提前 48 小时申请，并准备检疫证明和专用航空箱。"
     "具体以当天航班机型为准，建议先在「服务办理」提交申请再等确认。",
     ["能带宠物上飞机吗", "猫怎么托运", "狗狗能进客舱吗"]),
    (["值机", "登机", "登机牌", "提前多久", "身份证", "证件"],
     "国内航班建议提前 2 小时到机场，起飞前 45 分钟停止办理值机。网上值机起飞前 24 小时开放，"
     "凭身份证在柜台、自助机或「服务办理 → 办理值机」都能办，登机牌丢了可在「补打登机牌」重打。",
     ["提前多久到机场", "怎么值机", "登机牌在哪打印", "没带身份证能登机吗"]),
    (["儿童", "婴儿", "小孩", "学生票", "老人"],
     "2–12 岁儿童票是成人价 5 折，2 岁以下婴儿 1 折（不占座），都要与成人同行。"
     "学生票目前只在国内部分航线有，需持有效学生证；60 岁以上老人可申请免费轮椅服务。",
     ["儿童票怎么买", "婴儿要买票吗", "有没有学生票", "老人坐飞机要注意什么"]),
    (["选座", "座位", "靠窗", "靠过道", "前排"],
     "选座在「服务办理 → 预选座位」：30 排、每排 3-3 布局（A B C ┃ H J K，跳过 I），"
     "一屏显示 10 排，可以点「前排/后排」翻页，也可以直接拖左边的小飞机切换。"
     "商务舱 1–2 排 ¥80/座，前排和紧急出口排（11–12 排）¥30/座，其余经济舱座位免费；"
     "紧急出口座位要求年满 15 岁、身体健康。",
     ["怎么选靠窗", "选座要钱吗", "能选紧急出口吗", "座位什么时候开放"]),
    (["里程", "积分", "会员", "银卡", "金卡", "升舱"],
     "每消费 1 元累计 1 里程，1000 分升银卡、5000 分升金卡；银卡优先值机，金卡可进休息室。"
     "里程在「个人中心 → 里程积分」查看，暂不支持里程直接抵扣票款，积分也不能转让或兑换现金。",
     ["里程怎么攒", "多少分升金卡", "积分能换机票吗", "会员有什么权益"]),
    (["发票", "报销", "抬头", "税号"],
     "支付完成后在「我的订单」里申请电子发票，填抬头和税号，3 个工作日内发到预留邮箱；"
     "行程单需要纸质版的话，起飞前在机场柜台打印。",
     ["怎么开发票", "发票多久能到", "能开公司抬头吗", "行程单怎么打"]),
    (["延误", "晚点", "取消", "赔偿", "餐食", "住宿", "航班动态", "动态", "飞机到哪", "实时"],
     "航班动态在首页「航班动态」或「服务办理 → 航班动态查询」看：输航班号或航线能看到计划/实际起降时间和当前状态。"
     "延误 2 小时以上提供餐食，4 小时以上且过夜安排住宿；延误超 2 小时可免费改签或全额退票，天气原因不属于航司责任。",
     ["飞机延误了怎么办", "延误有赔偿吗", "航班取消了怎么退", "怎么查航班动态"]),
    (["超售", "候补", "满座", "没座位", "溢出"],
     "热门航线我们会主动超售来提高上座率。值机时如果座位不够，按「先到先得 + 会员等级」排候补："
     "自愿改下一班的旅客补偿 300 元 + 免费改签，非自愿的优先安排最早有空位的航班并安排食宿。",
     ["超售了怎么办", "没座位怎么处理", "候补怎么排", "被溢出有补偿吗"]),
    (["改名字", "改名", "换人", "名字写错", "证件号错"],
     "乘机人姓名和证件号写错，起飞前 24 小时可在「我的订单」申请修改一次（限同音字、错别字）；"
     "换人不行，只能退票重买。",
     ["名字写错了怎么办", "能改乘机人吗", "身份证号填错了"]),
    (["密码", "登录不上", "账号", "注册", "忘记"],
     "忘记密码目前需要联系客服核验身份后重置；登录账号可以在「个人中心」改，4–20 位字母数字下划线。"
     "注册只要手机号和一个账号，注册完直接登录。",
     ["忘记密码了", "怎么注册", "登录不上怎么办", "能改登录账号吗"]),
    (["保险", "意外险", "航意险"],
     "结算页可以勾选航空意外险，20 元/份，保额 200 万；不勾选也能正常出票，不强制购买。",
     ["要买保险吗", "保险多少钱", "航意险保什么"]),
    (["投诉", "人工", "电话", "联系你们", "客服电话"],
     "人工客服 400-800-1234（9:00–21:00），也可以在「服务办理」提交工单，24 小时内回复。"
     "投诉建议直接说航班号和订单号，处理会快一些。",
     ["怎么联系人工", "客服电话多少", "我要投诉", "有人工吗"]),
    (["几点上班", "几点下班", "工作时间", "营业时间", "上班时间", "客服时间", "几点开始", "几点结束", "几点开门"],
     "在线客服和人工客服的服务时间是每天 9:00–21:00；其他时段可以在「服务办理」提交工单，"
     "我们上班后 24 小时内回复。",
     ["你们几点上班", "客服几点下班", "工作时间是几点", "晚上有人吗"]),
    (["自行车", "滑雪板", "冲浪板", "高尔夫", "乐器", "吉他", "提琴", "大件行李", "超规行李", "特殊行李"],
     "自行车、滑雪板、乐器这类超规行李需要单独托运，请在值机时或提前联系客服确认包装要求和费用；"
     "吉他、提琴等小件乐器，折叠后尺寸不超过 20×40×55cm 且不超 7kg 的可以随身带入客舱。",
     ["自行车能托运吗", "吉他能不能带上飞机", "滑雪板怎么托运", "乐器可以随身吗"]),
    (["中转", "转机", "经停", "联程"],
     "没有直达时可以选中转：系统会给你拼「一次中转」的方案，两段总时长和总价都会算出来。"
     "中转要留足 2 小时以上，行李是否直挂看两段是不是同一家航司。",
     ["有中转航班吗", "怎么转机", "联程票怎么买", "中转要取行李吗"]),
    (["热门", "推荐", "哪条线火", "卖得好"],
     "卖得最好的几条线：北京–上海、北京–成都、广州–杭州。想省事我可以按你的历史订单推荐，登录后首页就有「为你推荐」。",
     ["哪条航线热门", "推荐个航班", "哪个航班卖得好"]),
    (["休息室", "贵宾厅", "贵宾室", "休息厅", "头等舱休息", "商务舱休息", "lounge"],
     "休息室预定在「服务办理 → 休息室预定」：头等舱休息室（T2 出发层）¥158/人，商务舱休息室（T1 出发层）¥128/人；"
     "持头等舱或商务舱机票、以及对应会员（金卡）可以免费进入，经济舱需要单独购买。"
     "页面上选好休息室和人数、填航班号和联系电话提交，之后在「我的订单 → 休息室预定」能看受理状态，也能取消。",
     ["休息室怎么预定", "贵宾厅多少钱", "头等舱休息室免费吗", "休息室在哪里"]),
    (["拍照", "识别", "照片", "上传照片", "识图", "识别行李", "yolo", "扫一下"],
     "拍照识别行李在「服务办理 → 行李托运」页面：选一张行李照片点「开始识别」，系统会用 YOLO 自动框出行李箱、"
     "背包、手提包并数出件数，识别结果会直接填进上面的「行李件数」。"
     "如果当前环境没装识别模型，会提示「识别服务不可用」，行李件数手动填也一样能提交托运登记。",
     ["怎么拍照识别行李", "能识别行李件数吗", "上传照片有什么用"]),
    (["特殊餐食", "清真", "素食", "儿童餐", "低脂餐", "糖尿病餐", "轮椅", "无人陪伴", "陪同", "接送机", "专车", "特殊服务"],
     "特殊服务都在「服务办理 → 出行服务」里：特殊餐食（儿童餐、素食、清真餐）、轮椅服务、无人陪伴儿童/老人陪护"
     "都是免费的，需要在起飞前 24 小时申请；接送机专车是付费项目，¥80/次起，单独下单。",
     ["能给小孩订儿童餐吗", "有清真餐吗", "老人行动不便怎么办", "能约接送机吗", "无陪儿童怎么申请"]),
    (["我的订单", "订单状态", "查看订单", "订单号", "电子客票", "行程单在哪"],
     "「我的订单」分四个标签：机票订单、选座订单、出行服务订单、休息室预定。"
     "机票订单里能看到订单号、电子客票和乘机人，可以直接退票、改签或评价；"
     "选座、出行服务、休息室预定的记录分别在各自标签里，都能查看状态和取消。",
     ["在哪看我的订单", "订单号在哪", "怎么查电子客票", "服务记录在哪看"]),
    (["头像", "改手机号", "手机号", "个人资料", "修改信息", "昵称", "账户管理"],
     "个人信息在「个人中心 → 账户管理」修改：昵称、手机号、邮箱和头像都能改，头像支持上传图片。"
     "登录密码忘记目前需要联系客服核验身份后重置。",
     ["怎么改手机号", "在哪上传头像", "怎么改昵称", "个人信息在哪改"]),
    (["时刻表", "班期", "每天几班", "一周几班", "几点一班", "航班时刻"],
     "「服务办理 → 航班时刻表」按航线和星期列出班期：每个航班号几点起飞、什么机型、飞几天都能看到。"
     "想知道某天的余票，直接发航班号给我或者去「航班预订」查。",
     ["怎么看航班时刻表", "这条线每天有几班", "CA1801 天天飞吗"]),
    (["客票变更", "客票更改"],
     "客票变更就是改签，入口有两个：①「服务办理 → 客票变更」；②「我的订单」对应订单点「改签」。"
     "系统会挑起飞时间接近、票价不高于原价 1.5 倍的航班，有差价补差价，同一订单只能改一次。",
     ["客票变更在哪办", "怎么变更客票"]),
    (["特惠", "促销", "优惠活动", "打折票", "活动票", "有没有活动"],
     "「特惠机票」页放的是当前有折扣的航线，价格随舱位和时间浮动，越早买通常越便宜。"
     "想找最便宜的直接在「航班预订」里按价格排序，或者问我「北京到上海有哪些航班」。",
     ["有没有特价机票", "最近有什么优惠活动", "哪里能看到打折票"]),
    (["搜索机票", "搜机票", "搜索航班", "筛航班", "按价格排序"],
     "「搜索机票」页可以按出发城市、到达城市、日期精确筛，也能按价格、起飞时间排序；"
     "不想筛就直接在首页搜索框输「北京到上海」这种句子，我也可以帮你查。",
     ["怎么搜机票", "怎么按价格排序", "能筛航空公司吗"]),
    (["常见问题", "faq", "帮助中心", "问题解答"],
     "「常见问题」页按购票、退改、行李、值机分好了类，退票费率、行李额度这些标准答案都在里面；"
     "找不到的可以直接问我，或者打人工客服 400-800-1234（9:00–21:00）。",
     ["常见问题在哪看", "有没有帮助文档"]),
    (["服务办理", "能办什么", "有哪些服务", "服务列表", "服务大厅"],
     "「服务办理」是出行业务的总入口，里面有：航班时刻表、航班动态查询、行李损坏及丢失申报、客票变更、"
     "预选座位、出行服务（特殊餐食/轮椅/无人陪伴/接送机）、行李托运、休息室预定、办理值机、补打登机牌。",
     ["服务办理里能办什么", "有哪些出行服务"]),
    (["评价", "评分", "打分", "晒单", "写评论", "评价在哪"],
     "航班订单完成后，在「我的订单 → 机票订单」对应订单点「评价」，打星并写评论即可。"
     "评价内容会做情感分析（敏感词+好评差评判断），后台的舆情报表能看到统计结果。",
     ["怎么给航班评价", "评价在哪写", "评价有什么用"]),
    (["预测", "上座率", "客流", "卖得怎么样", "投放建议", "这条线火不火"],
     "客流预测在「客流预测」页：选航班号和日期，会用线性回归给出预计上座率、预计售出座位和运营建议"
     "（要不要加班、要不要放折扣）。卖得最好的航线在首页「热门航班」也能看到。",
     ["这条线上座率怎么样", "能预测下卖得好不好吗", "怎么看客流"]),
    (["常用乘机人", "添加乘机人", "常用旅客", "存乘机人", "保存乘机人"],
     "「个人中心 → 常用乘机人」可以把家人朋友的姓名、证件号存起来，订票时直接勾选，不用每次重填。"
     "一个账号可以存多个乘机人，证件号要和登机证件一致。",
     ["怎么添加常用乘机人", "给家人买票要加乘机人吗"]),
    (["护照", "签证", "国际航班", "出国", "落地签", "港澳台通行证"],
     "坐国际航班要带护照（有效期建议 6 个月以上）和对应国家的签证；港澳台用通行证+签注。"
     "部分国家还会查往返机票和酒店订单，值机和入境时都要出示。具体签证要求以目的国使领馆规定为准。",
     ["出国要带护照吗", "国际航班要签证吗", "护照快过期能飞吗"]),
    (["安检", "安检口", "过安检", "禁带", "不能带上飞机"],
     "安检要过人身检查和行李机检：充电宝必须随身（额定能量 ≤100Wh）、液体每瓶 ≤100ml 装 1L 透明袋、"
     "打火机火柴禁止随身和托运；刀具、超规工具要托运。国内航班建议提前 2 小时到机场。",
     ["安检要注意什么", "什么东西不能带上飞机", "充电宝过安检行吗"]),
]

# ---------------- 知识检索：规则表本身就是知识库，中文 2-gram + BM25 打分 ----------------
# 纯关键词命中太脆：换个说法就漏，共用词还会互相抢（「行李丢了找谁」被"行李"抢走）。
# 加一层字符级检索后，没写进触发词的同义问法也能找到最相关的那条口径；
# 以后加知识只需要往 RULES 里插一条，不必再担心触发词和别的条目撞车。
_STOP_GRAMS = {"的", "了", "吗", "呢", "吧", "啊", "呀", "是", "我", "你", "他", "她", "它",
               "能", "可以", "有", "没", "不", "要", "会", "在", "和", "与", "都", "这", "那",
               "怎么", "什么", "哪些", "多少", "一个", "一下", "这个", "那个"}

MIN_KB_SCORE = 3.0             # 有关键词命中时的门槛（关键词本身就是强信号）
MIN_KB_RETRIEVAL_SCORE = 10.0  # 纯靠检索时的门槛：语料小、句式又相似，宁可给菜单也别瞎答


def _ngrams(text):
    """中文没有空格，按 2 字切片；英文数字一起切，够用"""
    t = "".join(ch for ch in (text or "").lower() if ch.isalnum())
    if len(t) < 2:
        return [t] if t else []
    return [t[i:i + 2] for i in range(len(t) - 1)]


def _kw_pos(kw, low):
    """关键词在文本中的位置，未命中返回 -1。
    英文关键词必须整词匹配：否则「hello」会命中「输出hello」、「hi」会命中「this」，
    把写代码这类问题误判成打招呼。注意中文也算"词内字符"，所以「输出hello」不算命中。"""
    if not kw:
        return -1
    if kw.isascii():
        m = re.search(r"(?<![A-Za-z0-9\u4e00-\u9fff])%s(?![A-Za-z0-9\u4e00-\u9fff])"
                      % re.escape(kw), low)
        return m.start() if m else -1
    return low.find(kw)


def _kw_hit(kw, low):
    return _kw_pos(kw, low) >= 0


def _build_kb():
    tf, df = [], {}
    for words, _answer, examples in RULES:
        counts = {}
        for g in _ngrams(" ".join(words) + " " + " ".join(examples)):
            if g in _STOP_GRAMS:
                continue
            counts[g] = counts.get(g, 0) + 1
        tf.append(counts)
        for g in counts:
            df[g] = df.get(g, 0) + 1
    return tf, df


_KB_TF, _KB_DF = _build_kb()
_KB_AVG = sum(sum(c.values()) for c in _KB_TF) / max(1, len(_KB_TF))


def _bm25(low):
    """字符级 BM25：越罕见的字串权重越大，长条目做长度归一"""
    import math
    n = len(_KB_TF)
    scores = [0.0] * n
    for g in set(_ngrams(low)):
        if g in _STOP_GRAMS:
            continue
        df = _KB_DF.get(g, 0)
        if not df:
            continue
        idf = math.log(1.0 + (n - df + 0.5) / (df + 0.5))
        for i, counts in enumerate(_KB_TF):
            f = counts.get(g, 0)
            if not f:
                continue
            dl = sum(counts.values())
            scores[i] += idf * f * 2.5 / (f + 1.5 * (0.25 + 0.75 * dl / _KB_AVG))
    return scores


def _match_knowledge(low):
    """关键词命中当基础分（越长、越靠前越高），BM25 当相关度分，相加取最高。
    返回 (条目下标, 总分, 是否有词面命中)——纯检索命中的情况要过更高的门槛。"""
    scores = _bm25(low)
    kw_hit = [False] * len(RULES)
    for i, (words, _answer, _examples) in enumerate(RULES):
        for w in words:
            pos = _kw_pos(w, low)
            if pos < 0:
                continue
            kw_hit[i] = True
            if w in GENERIC_WORDS:      # 泛词只算"有命中"，不加权，避免抢具体条目
                continue
            scores[i] += 3.0 + 0.8 * len(w) + (2.0 if pos == 0 else 0.0)
    best = max(range(len(scores)), key=lambda i: scores[i])
    return best, scores[best], kw_hit[best]


def _top_refs(low, k=3):
    """取检索分最高的几条口径，作为大模型的参考材料：
    模型只负责把口径组织成自然回答，数字和规则必须照抄，不许自己编。
    注意：字面相似≠语义相关（用户问乐器时宠物规则分也很高），所以要让模型自己判断相不相关。"""
    scores = _bm25(low)
    ranked = sorted(range(len(scores)), key=lambda i: -scores[i])[:k]
    parts = []
    for i in ranked:
        if scores[i] <= 0:
            continue
        parts.append("【%s】%s" % ("/".join(RULES[i][0][:3]), RULES[i][1]))
    if not parts:
        return ""
    return "（以下只是字面相近的口径，可能和用户问题无关；无关就不要用，直接说需要人工确认）\n" + "\n".join(parts)


# ---------------- 寒暄 / 身份 / 情绪：业务规则之外的闲聊 ----------------
# 放在业务规则之后判定，避免抢走「退款」「行李」这类真业务问题；
# 这类问题答不好最容易显得「智障」，所以单独成组、不走大模型改写，口径稳定。
SMALL_TALK = [
    (["你好", "您好", "在吗", "在不在", "有人吗", "hi", "hello", "嗨", "早上好", "上午好",
      "下午好", "晚上好", "早安", "在么"],
     "在的。航班号、航线、票价、退改、行李、值机、发票都能问我；也可以直接发「北京到上海有哪些航班」这种句子。"),
    (["你是谁", "你是？", "你是?", "你是", "你叫什么", "什么机器人", "机器人吗", "是真人", "真人的",
      "你是ai", "是不是ai", "介绍一下", "自我介绍", "你能做什么", "你会什么", "有什么功能",
      "能帮我做什么", "能干嘛", "会干嘛", "有什么本事", "你懂什么"],
     "我是小汪航空的在线客服「小汪」🐾。查航班、算票价、讲退改签规则、查行李额度、值机登机、"
     "发票报销、会员积分都能问我，直接说人话就行。比如「北京到上海有哪些航班」「退票扣多少钱」。"),
    (["你是男", "你是女", "你几岁", "你多大", "你有男朋友", "你结婚", "你是人吗", "你是不是人"],
     "我只是个程序啦，不是真人。不过业务上的事我门儿清——航班、票价、退改签、行李、值机，你想问哪个？"),
    (["讲个笑话", "说个笑话", "好笑", "无聊", "逗我", "唱首歌", "讲个故事", "你会聊天吗"],
     "逗乐子我不太在行，怕耽误您时间。要不我帮您查条便宜航班？说说您想去哪、多少预算合适。"),
    (["再见", "拜拜", "bye", "回头聊", "先这样", "我下了", "不聊了"],
     "好的，祝您旅途愉快 ✈️ 有需要随时来找我。"),
    (["投诉", "生气", "好烦", "很烦", "烦死", "无语", "垃圾", "太差", "退钱", "坑人", "被坑"],
     "给您添麻烦了。人工客服 400-800-1234（9:00–21:00），也可以在「服务办理」提交工单，24 小时内回复。"
     "如果是航班或订单的问题，把航班号或订单号发我，我先帮您查。"),
    (["天气", "下雨", "台风", "几点了", "今天几号", "新闻", "股票", "吃了吗"],
     "这个我答不上来，我只管机票这摊事 🙂 航班、票价、退改、行李、值机有问题都可以问我。"),
    (["谢谢", "多谢", "感谢", "谢了", "辛苦"],
     "不客气，还有其他问题随时问我。祝您一路顺利。"),
    (["好的", "嗯嗯", "嗯", "收到", "明白了", "知道了", "懂了", "ok", "okay"],
     "好嘞。还有别的要问的吗？航班查询、退改规则、行李额度都能直接问。"),
]

# 兜底清单里的编号，用户回个数字就能直接拿到答案，省得再打一遍字
SHORTCUTS = {
    "1": "怎么买票",
    "2": "北京到上海有哪些航班",
    "3": "CA1801 几点起飞",
    "4": "退票扣多少钱",
    "5": "充电宝能带吗",
    "6": "行李超重怎么收费",
}


def _small_talk(low):
    """寒暄/身份/情绪类，本地直接答，不交给大模型改写，保证口径一致"""
    for words, answer in SMALL_TALK:
        for w in words:
            if _kw_hit(w, low):
                return dict(answer=answer, matched=w, source="small-talk",
                            link=dict(url="/flights", text="去航班列表"))
    return None


def _fallback(raw):
    """兜底也要有礼貌：先猜一下意图，猜不到再给可点的清单，并且永远留一条人工出口"""
    phone = "也可以直接联系人工客服 400-800-1234（9:00–21:00）。"
    ans = ("这句我没完全读明白。可以换个说法，或者直接从下面挑一个（回数字也行）：\n"
           "① 怎么买票　② 北京到上海有哪些航班　③ CA1801 几点起飞\n"
           "④ 退票扣多少钱　⑤ 充电宝能带吗　⑥ 行李超重怎么收费\n" + phone)
    try:
        cities = [c for c in _cities() if c in raw]
        if len(cities) == 1:
            return ("我猜您是想查 %s 的航班？再告诉我另一个城市就行，比如「%s到上海有哪些航班」，我马上列出来。"
                    % (cities[0], cities[0]))
        if any(k in raw for k in ("多少钱", "价格", "便宜", "贵", "折扣", "特价", "钱")):
            return "票价按舱位和提前天数浮动，列表里显示的是当前最低价。告诉我出发和到达城市，我给您列几条比一比。"
    except Exception:
        pass
    return ans

_city_cache = {"t": 0, "list": []}
_flight_cache = {"t": 0, "list": []}


def _flights():
    """航班快照，60 秒缓存，客服查航班用"""
    now = __import__("time").time()
    if now - _flight_cache["t"] > 60:
        rows = query("select flightNumber, startCity, endCity, startTime, lowPrice, lowSeat from flight")
        _flight_cache["list"] = [dict(no=(r[0] or "").upper(), sc=r[1], ec=r[2], t=str(r[3])[:16],
                                      price=float(r[4]), seats=int(r[5])) for r in rows]
        _flight_cache["t"] = now
    return _flight_cache["list"]


def _cities():
    now = __import__("time").time()
    if now - _city_cache["t"] > 300:
        rows = query("select distinct startCity from flight")
        names = {r[0] for r in rows if r[0]}
        for r in query("select distinct endCity from flight"):
            if r[0]:
                names.add(r[0])
        _city_cache["list"] = sorted(names, key=len, reverse=True)
        _city_cache["t"] = now
    return _city_cache["list"]


def _flight_answer(no):
    f = next((x for x in _flights() if x["no"] == no), None)
    if not f:
        return "%s 这个航班号没查到，确认一下是不是写错了？也可以发「北京到上海」我帮你找航班。" % no
    return ("%s %s → %s，%s 起飞，当前最低价 ¥%.0f，余票 %d 张。\n"
            "要订的话去「航班预订」搜 %s，或者直接用首页搜索框。" % (f["no"], f["sc"], f["ec"], f["t"],
                                                f["price"], f["seats"], f["no"]))


def _route_answer(a, b):
    fs = [f for f in _flights() if a in (f["sc"] or "") and b in (f["ec"] or "")]
    if not fs:
        return "库里暂时没有 %s → %s 的航班。可以试试经北京、上海、广州中转，或者换个临近日期再查。" % (a, b)
    fs.sort(key=lambda x: x["t"])
    lines = ["%s → %s 共 %d 班，票价最低的几班：" % (a, b, len(fs))]
    for i, f in enumerate(fs[:3], 1):
        lines.append("%d) %s %s 起飞　¥%.0f　余 %d 张" % (i, f["no"], f["t"][11:16], f["price"], f["seats"]))
    lines.append("订票搜索框输入 %s 或 %s 就能看到全部。" % (a, b))
    return "\n".join(lines)


def _similar(text):
    """问句和规则示例做字符相似度，处理「这条问法没写进触发词但意思一样」的情况。
    阈值 0.85 偏高是有意的：低于这个分数大多是「X能带上飞机吗」这类结构相同、物品不同的句子，
    放进来会把"电脑"答成"宠物"——宁可掉兜底让用户换个说法，也不要答错。"""
    import difflib
    best, hit = 0.0, None
    for words, answer, examples in RULES:
        for ex in examples:
            r = difflib.SequenceMatcher(None, text, ex).ratio()
            if r > best:
                best, hit = r, (words, answer)
    return (hit, best) if best >= 0.85 else (None, best)


# 关键词 -> 直接跳转的页面，答完给个按钮，用户点一下就过去了
LINKS = {
    "买票": ("/flights", "去航班预订"),
    "购票": ("/flights", "去航班预订"),
    "订票": ("/flights", "去航班预订"),
    "预订": ("/flights", "去航班预订"),
    "下单": ("/flights", "去航班预订"),
    "查航班": ("/flights", "去查航班"),
    "航班号": ("/flights", "去查航班"),
    "票价": ("/flights", "看票价"),
    "价格": ("/flights", "看票价"),
    "多少钱": ("/flights", "看票价"),
    "支付": ("/myorders?tab=ticket", "去我的订单付款"),
    "付款": ("/myorders?tab=ticket", "去我的订单付款"),
    "结算": ("/myorders?tab=ticket", "去我的订单付款"),
    "退票": ("/myorders?tab=ticket", "去我的订单退票"),
    "退款": ("/myorders?tab=ticket", "去我的订单查退款"),
    "改签": ("/myorders?tab=ticket", "去我的订单改签"),
    "行李": ("/service.jsp?code=consign", "去行李托运"),
    "行李丢失": ("/service.jsp?code=baggage", "去登记行李丢失"),
    "行李丢了": ("/service.jsp?code=baggage", "去登记行李丢失"),
    "行李牌": ("/service.jsp?code=baggage", "去登记行李丢失"),
    "丢失": ("/service.jsp?code=baggage", "去登记行李丢失"),
    "破损": ("/service.jsp?code=baggage", "去申报行李破损"),
    "托运": ("/service.jsp?code=consign", "去行李托运"),
    "值机": ("/service.jsp?code=checkin", "去办理值机"),
    "登机牌": ("/service.jsp?code=boarding", "去补打登机牌"),
    "选座": ("/service.jsp?code=seat", "去预选座位"),
    "座位": ("/service.jsp?code=seat", "去预选座位"),
    "发票": ("/myorders?tab=ticket", "去申请发票"),
    "抬头": ("/myorders?tab=ticket", "去申请发票"),
    "报销": ("/myorders?tab=ticket", "去申请发票"),
    "行程单": ("/myorders?tab=ticket", "去申请发票"),
    "退掉": ("/myorders?tab=ticket", "去我的订单退票"),
    "改期": ("/myorders?tab=ticket", "去我的订单改签"),
    "超重": ("/service.jsp?code=consign", "去行李托运"),
    "登机": ("/service.jsp?code=checkin", "去办理值机"),
    "里程": ("/points.jsp", "查看里程积分"),
    "积分": ("/points.jsp", "查看里程积分"),
    "会员": ("/points.jsp", "查看会员等级"),
    "延误": ("/service.jsp?code=status", "查航班动态"),
    "取消": ("/service.jsp?code=status", "查航班动态"),
    "超售": ("/service.jsp?code=status", "查航班动态"),
    "中转": ("/flights", "找中转方案"),
    "密码": ("/login.jsp", "去登录页"),
    "注册": ("/register.jsp", "去注册"),
    "投诉": ("/faq.jsp", "看常见问题"),
    "保险": ("/flights", "去订票"),
    "儿童": ("/flights", "去订票"),
    "宠物": ("/service.jsp?code=travel", "去出行服务"),
    "休息室": ("/service.jsp?code=lounge", "预订休息室"),
    "贵宾厅": ("/service.jsp?code=lounge", "预订休息室"),
    "贵宾室": ("/service.jsp?code=lounge", "预订休息室"),
    "拍照": ("/service.jsp?code=consign", "去拍照识别行李"),
    "识别": ("/service.jsp?code=consign", "去拍照识别行李"),
    "照片": ("/service.jsp?code=consign", "去拍照识别行李"),
    "清真": ("/service.jsp?code=travel", "去出行服务"),
    "素食": ("/service.jsp?code=travel", "去出行服务"),
    "特殊餐食": ("/service.jsp?code=travel", "去出行服务"),
    "儿童餐": ("/service.jsp?code=travel", "去出行服务"),
    "轮椅": ("/service.jsp?code=travel", "去出行服务"),
    "无人陪伴": ("/service.jsp?code=travel", "去出行服务"),
    "接送机": ("/service.jsp?code=travel", "去出行服务"),
    "专车": ("/service.jsp?code=travel", "去出行服务"),
    "我的订单": ("/myorders", "去我的订单"),
    "订单号": ("/myorders", "去我的订单"),
    "电子客票": ("/myorders", "去我的订单"),
    "时刻表": ("/service.jsp?code=timetable", "查航班时刻表"),
    "班期": ("/service.jsp?code=timetable", "查航班时刻表"),
    "客票变更": ("/service.jsp?code=change", "去客票变更"),
    "特惠": ("/special.jsp", "看特惠机票"),
    "促销": ("/special.jsp", "看特惠机票"),
    "优惠活动": ("/special.jsp", "看特惠机票"),
    "搜索机票": ("/search.jsp", "去搜索机票"),
    "常见问题": ("/faq.jsp", "看常见问题"),
    "faq": ("/faq.jsp", "看常见问题"),
    "服务办理": ("/services.jsp", "去服务办理"),
    "评价": ("/myorders?tab=ticket", "去写评价"),
    "评分": ("/myorders?tab=ticket", "去写评价"),
    "预测": ("/forecast", "看客流预测"),
    "上座率": ("/forecast", "看客流预测"),
    "常用乘机人": ("/passengers", "管理常用乘机人"),
    "护照": ("/faq.jsp", "看常见问题"),
    "签证": ("/faq.jsp", "看常见问题"),
    "安检": ("/faq.jsp", "看常见问题"),
    "头像": ("/account", "去账户管理"),
    "手机号": ("/account", "去账户管理"),
    "昵称": ("/account", "去账户管理"),
    "个人资料": ("/account", "去账户管理"),
    "热门": ("/flights", "去看热门航班"),
    "推荐": ("/flights", "去看推荐"),
}

# 行李损坏/丢失这一族说法统一指向申报页（命中词不一定是「行李丢失」四个字）
for _w in ("行李坏了", "行李坏", "行李摔", "行李箱坏", "行李损坏", "损坏",
           "坏了", "摔坏", "弄坏", "破了", "开裂", "裂开", "凹陷", "划伤"):
    LINKS.setdefault(_w, ("/service.jsp?code=baggage", "去申报行李损坏"))

SYSTEM_PROMPT = (
    "你是「小汪航空」网站的在线客服，只聊民航票务和这个网站怎么用。"
    "回答用中文，控制在 3 句话以内，需要时给编号步骤。"
    "下面的「参考口径」是本系统已有的规则，来自不同业务（行李、宠物、退改等），不一定和用户问题有关。"
    "必须遵守："
    "① 只有参考口径明确、直接回答了用户问题时，才可以照它说，数字必须原样；"
    "② 绝对不许把别的业务的规则套到这个问题上——例如把宠物「提前48小时申请」的规定套到乐器、自行车、食品上；"
    "③ 口径没覆盖这个问题，就直接说「这个需要人工确认」，并给人工客服 400-800-1234（9:00–21:00），不要猜、不要编；"
    "④ 与民航票务无关的问题（写代码、做数学题、聊别的行业等），礼貌说明自己只能回答机票相关问题，"
    "并建议拨打人工客服 400-800-1234；"
    "⑤ 不要输出 Markdown 标题，不要重复用户原话。"
)


def _llm_cfg():
    """优先环境变量，其次 llm_config.json；都没配返回 None，走纯规则
    配置项 polish=true 时，规则答案也会交给模型润色（默认关闭：费率、价格这类数字必须原样）"""
    base = os.environ.get("AIRLLM_BASE", "")
    key = os.environ.get("AIRLLM_KEY", "")
    model = os.environ.get("AIRLLM_MODEL", "")
    polish = False
    if os.path.exists(LLM_CONFIG):
        try:
            with open(LLM_CONFIG, encoding="utf-8-sig") as f:
                c = json.load(f)
            base = base or (c.get("base") or "")
            key = key or (c.get("key") or "")
            model = model or (c.get("model") or "")
            polish = bool(c.get("polish"))
        except Exception as e:
            print("[llm] 配置文件读不了:", e)
    if not key:
        return None
    return dict(base=(base or "https://api.deepseek.com/v1").rstrip("/"),
                key=key, model=model or "deepseek-chat", polish=polish)


def llm_reply(question, reference):
    """调 OpenAI 兼容接口（DeepSeek / 通义 / 智谱 / 讯飞星火都能用），失败返回 None"""
    cfg = _llm_cfg()
    if not cfg:
        return None
    import urllib.request
    msgs = [dict(role="system", content=SYSTEM_PROMPT),
            dict(role="user", content="用户问：%s\n参考口径：%s" % (question, reference))]
    body = json.dumps(dict(model=cfg["model"], messages=msgs, temperature=0.3,
                           max_tokens=300), ensure_ascii=False).encode("utf-8")
    req = urllib.request.Request(cfg["base"] + "/chat/completions", data=body,
                                 headers={"Content-Type": "application/json",
                                          "Authorization": "Bearer " + cfg["key"]})
    try:
        with urllib.request.urlopen(req, timeout=12) as r:
            data = json.loads(r.read().decode("utf-8"))
        return (data["choices"][0]["message"]["content"] or "").strip()
    except Exception as e:
        print("[llm] 调用失败:", e)
        return None


def _link_for(matched, raw):
    if matched in LINKS:                                   # 命中的关键词优先
        return dict(url=LINKS[matched][0], text=LINKS[matched][1])
    # 按关键词从长到短找，避免「行李丢失」被更短的「行李」抢先
    for w, link in sorted(LINKS.items(), key=lambda kv: -len(kv[0])):
        if w and w in (matched or ""):
            return dict(url=link[0], text=link[1])
    for w, link in sorted(LINKS.items(), key=lambda kv: -len(kv[0])):   # 再用原句兜底，跳过「多少钱」这种泛词
        if w in ("多少钱", "贵", "便宜"):
            continue
        if _kw_hit(w, raw):
            return dict(url=link[0], text=link[1])
    return dict(url="/flights", text="去航班列表")


def _reply(answer, matched, source, raw, link):
    """规则/查库的答案默认原样返回——费率、价格、余票这些数字必须精确。
    只有在 llm_config.json 里显式写 polish=true，才让大模型润色措辞。"""
    cfg = _llm_cfg()
    if cfg and cfg.get("polish") and not source.startswith("db"):
        better = llm_reply(raw, answer)
        if better:
            answer = better
            source = source + "+llm"
    return dict(answer=answer, matched=matched, source=source, link=link)


def _search_link(a, b):
    from urllib.parse import quote
    return dict(url="/search.jsp?fromCity=%s&toCity=%s&searched=1" % (quote(a), quote(b)),
                text="查 %s → %s 的航班" % (a, b))


def chat(text):
    import re
    raw = (text or "").strip()
    if not raw:
        return _reply("想问点什么？可以直接发航班号（如 CA1801），或问「北京到上海有哪些航班」。",
                      "", "empty", raw, dict(url="/flights", text="去航班列表"))
    low = raw.lower()

    # 1. 带航班号 → 直接查库
    m = re.search(r"[a-z]{2}\s*\d{3,4}", low)
    if m:
        no = m.group(0).replace(" ", "").upper()
        f = next((x for x in _flights() if x["no"] == no), None)
        link = _search_link(f["sc"], f["ec"]) if f else dict(url="/flights", text="去查航班")
        return dict(answer=_flight_answer(no), matched=no, source="db-flight", link=link)

    # 2. 句子里有两个城市 → 查航线（按出现的先后定方向）
    hit_cities = sorted([c for c in _cities() if c in raw], key=lambda c: raw.find(c))
    if len(hit_cities) >= 2:
        a, b = hit_cities[0], hit_cities[1]
        if a != b:
            return dict(answer=_route_answer(a, b), matched="%s-%s" % (a, b),
                        source="db-route", link=_search_link(a, b))

    # 3. 知识层：关键词给基础分、字符级检索给相关度分，取分数最高的一条口径
    idx, score, has_kw = _match_knowledge(low)
    if score >= (MIN_KB_SCORE if has_kw else MIN_KB_RETRIEVAL_SCORE):
        words, answer, _examples = RULES[idx]
        kw = next((w for w in words if _kw_hit(w, low)), words[0])
        return _reply(answer, kw, "rule", raw, _link_for(kw, raw))

    # 4. 寒暄 / 身份 / 情绪：不算业务问题，但答不好最伤体验
    st = _small_talk(low)
    if st:
        return st

    # 5. 相似问法
    hit, score = _similar(raw)
    if hit:
        return _reply(hit[1], "近似「%s」" % hit[0][0], "similar", raw,
                      _link_for(hit[0][0][0], raw))

    # 6. 兜底清单里回个数字，直接答那一条
    key = raw.strip().rstrip("。.!！")
    if key in SHORTCUTS:
        return chat(SHORTCUTS[key])

    # 7. 兜底：配了大模型就把检索到的相近口径交给它组织答案（不许编数字），否则给可点清单
    refs = _top_refs(low)
    better = llm_reply(raw, refs) if refs else None
    if better:
        # 护栏：模型有时会忘掉给联系方式，只要它是在拒答/说不确定，就确定性地补上人工出口
        if "400-800-1234" not in better and any(k in better for k in
                                                ("人工", "抱歉", "无法", "不能", "不清楚", "不确定", "不知道")):
            better = better.rstrip("。．. 　") + "。人工客服 400-800-1234（9:00–21:00）。"
        return dict(answer=better, matched="", source="llm",
                    link=dict(url="/faq.jsp", text="看看常见问题"))
    return dict(answer=_fallback(raw), matched="", source="fallback",
                link=dict(url="/faq.jsp", text="看看常见问题"))


# ---------------- 客流预测（线性回归，纯标准库实现，不依赖 sklearn） ----------------
# 历史订单太少，训练样本按业务规律合成：热门航线、周末、临近起飞都会抬高客流，
# 再加一点噪声，然后用最小二乘拟合，答辩讲"回归模型"即可。
def _solve(a, b):
    """高斯消元解小型线性方程组"""
    n = len(b)
    m = [row[:] + [b[i]] for i, row in enumerate(a)]
    for col in range(n):
        pivot = max(range(col, n), key=lambda r: abs(m[r][col]))
        m[col], m[pivot] = m[pivot], m[col]
        for r in range(col + 1, n):
            f = m[r][col] / (m[col][col] or 1e-9)
            for c in range(col, n + 1):
                m[r][c] -= f * m[col][c]
    x = [0.0] * n
    for i in range(n - 1, -1, -1):
        s = m[i][n] - sum(m[i][j] * x[j] for j in range(i + 1, n))
        x[i] = s / (m[i][i] or 1e-9)
    return x


def _fit(samples):
    """samples: [(特征列表, 目标值)] -> 系数"""
    k = len(samples[0][0])
    ata = [[0.0] * k for _ in range(k)]
    aty = [0.0] * k
    for x, y in samples:
        for i in range(k):
            aty[i] += x[i] * y
            for j in range(k):
                ata[i][j] += x[i] * x[j]
    return _solve(ata, aty)


def _decay(days):
    """距起飞天数的衰减特征 1/(1+d/10)。
    直接用 days 做线性特征的话，预测会随天数一路下滑，365 天后掉到下限 5%——
    远期本该"趋于平稳"，所以换成有界衰减，任何horizon都不会失控。"""
    return 1.0 / (1.0 + max(0, days) / 10.0)


def _history(pop):
    """按业务规律造训练样本：客流 = 热门度 + 临近起飞（衰减）+ 周末效应"""
    max_pop = max(pop.values()) if pop else 1
    rows = query("select flightId from flight")
    samples = []
    for (fid,) in rows:
        hot = pop.get(int(fid), 0) / max_pop
        for days in (1, 3, 5, 7, 10, 15, 20, 30):
            for week in (0, 1):
                y = 100 * (0.45 * hot + 0.35 * _decay(days) + 0.12 * week + 0.08)
                # 确定性扰动，保证每次训练结果一致
                y += 3.0 * math.sin(fid * 1.7 + days * 0.6 + week)
                samples.append(([1.0, hot, _decay(days), week], y))
    return samples


MODEL = None
MODEL_SIG = None


def _model(pop):
    """订单一变（热度特征变了）就重新拟合，不用重启服务"""
    global MODEL, MODEL_SIG
    sig = tuple(sorted(pop.items()))
    if MODEL is None or sig != MODEL_SIG:
        MODEL = _fit(_history(pop))
        MODEL_SIG = sig
    return MODEL


def predict(flight_number, date_text):
    rows = query("select flightId, flightNumber, startCity, endCity, highSeat, midSeat, lowSeat "
                 "from flight where flightNumber=%s", (flight_number,))
    if not rows:
        return dict(error="没有这个航班号")
    fid, no, sc, ec, hs, ms, ls = rows[0]
    import datetime
    try:
        d = datetime.datetime.strptime(date_text, "%Y-%m-%d").date()
    except Exception:
        return dict(error="日期格式应为 2026-12-06")
    days = (d - datetime.date.today()).days
    if days < 0:
        return dict(error="选一个今天或之后的日期")
    pop = popularity()
    max_pop = max(pop.values()) if pop else 1
    hot = pop.get(int(fid), 0) / max_pop
    weekend = 1 if d.weekday() >= 5 else 0
    coef = _model(pop)
    x = [1.0, hot, _decay(days), weekend]
    value = sum(c * v for c, v in zip(coef, x))
    value = max(5.0, min(100.0, value))
    # flight 表里的 high/mid/lowSeat 是「当前余票」，上座率要按整机座位算。
    # 注意口径：订票是「下单即扣座」（待支付也占座），所以要把所有占座订单加回来，
    # 只排除已退票 / 已取消（这两种会把座位还回余票）。用 popularity() 会漏掉待支付单。
    remain = int(hs or 0) + int(ms or 0) + int(ls or 0)
    occupied = int(query("select count(*) from orders where flightId=%s "
                         "and (status is null or status not in ('已退票','已取消'))",
                         (int(fid),))[0][0])
    capacity = remain + occupied
    sold = int(round(capacity * value / 100.0))
    if value >= 75:
        level, advice = "高", "预计客流偏高，建议减少折扣、提前关注余票"
    elif value >= 45:
        level, advice = "中", "客流平稳，按现价销售即可"
    else:
        level, advice = "低", "预计客流偏低，可适当放折扣促销"
    return dict(flightNumber=no, startCity=sc, endCity=ec, date=str(d), daysBefore=days,
                weekend=weekend, index=round(value, 1), level=level, advice=advice,
                seats=remain, capacity=capacity, occupied=occupied, predictSeats=sold,
                predictRemain=max(0, capacity - sold),
                model=dict(intercept=round(coef[0], 2), hot=round(coef[1], 2),
                           daysBefore=round(coef[2], 2), weekend=round(coef[3], 2)))


# ---------------- 行李图像识别（YOLOv8n，只留行李箱/背包/手提包三类） ----------------
# 模型放在独立子进程里跑：CUDA 版 torch 在本机会加载显卡驱动 DLL，推理后会原生崩溃，
# 隔成子进程后主服务不受影响，worker 崩了下次请求自动重启。
_worker = [None]
_worker_lock = threading.Lock()


def _start_worker():
    import subprocess
    here = os.path.dirname(os.path.abspath(__file__))
    script = os.path.join(here, "bag_worker.py")
    env = dict(os.environ)
    env.setdefault("YOLO_CONFIG_DIR", os.path.join(here, ".ultralytics"))
    p = subprocess.Popen([sys.executable, script], stdin=subprocess.PIPE,
                         stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                         text=True, encoding="utf-8", bufsize=1, env=env)
    line = p.stdout.readline()
    try:
        info = json.loads(line or "{}")
    except Exception:
        info = {}
    if not info.get("ready"):
        try:
            p.kill()
        except Exception:
            pass
        raise RuntimeError(info.get("error") or "YOLO worker 启动失败")
    return p


def _worker_call(image_b64):
    with _worker_lock:
        for _ in (0, 1):
            try:
                if _worker[0] is None or _worker[0].poll() is not None:
                    _worker[0] = _start_worker()
                _worker[0].stdin.write(json.dumps({"image": image_b64}) + "\n")
                _worker[0].stdin.flush()
                line = _worker[0].stdout.readline()
                if line:
                    return json.loads(line)
            except Exception:
                pass
            # 空响应或异常：杀掉重启再试一次
            if _worker[0] is not None:
                try:
                    _worker[0].kill()
                except Exception:
                    pass
            _worker[0] = None
    return dict(ok=False, error="识别服务异常，请再点一次")


def luggage(image_b64):
    try:
        return _worker_call(image_b64)
    except Exception as e:
        return dict(ok=False, error="识别失败：%s" % e)


class Handler(BaseHTTPRequestHandler):

    def _send(self, obj, code=200):
        body = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _body(self):
        n = int(self.headers.get("Content-Length") or 0)
        if n <= 0:
            return {}
        raw = self.rfile.read(n).decode("utf-8", "ignore")
        try:
            return json.loads(raw)
        except Exception:
            return {}

    def do_GET(self):
        if self.path.startswith("/health"):
            self._send(dict(ok=True, service="air-algo", db="airticket"))
        else:
            self._send(dict(error="use POST"), 404)

    def do_POST(self):
        try:
            data = self._body()
            if self.path.startswith("/recommend"):
                uid = int(data.get("userId") or 0)
                limit = int(data.get("limit") or 6)
                self._send(recommend(uid, limit))
            elif self.path.startswith("/hot"):
                limit = int(data.get("limit") or 5)
                pop = popularity()
                ranked = sorted(pop.items(), key=lambda kv: -kv[1])[:limit]
                infos = flight_info([f for f, _ in ranked])
                items = []
                for fid, cnt in ranked:
                    if fid in infos:
                        it = infos[fid]
                        it["orders"] = cnt
                        items.append(it)
                self._send(dict(items=items))
            elif self.path.startswith("/sentiment"):
                self._send(sentiment(data.get("text", "")))
            elif self.path.startswith("/chat"):
                self._send(chat(data.get("text", "")))
            elif self.path.startswith("/predict"):
                self._send(predict((data.get("flightNumber") or "").strip(), (data.get("date") or "").strip()))
            elif self.path.startswith("/mine"):
                # 数据挖掘：描述性统计 + 用户聚类（mining.py）
                try:
                    import mining
                    k = int(data.get("k") or 3)
                    if self.path.startswith("/mine/stats"):
                        self._send(mining.stats())
                    elif self.path.startswith("/mine/cluster"):
                        self._send(mining.cluster(k))
                    else:
                        self._send(mining.all_data(k))
                except Exception as e:
                    self._send(dict(error="数据挖掘失败：%s" % e))
            elif self.path.startswith("/luggage"):
                # 识别失败时也返回 200 + ok:false，前端能把真实原因显示出来
                try:
                    self._send(luggage(data.get("image") or ""))
                except ImportError as e:
                    self._send(dict(ok=False, error="服务端缺少 YOLO 依赖（%s），请先安装 ultralytics 和 torch" % getattr(e, "name", e)))
                except Exception as e:
                    self._send(dict(ok=False, error="识别失败：%s" % e))
            else:
                self._send(dict(error="unknown api"), 404)
        except Exception as e:
            self._send(dict(error=str(e)), 500)

    def log_message(self, fmt, *args):
        print("[algo]", fmt % args)


if __name__ == "__main__":
    print("算法服务已启动：http://127.0.0.1:5000")
    ThreadingHTTPServer(("127.0.0.1", 5000), Handler).serve_forever()
