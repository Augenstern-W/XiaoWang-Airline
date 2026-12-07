# 小汪航空 · 算法服务（AirAlgo）

课程设计用的独立算法服务：JavaWeb 管业务，Python 管算法，两者只通过 HTTP + JSON 交互。
好处是答辩能讲清楚"业务与算法解耦"，而且算法服务挂了也不影响订票主流程（页面自动隐藏推荐）。

## 目录

```
AirAlgo/                  ← 项目根目录
├─ AirTicketWeb/          # JavaWeb 主系统（订票、订单、个人中心、后台）
│   └─ 数据库/            # airticket.sql、演示数据_*.sql、升级_*.sql
└─ AirAlgo/               # 本算法服务
    ├─ algo_server.py     # 服务主文件（标准库起 HTTP，无 Flask）
    ├─ bag_worker.py      # YOLO 行李检测子进程
    ├─ crawler.py         # 数据采集
    ├─ mining.py          # 数据挖掘（统计 + KMeans）
    ├─ db_config.py       # 数据库参数读取（环境变量 / db_local.json）
    ├─ db_local.example.json   # 数据库配置模板
    ├─ llm_config.example.json # 大模型配置模板
    ├─ requirements.txt   # Python 依赖
    └─ README.md
```

只有 `pymysql` 是必须的（`pip install -r requirements.txt`）。PyCharm 里 File → Open 选中 `AirAlgo` 目录即可。

## 启动

> 行李件数识别和 AI 客服的**完整原理**（链路图、判定步骤、阈值、评测）写在项目根目录的 `README.md`：
> 「一、行李件数识别：怎么做的」「二、AI 在线客服：怎么做的」。这里只讲怎么跑和接口。

```bash
python algo_server.py
# 或 PyCharm 里右键 algo_server.py → Run
```

看到 `算法服务已启动：http://127.0.0.1:5000` 就绪。

数据库连接**不在源码里**：复制 `db_local.example.json` 为 `db_local.json` 填上，或直接用环境变量
`AIRDB_HOST` / `AIRDB_PORT` / `AIRDB_USER` / `AIRDB_PASSWORD` / `AIRDB_NAME`（读取逻辑见 `db_config.py`）。
`db_local.json` 已在 `.gitignore` 里，填了密码别提交。

### 行李照片识别（YOLO）需要额外依赖

`/luggage` 用 YOLOv8s 识别行李箱/背包/手提包，需要 `torch` + `ultralytics` + `torchvision` + `opencv`：

```bat
pip install ultralytics opencv-python pillow
rem 建议装纯 CPU 版 torch（原因见下）
pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
set YOLO_CONFIG_DIR=%CD%\.ultralytics
python algo_server.py
```

**没装这些依赖也能跑**：其余接口照常，只有 `/luggage` 会返回"缺少 YOLO 依赖"的提示，前端会让你手动填行李件数。

> **为什么强调纯 CPU 版 torch**
> CUDA 版 torch 在带特定显卡驱动的机器上实测会在推理后几十秒发生原生层崩溃（事件查看器 0xc0000005，
> 指向驱动的 `nvdxgdmal64.dll`），把整个算法服务带下去。换纯 CPU 版后连续跑 2 分钟稳定、worker 不重启。
> 算法服务本身也把 YOLO 放在独立子进程（`bag_worker.py`）里，真崩了只影响一次请求。
>
> **行李识别：YOLO 为主，大模型只做兜底**
> 1. **主算法 `yolov8s`**：检测行李箱/背包/手提包，按 IoU>0.3 去重（一个箱子常被框出两三个重叠框）；
> 2. 取去重后最高置信度：**≥0.55 直接采信 YOLO 结果**，不再调用任何外部服务；
> 3. 只有「一件都没检到」或「最高置信度 <0.55」时才调 **智谱 `glm-4.1v-thinking-flash`** 兜底复核
>    （两种问法各问一次取较大值，temperature=0），最终件数取两者较大值。
> 断网或没配 key 时自动只用 YOLO，功能不受影响。

## 接口

| 方法 | 路径 | 入参 | 返回 |
|---|---|---|---|
| GET | `/health` | — | `{"ok":true}` 服务自检 |
| POST | `/recommend` | `{"userId":7,"limit":6}` | 协同过滤推荐航班列表 |
| POST | `/hot` | `{"limit":5}` | 按订单量排序的热门航班 |
| POST | `/sentiment` | `{"text":"..."}` | 敏感词是否命中 + 好评/差评判断 |
| POST | `/chat` | `{"text":"怎么退票"}` | 关键词规则客服，返回标准口径答案 + 跳转链接 |
| POST | `/predict` | `{"flightNumber":"CA1801","date":"2026-12-10"}` | 客流回归预测：上座率、预计售出、运营建议 |
| POST | `/luggage` | `{"image":"data:image/jpeg;base64,..."}` | YOLOv8n 行李识别：件数、类别、置信度 + 画好框的回传图 |

调用示例（PowerShell）：

```powershell
Invoke-RestMethod 'http://127.0.0.1:5000/recommend' -Method Post `
  -ContentType 'application/json; charset=utf-8' -Body '{"userId":7,"limit":6}'
```

## 协同过滤怎么算（讲课用的大白话）

> 完整版（矩阵示意、相似度算例、打分公式、冷启动、答辩问答）在项目根目录 `README.md` 的
> 「三、协同过滤推荐：怎么算的」，这里只留五句话的速览。

1. 从 `orders` 表读出每个用户订过哪些航班，退票的不算 → 每人一个"航班集合"。
2. 两个人订过的航班交集越多、各自订的又不多，说明口味越像（余弦相似度 `交集 / sqrt(A的数量*B的数量)`）。
3. 找出和目标用户最像的 3 个人，把他们订过、但目标用户没订过的航班拿出来。
4. 按相似度加权打分，再掺 15% 的全站热度，避免只推冷门。
5. 一个都找不到时（新用户冷启动），直接推全站最热门的航班。

返回里的 `reason` 字段就是给老师看的解释文案，例如"和你口味最像的 3 位旅客订过，1 人下过单"。

## 接入大模型 API（可选，不影响答辩兜底）

客服的答题分三层：**查库**（航班号/航线，确定性）→ **知识检索**（口径库，命中就照原文答）→ **大模型兜底**（规则答不了的问题才交给模型，模型只能组织语言，数字必须照抄参考口径）。

1. 复制一份模板并改名成 `llm_config.json`（放在本目录）：
   `llm_config.example.json` → `llm_config.json`（已在 `.gitignore` 里）
2. 把 `key` 换成自己申请到的 API Key：
   - 智谱：open.bigmodel.cn → API Key（`glm-4-flash` 长期免费，课设够用）
   - DeepSeek：platform.deepseek.com → API Keys，同时把 `base` 改成 `https://api.deepseek.com/v1`、`model` 改成 `deepseek-chat`
3. 重启 `algo_server.py`，大模型参与的回复右下角会出现 `AI` 小标签。

两个开关（都在 `llm_config.json` 里）：

| 配置 | 默认 | 说明 |
|---|---|---|
| `polish` | `false` | 为 `true` 时规则答案也交给模型润色。**默认关闭**：实测模型会把「退票 ≥7天5%/3–7天15%/24小时–3天30%」改写成"请查看订单"，费率被抹掉，所以默认保留原文 |
| `model` | `deepseek-chat` | 智谱用 `glm-4-flash` |

也可以不改文件，用环境变量：`AIRLLM_KEY` / `AIRLLM_BASE` / `AIRLLM_MODEL`。
没配 key、key 失效或超时（12 秒）都会自动退回规则答案，页面不会报错。

> 仓库里**不带任何 key**（`llm_config.json` 在 `.gitignore` 里，默认 `key` 为空）。
> 不填 key 完全不影响答辩：客服照常走查库 + 规则口径，只有答不了的问题才需要大模型兜底。
> 如果 key 被限流或失效，客服也会自动退回纯规则模式，页面不会报错。

## 演示数据


`..\AirTicketWeb\数据库\演示数据_推荐.sql` 里有两个账号，密码都是 `Demo@2026`：

- `demo1` 订过 CA1801、MU5103、CZ3104、CA1832
- `demo2` 订过 CA1801、MU5103、HU7181、CA1832

两人口味高度重合，所以登录 `demo1` 首页会出现 **HU7181（北京→深圳）** 的推荐——这条正是 `demo2` 订过、`demo1` 没订过的。

## 演示脚本（约 5 分钟）

1. 打开 Navicat 的 `user` 表：`password` 不是明文，而是 `pbkdf2$迭代次数$盐$摘要` 的存储串。
   说"密码用 PBKDF2-HMAC-SHA256 + 每用户随机盐，库里被拖走也反查不出明文"。
2. 现场注册一个新账号 → 刷新 Navicat，新用户密码是另一串（盐不同，同密码也不同）。
3. 登录 `demo1` → 首页「为你推荐」卡片出现 **HU7181**，副标题"按 3 位相似旅客的订票记录算出"。
4. 我的订单 → 已支付订单点「评价」，输入"这个航班很棒，空乘态度不错" → 提交成功；再输入"垃圾航空，滚蛋" → 直接被敏感词拦住。
5. 后台登录 `admin / 管理员密码` → 算法功能 › 舆情报表：看到评价列表、好评率、正面/负面标签。
6. 算法功能 › 客流预测：输入航班号和日期 → 上座率、预计售出、调价建议，页脚写着模型系数。
7. 首页右下角点💬：输入"怎么退票" → 返回退票规则原文。
8. 关掉 Python 服务刷新：推荐卡隐藏、评价提示"算法服务没启动"、客服给出提示，订票照常——说明算法是独立服务。

## 客服回归测试

改完规则、提示词或匹配逻辑后跑一遍，确认没把别的问法改坏：

```bash
python test_chat.py
```

84 条边界用例（查库 / 业务口径 / 同义说法 / 寒暄 / 答不了的问题 / 陷阱）
的预期行为、踩过的坑和已知局限，都记在 `客服边界用例.md` 里。

## 已完成

| 模块 | 位置 |
|---|---|
| YOLOv8s 行李照片识别 | `algo_server.py` 的 `/luggage` + `bag_worker.py` + `models/yolov8s.pt`，前端在「服务办理 › 行李托运」；只保留行李箱/背包/手提包三类，conf≥0.25 |
| PBKDF2 密码摘要 | `AirTicketWeb/src/com/air/util/PasswordUtil.java`（PBKDF2-HMAC-SHA256 + 随机盐，兼容旧 MD5 并自动升级） |
| 协同过滤推荐 | `/recommend` + 首页「为你推荐」卡片 |
| 舆情：敏感词 + 情感分析 | `/sentiment` + `comment` 表 + 我的订单「评价」+ 后台舆情报表 |
| AI 客服（规则版，可选大模型兜底） | `/chat` + 首页右下角聊天窗 |
| 客流预测（线性回归） | `/predict` + 后台「算法功能 › 客流预测」 |
| 数据采集（合规爬虫，默认只抓本站） | `crawler.py` + `crawl_item` 表 |
| 数据挖掘（描述性统计 + 手写 KMeans） | `mining.py` + 后台「算法功能 › 数据挖掘」 |
