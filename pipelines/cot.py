"""CFTC の Public Reporting Environment の API から、建玉報告の全期間を CSV のまま取得する。

行数が API の数える件数と違うときと、1 件でも取得に失敗したときは、例外で止める。
"""

import csv
import json
import logging
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.parse import urlencode

from shared.fetch import download, fetch

logger = logging.getLogger("pipelines")

URL = "https://publicreporting.cftc.gov/resource/{}.{}?{}"
USER_AGENT = "dataset-cftc (+https://github.com/queria-io/dataset-cftc)"

# <報告>/<先物だけか、オプションを含むか>。ファイルの置き場所にもなる
REPORTS = {
    "legacy/futures_only": "6dca-aqww",
    "legacy/futures_and_options": "jun7-fc8e",
    "disaggregated/futures_only": "72hh-3qpy",
    "disaggregated/futures_and_options": "kh3c-gbw2",
    "financial/futures_only": "gpe5-46if",
    "financial/futures_and_options": "yw9f-hn96",
    "index_trader/futures_and_options": "4zgm-a668",
}

# 指定しないと 1,000 行で切れる。全件より大きい数にする
LIMIT = 10_000_000


def api_count(resource: str) -> int:
    url = URL.format(resource, "json", urlencode({"$select": "count(*) as n"}))
    return int(json.loads(fetch(url, user_agent=USER_AGENT))[0]["n"])


def count_rows(path: Path) -> int:
    with path.open(newline="", encoding="utf-8") as handle:
        return sum(1 for _ in csv.reader(handle)) - 1


def fetch_report(name: str, resource: str, data: Path) -> None:
    path = data / f"{name}.csv"
    path.parent.mkdir(parents=True, exist_ok=True)
    # :* は行が登録された時刻などの列。公表の日時に使う
    query = urlencode({"$select": ":*,*", "$order": ":id", "$limit": LIMIT})
    download(URL.format(resource, "csv", query), path, user_agent=USER_AGENT, timeout=600)
    rows, expected = count_rows(path), api_count(resource)
    if rows != expected:
        raise RuntimeError(f"cot: {name} has {rows} rows, but the API counts {expected}")
    logger.info(f"cot: {name} {rows} rows")


def fetch_all(data: Path) -> None:
    with ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(lambda item: fetch_report(*item, data), REPORTS.items()))
