# -*- coding: utf-8 -*-
"""测试脚本共用的数据库配置读取。

优先级（后者覆盖前者）：
  1. 下面的占位默认值（不含任何真实密码）
  2. 上一级 AirAlgo/db_local.json（算法服务也用这个文件，已在 .gitignore 里）
  3. 环境变量 AIRDB_HOST / AIRDB_PORT / AIRDB_USER / AIRDB_PASSWORD / AIRDB_NAME

这样换机器时只要改一处 db_local.json（或设环境变量），
网站、算法服务、测试脚本三边就都跟着走，不用满项目找密码。
"""
import json
import os

_HERE = os.path.dirname(os.path.abspath(__file__))
_LOCAL = os.path.join(_HERE, "..", "AirAlgo", "db_local.json")

DEFAULT = dict(host="127.0.0.1", port=3306, user="root", password="",
               database="airticket", charset="utf8mb4")


def load():
    cfg = dict(DEFAULT)
    if os.path.exists(_LOCAL):
        try:
            with open(_LOCAL, encoding="utf-8-sig") as f:
                data = json.load(f)
            for k in ("host", "port", "user", "password", "database", "charset"):
                v = data.get(k)
                if v is not None and v != "":
                    cfg[k] = v
        except Exception as e:
            print("[dbcfg] db_local.json 读取失败，使用默认配置：", e)
    # 环境变量优先级最高（便于临时切换 / CI）
    for env, key in (("AIRDB_HOST", "host"), ("AIRDB_PORT", "port"), ("AIRDB_USER", "user"),
                     ("AIRDB_PASSWORD", "password"), ("AIRDB_NAME", "database")):
        v = os.environ.get(env)
        if v:
            cfg[key] = int(v) if key == "port" else v
    cfg["port"] = int(cfg["port"])
    return cfg
