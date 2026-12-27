"""ONS の小地域（LSOA）ごとの人口と、区割りを取得する。

- 人口: 毎年公表される Excel。1 シートが 1 年で、1 行が 1 LSOA、列が男女別の 1 歳ごとの人数
- 区割り: Open Geography Portal の境界・上位の地域への対応・面積。境界は隣どうしの線を合わせたまま簡略化する
"""

import csv
import io
import json
import logging
import re
import zipfile
from collections.abc import Iterator
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.parse import urlencode

import duckdb
import shapely

from pipelines.ons import HEADERS, SITE, get
from shared.fetch import fetch

logger = logging.getLogger("pipelines")

POPULATION = (
    "/peoplepopulationandcommunity/populationandmigration/populationestimates"
    "/datasets/lowersuperoutputareamidyearpopulationestimates"
)
SERVICES = "https://services1.arcgis.com/ESMARspQHYMw9BZ9/arcgis/rest/services"
BOUNDARIES = "LSOA_2021_EW_BFE_V10_RUC/FeatureServer/3"
MSOAS = "OA_LSOA_MSOA_EW_DEC_2021_LU_v3/FeatureServer/0"
# 人口の Excel が使う自治体の年（LAD 2025）に合わせる
REGIONS = "LAD25_RGN25_EN_LU_v2/FeatureServer/0"
AREA_MEASUREMENTS = "https://www.arcgis.com/sharing/rest/content/items/a488cb8fc9a74accb63cb52961e456ef/data"

LSOA_COUNT = 35672
# 境界を簡略化する度合い（度）。小さな出入りをならし、頂点を約 9 分の 1 にする
TOLERANCE = 0.0002


def fetch_population(out: Path) -> None:
    """最も新しい公表分の Excel を、年ごとの Parquet にする。値は文字のまま書く。"""
    edition = json.loads(get(f"{SITE}{POPULATION}/data"))["datasets"][0]["uri"]
    file = json.loads(get(f"{SITE}{edition}/data"))["downloads"][0]["file"]
    workbook = out / "population.xlsx"
    workbook.write_bytes(get(f"{SITE}/file?uri={edition}/{file}"))
    names = zipfile.ZipFile(workbook).read("xl/workbook.xml").decode()
    years = {int(year): sheet for sheet, year in re.findall(r'<sheet name="(Mid-(\d{4}) LSOA 2021)"', names)}
    if not years:
        raise RuntimeError(f"{file}: 年ごとのシートが見つからない")
    with duckdb.connect() as db:
        db.execute("INSTALL excel; LOAD excel")
        for year, sheet in years.items():
            db.execute(f"""
                COPY (
                    SELECT {year} AS year, '{SITE}{edition}' AS source_url, *
                    FROM read_xlsx('{workbook}', sheet = '{sheet}', range = 'A4:GF60000',
                        header = true, all_varchar = true, stop_at_empty = true)
                ) TO '{out}/population_{year}.parquet'
            """)
            logger.info("人口 %d 年", year)


def query(layer: str, **params: str | int) -> dict:
    url = f"{SERVICES}/{layer}/query?" + urlencode({"where": "1=1", "f": "json", **params})
    page = json.loads(fetch(url, headers=HEADERS, timeout=180))
    if "error" in page:
        raise RuntimeError(f"{layer}: {page['error']}")
    return page


def attributes(layer: str, key: str, fields: str) -> Iterator[dict]:
    """重複を除いた属性を、1,000 行ずつ最後まで読む。"""
    offset = 0
    while rows := query(
        layer, outFields=fields, orderByFields=key, returnDistinctValues="true",
        returnGeometry="false", resultOffset=offset, resultRecordCount=1000,
    )["features"]:  # fmt: skip
        yield from (row["attributes"] for row in rows)
        offset += len(rows)


def write_csv(path: Path, rows: list[dict]) -> None:
    with path.open("w", newline="") as file:
        writer = csv.DictWriter(file, list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    logger.info("%s %d 行", path.name, len(rows))


def boundary_page(offset: int) -> tuple[list[dict], bytes]:
    """境界を 500 件読む。GeoJSON のまま全件を持つと大きいので、形は WKB にする。"""
    features = query(
        BOUNDARIES, outFields="LSOA21CD,RUC21CD,RUC21NM", orderByFields="LSOA21CD", outSR=4326,
        geometryPrecision=6, resultOffset=offset, resultRecordCount=500, f="geojson",
    )["features"]  # fmt: skip
    shapes = shapely.from_geojson([json.dumps(feature["geometry"]) for feature in features])
    return [feature["properties"] for feature in features], shapely.to_wkb(shapes)


def fetch_boundaries(out: Path) -> None:
    with ThreadPoolExecutor(max_workers=4) as pool:
        pages = list(pool.map(boundary_page, range(0, LSOA_COUNT, 500)))
    rows = [row for page, _ in pages for row in page]
    shapes = shapely.from_wkb([wkb for _, page in pages for wkb in page])
    if len({row["LSOA21CD"] for row in rows}) != LSOA_COUNT:
        raise RuntimeError(f"境界が {len(rows)} 件。{LSOA_COUNT} 件あるはず")
    simplified = shapely.make_valid(shapely.coverage_simplify(shapes, TOLERANCE))
    wkb = shapely.to_wkb(simplified, hex=True)
    write_csv(out / "boundaries.csv", [{**row, "wkb": hex_} for row, hex_ in zip(rows, wkb, strict=True)])


def fetch_area_measurements(out: Path) -> None:
    archive = zipfile.ZipFile(io.BytesIO(fetch(AREA_MEASUREMENTS, headers=HEADERS, timeout=180)))
    [name] = [n for n in archive.namelist() if n.endswith("/SAM_LSOA_DEC_2021_EW.csv")]
    (out / "area_measurements.csv").write_bytes(archive.read(name))


def fetch_all(out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    # 前の公表分にだけあった年を残さない
    for old in out.glob("population_*.parquet"):
        old.unlink()
    fetch_population(out)
    write_csv(out / "msoas.csv", list(attributes(MSOAS, "LSOA21CD", "LSOA21CD,MSOA21CD,MSOA21NM")))
    write_csv(out / "regions.csv", list(attributes(REGIONS, "LAD25CD", "LAD25CD,LAD25NM,RGN25CD,RGN25NM")))
    fetch_area_measurements(out)
    fetch_boundaries(out)
