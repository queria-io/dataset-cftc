"""CFTC の建玉報告のデータパイプライン。

1. cot: 建玉報告の全期間を取得し、data/ に CSV で書く
2. dbt: dbt ビルド
"""

import logging
from pathlib import Path

from dbt.cli.main import dbtRunner

from pipelines import cot

logging.basicConfig(level=logging.INFO, format="%(message)s")


def fetch():
    cot.fetch_all(Path("data"))


def dbt_build():
    dbt = dbtRunner()
    for command in (["deps"], ["build"], ["docs", "generate"]):
        if not dbt.invoke(command).success:
            raise SystemExit(f"dbt {' '.join(command)} failed")


if __name__ == "__main__":
    fetch()
    dbt_build()
