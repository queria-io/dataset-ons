"""英国国家統計局（ONS）のデータパイプライン。

1. ons: 時系列の CSV を取得し、縦長の表にして data/ に書く
2. small_areas: 小地域ごとの人口と区割りを取得して data/small_areas/ に書く
3. census: 2021 年国勢調査の表を取得して data/census/ に書く
4. dbt: dbt ビルド
"""

import logging
from pathlib import Path

from dbt.cli.main import dbtRunner

from pipelines import census, ons, postcodes, small_areas

logging.basicConfig(level=logging.INFO, format="%(message)s")


def dbt_build():
    dbt = dbtRunner()
    for command in (["deps"], ["build"], ["docs", "generate"]):
        if not dbt.invoke(command).success:
            raise SystemExit(f"dbt {' '.join(command)} failed")


def fetch():
    ons.fetch_all(Path("data"))
    small_areas.fetch_all(Path("data/small_areas"))
    census.fetch_all(Path("data/census"))
    postcodes.fetch_all(Path("data/census"))


def main():
    fetch()
    dbt_build()


if __name__ == "__main__":
    main()
