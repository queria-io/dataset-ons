"""英国国家統計局（ONS）の時系列データセットの CSV を取得し、縦長の表にする。

CSV は 1 列が 1 系列、最初の 7 行が系列の説明、その後の 1 行が 1 時期。年・四半期・月の
時期が 1 つのファイルに順に並ぶ。

配布元は取得の回数に上限を設け、混み具合で変えている（https://developer.ons.gov.uk/bots/ ）。
GitHub Actions からは 1 分に 6 回ほどで断られるので、1 本ずつ 10 秒空けて取り、断られたら 1 分以上待つ。
"""

import csv
import gzip
import io
import json
import logging
import time
from pathlib import Path

from shared.fetch import fetch

logger = logging.getLogger("pipelines")

HEADERS = {"User-Agent": "dataset-ons"}
SITE = "https://www.ons.gov.uk"
INTERVAL = 10.0
BACKOFF = 60.0
HEADER_ROWS = ["Title", "CDID", "PreUnit", "Unit", "Release Date", "Next release", "Important Notes"]

# データセットの ID と、ons.gov.uk のページ。更新が終わったものは入れない
DATASETS = {
    # 物価
    "mm23": "/economy/inflationandpriceindices/datasets/consumerpriceindices",
    "ppi": "/economy/inflationandpriceindices/datasets/producerpriceindexstatisticalbulletindataset",
    "sppi": "/economy/inflationandpriceindices/datasets/serviceproducerpriceindices",
    # GDP・国民経済計算
    "mgdp": "/economy/grossdomesticproductgdp/datasets/gdpmonthlyestimateuktimeseriesdataset",
    "qna": "/economy/grossdomesticproductgdp/datasets/quarterlynationalaccounts",
    "ukea": "/economy/grossdomesticproductgdp/datasets/unitedkingdomeconomicaccounts",
    "bb": "/economy/grossdomesticproductgdp/datasets/bluebook",
    "cxnv": "/economy/grossdomesticproductgdp/datasets/businessinvestment",
    "wgdp": "/economy/grossvalueaddedgva/datasets/grossvalueaddedindustryweightstimeseriesdataset",
    "ct": "/economy/nationalaccounts/satelliteaccounts/datasets/consumertrends",
    "capstk": "/economy/nationalaccounts/uksectoraccounts/datasets/capitalstock",
    "nbs": "/economy/nationalaccounts/uksectoraccounts/datasets/nationalbalancesheet",
    "prof": "/economy/nationalaccounts/uksectoraccounts/datasets/profitabilityofukcompanies",
    # 産業
    "diop": "/economy/economicoutputandproductivity/output/datasets/indexofproduction",
    "ios1": "/economy/economicoutputandproductivity/output/datasets/indexofservices",
    "drsi": "/businessindustryandtrade/retailindustry/datasets/retailsales",
    "am": "/businessindustryandtrade/changestobusiness/mergersandacquisitions/datasets/mergersandacquisitionsuk",
    # 労働
    "lms": "/employmentandlabourmarket/peopleinwork/employmentandemployeetypes/datasets/labourmarketstatistics",
    "unem": "/employmentandlabourmarket/peoplenotinwork/unemployment/datasets/claimantcountandvacanciesdataset",
    "emp": "/employmentandlabourmarket/peopleinwork/earningsandworkinghours/datasets/averageweeklyearnings",
    "pse": "/employmentandlabourmarket/peopleinwork/publicsectorpersonnel/datasets/publicsectoremploymenttimeseriesdataset",
    "prdy": "/employmentandlabourmarket/peopleinwork/labourproductivity/datasets/labourproductivity",
    "rprd": "/employmentandlabourmarket/peopleinwork/labourproductivity/datasets/regionalproductivitytimeseries",
    "ucst": "/employmentandlabourmarket/peopleinwork/labourproductivity/datasets/unitlabourcostandunitwagecosttimeseries",
    # 貿易・国際収支
    "mret": "/economy/nationalaccounts/balanceofpayments/datasets/tradeingoodsmretsallbopeu2013timeseriesspreadsheet",
    "mq10": "/businessindustryandtrade/internationaltrade/datasets/uktradeingoodsbyclassificationofproductbyactivity",
    "pnbp": "/economy/nationalaccounts/balanceofpayments/datasets/balanceofpayments",
    "pb": "/economy/nationalaccounts/balanceofpayments/datasets/pinkbook",
    # 財政
    "pusf": "/economy/governmentpublicsectorandtaxes/publicsectorfinance/datasets/publicsectorfinances",
    "edp": "/economy/governmentpublicsectorandtaxes/publicsectorfinance/datasets/maastrichtsupplementarytablestimeseries",
    # 株式の保有・人口
    "srs": "/economy/investmentspensionsandtrusts/datasets/shareownership",
    "pop": "/peoplepopulationandcommunity/populationandmigration/populationestimates/datasets/populationestimatestimeseriesdataset",
}


def get(url: str) -> bytes:
    time.sleep(INTERVAL)
    return fetch(url, headers=HEADERS, timeout=180, backoff=BACKOFF)


def fetch_dataset(dataset_id: str, path: str) -> tuple[dict, list[list[str]]]:
    """データセットの題名・概要と、CSV の行を返す。"""
    page = json.loads(get(f"{SITE}{path}/data"))["description"]
    body = get(f"{SITE}/file?uri={path}/current/{dataset_id}.csv")
    rows = list(csv.reader(io.StringIO(body.decode("utf-8-sig"))))
    if [r[0] for r in rows[:7]] != HEADER_ROWS:
        raise RuntimeError(f"{dataset_id}: CSV の形が変わった: {[r[0] for r in rows[:7]]}")
    about = {"dataset_id": dataset_id, "title": page["title"], "summary": page.get("summary", ""), "url": SITE + path}
    return about, rows


def fetch_all(out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    with (
        (out / "datasets.csv").open("w", newline="") as f_datasets,
        (out / "series.csv").open("w", newline="") as f_series,
        gzip.open(out / "observations.csv.gz", "wt", newline="", compresslevel=1) as f_values,
    ):
        datasets = csv.DictWriter(f_datasets, ["dataset_id", "title", "summary", "url"])
        series, values = csv.writer(f_series), csv.writer(f_values)
        datasets.writeheader()
        series.writerow(["dataset_id", *HEADER_ROWS])
        values.writerow(["dataset_id", "cdid", "period", "value"])
        for about, rows in (fetch_dataset(*item) for item in DATASETS.items()):
            dataset_id, cdids = about["dataset_id"], rows[1][1:]
            datasets.writerow(about)
            series.writerows([dataset_id, *column] for column in zip(*(r[1:] for r in rows[:7]), strict=True))
            for period, *cells in rows[7:]:
                values.writerows([dataset_id, c, period, v] for c, v in zip(cdids, cells, strict=True) if v)
            logger.info("%s: %d 系列", dataset_id, len(cdids))
