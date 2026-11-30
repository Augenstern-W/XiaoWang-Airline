# -*- coding: utf-8 -*-
"""数据库连接参数的统一读取口（算法服务 / 爬虫 / 数据挖掘共用）。

优先级（前者覆盖后者）：
  1. 环境变量 AIRDB_HOST / AIRDB_PORT / AIRDB_USER / AIRDB_PASSWORD / AIRDB_NAME
  2. 同目录的 db_local.json（本机私有文件，已在 .gitignore 里）
  3. 下面的占位默认值——不含任何真实密码

这样源码里不需要出现任何密码；换机器只要改一处 db_local.json 或设环境变量。
仓库里只放 db_local.example.json，复制改名后填写即可。
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
LOCAL = os.path.join(HERE, "db_local.json")

DEFAULTS = dict(host="127.0.0.1", port=3306, user="root", password="",
                database="airticket", charset="utf8mb4")

_ENV = (("AIRDB_HOST", "host"), ("AIRDB_PORT", "port"), ("AIRDB_USER", "user"),
        ("AIRDB_PASSWORD", "password"), ("AIRDB_NAME", "database"))

_KEYS = ("host", "port", "user", "password", "database", "charset")


def load(charset="utf8mb4"):
    """返回可直接喂给 pymysql.connect(**cfg) 的字典。"""
    cfg = dict(DEFAULTS)
    cfg["charset"] = charset

    if os.path.exists(LOCAL):
        try:
            with open(LOCAL, encoding="utf-8-sig") as f:   # 容忍记事本保存的 BOM
                data = json.load(f)
            for k in _KEYS:
                v = data.get(k)
                if v is not None and v != "":
                    cfg[k] = v
        except Exception as e:
            print("[db] db_local.json 读取失败，改用默认配置：", e)

    for env, key in _ENV:
        v = os.environ.get(env)
        if v:
            cfg[key] = v
    cfg["port"] = int(cfg["port"])

    if not cfg["password"]:
        print("[db] 未配置数据库密码：请复制 db_local.example.json 为 db_local.json 并填写，"
              "或设置环境变量 AIRDB_PASSWORD。")
    return cfg
