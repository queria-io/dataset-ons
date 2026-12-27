"""2021 年国勢調査の表を、Nomis の一括ファイルから取得する。

ZIP の中は地域の種類ごとの CSV。使う種類だけを、値を変えずに表ごとの 1 つの CSV にまとめる。
"""

import csv
import io
import logging
import re
import zipfile
from pathlib import Path

from pipelines.ons import HEADERS
from shared.fetch import fetch

logger = logging.getLogger("pipelines")

SITE = "https://www.nomisweb.co.uk"
TABLES = ("003", "004", "017", "037", "044", "045", "054", "058", "061", "063", "066", "067")
# llta は ltla（自治体）の書き誤り。配布元の一部のファイル名がこうなっている
AREA_FILES = re.compile(r"-(ctry|rgn|ltla|llta|msoa|lsoa)\.csv$")


def fetch_table(number: str, out: Path) -> None:
    url = f"{SITE}/output/census/2021/census2021-ts{number}.zip"
    archive = zipfile.ZipFile(io.BytesIO(fetch(url, headers=HEADERS, timeout=180)))
    names = [name for name in archive.namelist() if AREA_FILES.search(name)]
    tables = [list(csv.reader(io.TextIOWrapper(archive.open(name), "utf-8-sig"))) for name in names]
    header = tables[0][0]
    if len(names) != 5 or any(table[0] != header for table in tables):
        raise RuntimeError(f"TS{number}: 地域の種類か列が想定と違う: {names}")
    # ウェールズは国と地方の両方のファイルにあるので、地域コードで 1 行にする
    rows = {row[header.index("geography code")]: row for table in tables for row in table[1:]}
    with (out / f"ts{number}.csv").open("w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow([*header, "source_url"])
        writer.writerows([*row, f"{SITE}/datasets/c2021ts{number}"] for row in rows.values())
    logger.info("国勢調査 TS%s: %d 地域", number, len(rows))


def fetch_all(out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    for number in TABLES:
        fetch_table(number, out)
