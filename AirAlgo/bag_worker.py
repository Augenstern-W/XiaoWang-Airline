# -*- coding: utf-8 -*-
"""行李照片识别 worker（独立进程）。

为什么要单独一个进程：ultralytics + CUDA 版 torch 在本机会加载显卡驱动 DLL，
推理后几十秒内可能发生原生层崩溃（访问违例），把整个算法服务带下去。
放子进程里跑，崩了只影响这个 worker，algo_server.py 下次请求会自动重启它。

协议：父进程每行写一个 JSON {"image": "data:image/jpeg;base64,..."}，
子进程每行回一个 JSON 结果；启动完成后先输出一行 {"ready": true}。
"""
import base64
import io
import json
import os
import re
import sys
import time
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
if not os.environ.get("YOLO_CONFIG_DIR"):
    cfg = os.path.join(HERE, ".ultralytics")
    try:
        os.makedirs(cfg, exist_ok=True)
    except Exception:
        pass
    os.environ["YOLO_CONFIG_DIR"] = cfg


def _llm_cfg():
    """环境变量优先，其次 llm_config.json；都没有就返回 {}，只用 YOLO。"""
    cfg = {}
    try:
        with open(os.path.join(HERE, "llm_config.json"), "r", encoding="utf-8-sig") as f:
            cfg = json.load(f) or {}
    except Exception:
        cfg = {}
    for env, key in (("AIRLLM_KEY", "key"), ("AIRLLM_BASE", "base"),
                     ("AIRLLM_MODEL", "visionModel")):
        v = os.environ.get(env)
        if v:
            cfg[key] = v
    return cfg


def _ask_vision(key, base, model, image_b64, prompt):
    body = {
        "model": model,
        "messages": [{"role": "user", "content": [
            {"type": "image_url", "image_url": {"url": image_b64 if image_b64.startswith("data:") else "data:image/jpeg;base64," + image_b64}},
            {"type": "text", "text": prompt},
        ]}],
        "temperature": 0.0,
    }
    req = urllib.request.Request(
        base + "/chat/completions",
        data=json.dumps(body).encode(),
        headers={"Authorization": "Bearer " + key, "Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=75) as r:
        data = json.load(r)
    text = data["choices"][0]["message"]["content"]
    m = re.search(r"\{.*\}", text, re.S)
    if not m:
        return None, []
    try:
        obj = json.loads(m.group(0))
    except Exception:
        return None, []
    cnt = obj.get("count")
    if not isinstance(cnt, (int, float)) or not (0 <= cnt <= 50):
        return None, []
    items = obj.get("items") or []
    if not isinstance(items, list):
        items = []
    return int(cnt), [str(x)[:12] for x in items][:12]


# 两种问法取较大值：小视觉模型同一张图结果会抖（实测同图有时 3 有时 4）。
# 这两种问法实测最稳：让模型"分开数/逐件列举"，比笼统问"几件行李"准得多。
VISION_PROMPTS = (
    "这张图里可能有行李箱上叠放了包。请分别数：1) 行李箱几个，2) 背包/手提袋几个，再给总数。"
    "逐件说明位置，最后一行输出 JSON："
    '{"count": 数字, "items": ["行李箱", "背包"]}',
    "从上到下逐件指出图中每个独立的行李物品（哪怕靠在一起、叠在一起也分开算），"
    "不要漏掉小的手提袋。最后输出 JSON："
    '{"count": 数字, "items": ["行李箱", "背包"]}',
)


def vision_count(image_b64):
    """让视觉大模型（智谱 glm-4v-flash）数件数：通用检测对软包/堆叠/深色场景召回不稳。

    返回 (count, items) 或 (None, None)。没配 key、断网、超时都安静降级。
    """
    cfg = _llm_cfg()
    key = (cfg.get("key") or "").strip()
    if not key or cfg.get("vision") is False:
        return None, None
    base = (cfg.get("base") or "https://open.bigmodel.cn/api/paas/v4").rstrip("/")
    model = cfg.get("visionModel") or "glm-4.1v-thinking-flash"
    counts, items = [], []
    for prompt in VISION_PROMPTS:
        try:
            c, it = _ask_vision(key, base, model, image_b64, prompt)
        except Exception:
            c, it = None, []
        if c is not None:
            counts.append(c)
            if len(it) > len(items):
                items = it
    if not counts:
        return None, None
    return max(counts), items

BAG_NAMES = {"suitcase": "行李箱", "backpack": "背包", "handbag": "手提包"}
# 检测置信度低于这个值就认为不可靠，交给视觉大模型兜底复核
CONF_TRUST = 0.55
_model = [None]
_label = ["YOLOv8s · COCO"]


def model():
    if _model[0] is None:
        from ultralytics import YOLO
        # 优先用小模型 yolov8s：n 版对深色软包/叠放的箱子漏检明显
        w = os.path.join(HERE, "models", "yolov8s.pt")
        _label[0] = "YOLOv8s · COCO"
        if not os.path.exists(w):
            w = os.path.join(HERE, "models", "yolov8n.pt")
            _label[0] = "YOLOv8n · COCO"
        _model[0] = YOLO(w if os.path.exists(w) else "yolov8n.pt")
    return _model[0]


def _font(size):
    from PIL import ImageFont
    for name in ("msyh.ttc", "msyhbd.ttc", "simhei.ttf"):
        p = os.path.join("C:\\Windows\\Fonts", name)
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def _iou(a, b):
    x1, y1 = max(a[0], b[0]), max(a[1], b[1])
    x2, y2 = min(a[2], b[2]), min(a[3], b[3])
    if x2 <= x1 or y2 <= y1:
        return 0.0
    inter = (x2 - x1) * (y2 - y1)
    union = (a[2] - a[0]) * (a[3] - a[1]) + (b[2] - b[0]) * (b[3] - b[1]) - inter
    return inter / union if union > 0 else 0.0


def _dedupe(items, th=0.3):
    """同一个行李常被框出两三个重叠框（尤其叠在一起时），按 IoU 合并，保留置信度高的"""
    keep = []
    for it in sorted(items, key=lambda x: -x["conf"]):
        if not any(_iou(it["box"], k["box"]) > th for k in keep):
            keep.append(it)
    return keep


def detect(image_b64):
    from PIL import Image, ImageDraw

    raw = base64.b64decode((image_b64 or "").split(",")[-1])
    img = Image.open(io.BytesIO(raw)).convert("RGB")
    if max(img.size) > 1280:
        r = 1280.0 / max(img.size)
        img = img.resize((int(img.size[0] * r), int(img.size[1] * r)))
    t0 = time.time()
    dev = os.environ.get("YOLO_DEVICE", "cpu")
    res = model()(img, imgsz=640, conf=0.25, iou=0.45, verbose=False, device=dev)[0]
    items = []
    for b in res.boxes:
        cn = res.names[int(b.cls)]
        if cn not in BAG_NAMES:
            continue
        x1, y1, x2, y2 = [int(v) for v in b.xyxy[0].tolist()]
        items.append(dict(label=BAG_NAMES[cn], en=cn, conf=round(float(b.conf), 2),
                          box=[x1, y1, x2, y2]))
    ms = int((time.time() - t0) * 1000)
    # 先把重复框合并掉，再画框，图上就不会出现一个箱子两个框
    items = _dedupe(items)

    draw = ImageDraw.Draw(img)
    f = _font(max(18, int(max(img.size) / 34)))
    for i, it in enumerate(items, 1):
        x1, y1, x2, y2 = it["box"]
        draw.rectangle([x1, y1, x2, y2], outline=(220, 38, 38), width=4)
        text = "%d %s %.0f%%" % (i, it["label"], it["conf"] * 100)
        tw = draw.textlength(text, font=f)
        draw.rectangle([x1, max(0, y1 - 30), x1 + tw + 12, y1], fill=(220, 38, 38))
        draw.text((x1 + 6, max(0, y1 - 28)), text, fill=(255, 255, 255), font=f)

    out = io.BytesIO()
    img.save(out, "JPEG", quality=86)
    items = _dedupe(items)
    n_yolo = len(items)
    max_conf = max([it["conf"] for it in items], default=0.0)
    # 主算法是 YOLO：检测置信度够高就直接采信，只有「没检到」或「置信度偏低」才请视觉大模型兜底复核
    need_vlm = (n_yolo == 0) or (max_conf < CONF_TRUST)
    vlm_n = None
    if need_vlm:
        vlm_n, _vlm_items = vision_count(image_b64)
    if vlm_n is not None and vlm_n > n_yolo:
        n, source = vlm_n, "vision"
    else:
        n, source = n_yolo, "yolo"
    if n == 0:
        advice = "没检测到行李，换张光线更亮、行李完整入镜的照片再试"
    elif n <= 2:
        advice = "共 %d 件，随身一件 + 托运一件，在免费额度内" % n
    else:
        advice = "共 %d 件，超出免费件数，需到柜台办理超限行李托运" % n
    return dict(ok=True, count=n, countYolo=n_yolo, source=source, items=items,
                maxConf=round(max_conf, 2), needVlm=need_vlm,
                advice=advice, ms=ms, model=_label[0],
                image="data:image/jpeg;base64," + base64.b64encode(out.getvalue()).decode())


def main():
    # 先把模型加载好再报 ready，父进程第一次请求就不用等
    try:
        model()
    except Exception as e:
        print(json.dumps({"ready": False, "error": "模型加载失败：%s" % e}), flush=True)
        return
    print(json.dumps({"ready": True}), flush=True)
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        try:
            data = json.loads(line)
            result = detect(data.get("image") or "")
        except ImportError as e:
            result = dict(ok=False, error="服务端缺少 YOLO 依赖（%s），请先安装 ultralytics 和 torch"
                          % getattr(e, "name", e))
        except Exception as e:
            result = dict(ok=False, error="识别失败：%s" % e)
        print(json.dumps(result, ensure_ascii=False), flush=True)


if __name__ == "__main__":
    main()
