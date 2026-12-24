{# 次の公表日は日付でない書き方（To be announced など）が混ざるので、文字列のまま持つ。
   労働市場統計に載っている ほかの国の失業率・就業率（Eurostat・OECD の値）は、ONS の統計ではないので除く #}

select
    dataset_id,
    "CDID" as series_id,
    "Title" as title,
    nullif(trim("PreUnit"), '') as unit_prefix,
    nullif(trim("Unit"), '') as unit,
    strptime("Release Date", '%d-%m-%Y')::date as released_on,
    nullif("Next release", '') as next_release,
    nullif(nullif("Important Notes", ''), '[]') as notes
from {{ ref('raw_series') }}
where not regexp_matches("Title", '(?i)\b(eurostat|oecd|standardised ilo unemployment rates)\b')
