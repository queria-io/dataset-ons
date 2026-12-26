{# 次の公表日は日付でない書き方（To be announced など）が混ざるので、文字列のまま持つ。
   労働市場統計（lms）に載っている ほかの国の失業率・就業率（Eurostat・OECD の値）は、ONS の統計ではないので除く。
   ほかのデータセットの題名にある OECD・Eurostat は、OECD 諸国との貿易や Eurostat に報告する表の系列で、ONS の統計なので残す。
   題名と単位の前後には空白や改行が付いていることがある #}

select
    dataset_id,
    "CDID" as series_id,
    trim("Title", E' \n') as title,
    nullif(trim("PreUnit", E' \n'), '') as unit_prefix,
    nullif(trim("Unit", E' \n'), '') as unit,
    strptime("Release Date", '%d-%m-%Y')::date as released_on,
    nullif("Next release", '') as next_release,
    nullif(nullif("Important Notes", ''), '[]') as notes
from {{ ref('raw_series') }}
where not (
    dataset_id = 'lms' and regexp_matches("Title", '(?i)\b(eurostat|oecd|standardised ilo unemployment rates)\b')
)
