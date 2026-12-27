# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
scripts/build.sh   # fdl checkout → python main.py → fdl commit
```

ons.gov.uk から、データセットごとの CSV を取得します（32 個で 11 分ほど）。配布元の[回数の上限](https://developer.ons.gov.uk/bots/)があるので、1 本ずつ間を空けて取ります。毎週月曜に取り直します。

## データセットを足す

`pipelines/ons.py` の `DATASETS` に、データセットの ID と ons.gov.uk のページのパスを足します。対象は、ページに「time series」の CSV があるデータセットです。更新が終わったデータセットは入れていません。

## 小地域の人口と境界

`pipelines/small_areas.py` が、人口の Excel（約 120 MB）と、Open Geography Portal の境界・対応表・面積を取得します（4 分ほど）。人口は公表ページの最も新しいファイルを選びます。

新しい年が公表されて Excel の自治体の年（`LAD 2025 Code`）が変わったら、`REGIONS` の対応表と `models/geography/stg/stg_geography_lsoas.sql` の列名、説明に書いた区割りの年を直します。

## 2021 年国勢調査

`pipelines/census.py` が Nomis の一括ファイルを表ごとに取得します（12 表で 1 分ほど）。表を足すときは `TABLES` に番号を足し、`models/census/mart/` にモデルを作ります。表の番号の一覧は https://www.nomisweb.co.uk/sources/census_2021_bulk にあります。
