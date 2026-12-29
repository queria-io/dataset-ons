# 英国国家統計局（ONS）の経済統計と小地域の人口・国勢調査

英国国家統計局（ONS）が公表する経済・労働の時系列統計です。消費者物価、生産者物価、GDP、失業率、賃金、小売売上、貿易、財政など 32 データセットの約 4 万系列を、年・四半期・月の値で持ちます。イングランドとウェールズの約 3 万 5 千の小地域（LSOA）と自治体ごとの人口・境界・2021 年国勢調査も持ちます。

| テーブル | 内容 |
| --- | --- |
| `time_series.observations` | 系列×時期の値 |
| `time_series.series` | 系列の一覧（題名、単位、公表日） |
| `time_series.datasets` | データセットの一覧 |
| `population.residents_by_area_annual` | 地域ごとの人口（2022〜2025 年。男女別、年齢 3 区分） |
| `population.residents_by_area_sex_age_annual` | 地域・性別・5 歳階級ごとの人口 |
| `census.residents_by_postcode_and_sex`・`census.households_by_postcode` | 2021 Census P001 and P002, England and Wales, by May 2021 postcode |
| `census.households_by_composition`・`_by_size` | 家族構成・人数ごとの世帯数 |
| `census.households_by_tenure`・`_by_accommodation_type`・`_by_car_availability` | 持ち家と借家・住宅の種類・車の台数ごとの世帯数 |
| `census.residents_by_general_health`・`_by_qualification`・`_by_economic_activity`・`_by_country_of_birth` | 健康状態・学歴・就業状態・生まれた国ごとの人口 |
| `census.employed_residents_by_occupation`・`_by_travel_method`・`_by_travel_distance` | 職業・通勤手段・通勤距離ごとの就業者数 |
| `geography.areas` | 小地域・自治体・地方の一覧、面積、境界 |

## 出典と利用条件

- 出典: Office for National Statistics（https://www.ons.gov.uk/）
- ライセンス: [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/)。利用するときは次の文を示してください: Source: Office for National Statistics licensed under the Open Government Licence v3.0
- 横に並んだ系列を縦長の表に直しています。値は変えていません
- 境界を使うときは、上の文に加えて次の文も示してください: Contains OS data © Crown copyright and database right 2025（[ONS の条件](https://www.ons.gov.uk/methodology/geography/licences)）
- 自治体などの人口は、小地域の値を合計したものです。境界は簡略化しています
- 国勢調査の表は、値を変えずに列を選んだものです。2021 年より後に区割りが変わった 6 つの自治体は、小地域の値を合計しています
- 人口・境界・国勢調査に、スコットランドと北アイルランドは入っていません
- 労働市場統計に載っている ほかの国の失業率・就業率（Eurostat・OECD の値）は、ONS の統計ではないので除いています

## 使い方

消費者物価の前年同月比（%）:

```sql
SELECT period_start, value
FROM ons.time_series.observations
WHERE dataset_id = 'mm23' AND series_id = 'D7G7' AND frequency = 'monthly'
ORDER BY period_start;
```

題名から系列を探す:

```sql
SELECT dataset_id, series_id, title, unit
FROM ons.time_series.series
WHERE title ILIKE '%unemployment rate%';
```

65 歳以上の割合が高い自治体:

```sql
SELECT area_name, residents_age_65_or_older / total_residents AS share_65_or_older
FROM ons.population.residents_by_area_annual
WHERE area_level = 'local_authority' AND year = 2025
ORDER BY share_65_or_older DESC
LIMIT 10;
```

よく使う系列:

| 系列 | データセット | 内容 |
| --- | --- | --- |
| `D7G7` | `mm23` | 消費者物価（CPI）の前年同月比 |
| `L55O` | `mm23` | 持ち家の費用を含む消費者物価（CPIH）の前年同月比 |
| `MGSX` | `lms` | 失業率（16 歳以上、季節調整済み） |
| `KAC3` | `lms` | 週平均賃金の前年同月比（3 か月平均） |
| `ABMI` | `qna` | 実質 GDP（百万ポンド） |
| `IHYQ` | `qna` | 実質 GDP の前期比 |

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
