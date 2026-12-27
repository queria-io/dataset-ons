# 英国国家統計局（ONS）の時系列統計

英国国家統計局（ONS）が公表する経済・労働の時系列統計です。消費者物価、生産者物価、GDP、失業率、賃金、小売売上、貿易、財政など 32 データセットの約 4 万系列を、年・四半期・月の値で持ちます。

| テーブル | 内容 |
| --- | --- |
| `time_series.observations` | 系列×時期の値 |
| `time_series.series` | 系列の一覧（題名、単位、公表日） |
| `time_series.datasets` | データセットの一覧 |

## 出典と利用条件

- 出典: Office for National Statistics（https://www.ons.gov.uk/）
- ライセンス: [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/)。利用するときは次の文を示してください: Source: Office for National Statistics licensed under the Open Government Licence v3.0
- 横に並んだ系列を縦長の表に直しています。値は変えていません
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
